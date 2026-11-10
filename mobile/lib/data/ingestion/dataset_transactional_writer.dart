import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'dataset_database_preflight.dart';
import 'dataset_import_coordinator.dart';
import 'dataset_package_reader.dart';

class DatasetImportWriteResult {
  const DatasetImportWriteResult({
    required this.recordsProcessed,
    required this.recordsInserted,
    required this.recordsNoOp,
  });

  final int recordsProcessed;
  final int recordsInserted;
  final int recordsNoOp;
}

class DatasetImportWriteException implements Exception {
  const DatasetImportWriteException(this.message);
  final String message;

  @override
  String toString() => 'DatasetImportWriteException: $message';
}

/// Writes a complete approved package in one production transaction.
/// Audit completion/failure is always persisted after that transaction ends.
class DatasetTransactionalWriter {
  DatasetTransactionalWriter({
    required this.database,
    required this.coordinator,
  });

  final AppDatabase database;
  final DatasetImportCoordinator coordinator;

  static const _order = [
    'ayahs', 'qaris', 'rules', 'references', 'variants',
    'variant_readings', 'riwayat', 'turuq',
    'transmission_associations', 'variant_rules', 'meaning_insights',
    'scholarly_claims', 'claim_references',
  ];

  static final Map<String, _Mapping> _mappings = {
    'ayahs': _Mapping('ayahs', {
      'id':'id','surah_number':'surah_number','ayah_number':'ayah_number',
      'arabic_text':'arabic_text','created_at':'created_at',
    }, ['id']),
    'qaris': _Mapping('qaris', {
      'id':'id','name_ar':'name_ar','name_en':'name_en',
      'kunyah_or_title':'kunyah_or_title','biography':'biography',
      'canonical_order':'canonical_order','created_at':'created_at',
    }, ['id']),
    'rules': _Mapping('rules', {
      'id':'id','name_ar':'name_ar','name_en':'name_en',
      'description_ar':'description_ar','description_en':'description_en',
      'created_at':'created_at',
    }, ['id']),
    'references': _Mapping('references', {
      'id':'id','title_ar':'title_ar','title_en':'title_en',
      'author_ar':'author_ar','author_en':'author_en','work_type':'work_type',
      'edition':'edition','publisher':'publisher','publication_year':'publication_year',
      'volume':'volume','page':'page','source_locator':'source_locator',
      'source_notes':'source_notes','created_at':'created_at',
    }, ['id']),
    'variants': _Mapping('variants', {
      'id':'id','ayah_id':'ayah_id','variant_code':'variant_code',
      'description_ar':'description_ar','description_en':'description_en',
      'created_at':'created_at','updated_at':'updated_at',
    }, ['id']),
    'variant_readings': _Mapping('variant_readings', {
      'id':'id','variant_id':'variant_id','reading_text_ar':'reading_text_ar',
      'description':'description','created_at':'created_at',
    }, ['id']),
    'riwayat': _Mapping('riwayat', {
      'id':'id','qari_id':'qari_id','name_ar':'name_ar',
      'name_en':'name_en','created_at':'created_at',
    }, ['id']),
    'turuq': _Mapping('turuq', {
      'id':'id','riwayah_id':'riwayah_id','name_ar':'name_ar',
      'name_en':'name_en','created_at':'created_at',
    }, ['id']),
    'transmission_associations': _Mapping('transmission_associations', {
      'id':'id','variant_reading_id':'variant_reading_id',
      'tariq_id':'tariq_id','created_at':'created_at',
    }, ['id']),
    'variant_rules': _Mapping('variant_rules', {
      'variant_id':'variant_id','rule_id':'rule_id',
    }, ['variant_id','rule_id']),
    'meaning_insights': _Mapping('meaning_insights', {
      'id':'id','variant_id':'variant_id','insight_type':'insight_type',
      'explanation_ar':'explanation_ar','explanation_en':'explanation_en',
      'interpretation_status':'interpretation_status','created_at':'created_at',
      'updated_at':'updated_at',
    }, ['id']),
    'scholarly_claims': _Mapping('scholarly_claims', {
      'id':'id','claim_type':'claim_type','variant_id':'variant_id',
      'variant_reading_id':'variant_reading_id',
      'transmission_association_id':'transmission_association_id',
      'meaning_insight_id':'meaning_insight_id','rule_id':'rule_id',
      'claim_text_ar':'claim_text_ar','claim_text_en':'claim_text_en',
      'verification_status':'verification_status','created_at':'created_at',
    }, ['id']),
    'claim_references': _Mapping('claim_references', {
      'claim_id':'claim_id','reference_id':'reference_id',
      'citation_detail':'citation_detail','quotation_ar':'quotation_ar',
      'quotation_en':'quotation_en',
    }, ['claim_id','reference_id']),
  };

  Future<DatasetImportWriteResult> write({
    required DatasetImportPreparation preparation,
    required DatasetPackage package,
  }) async {
    if (!preparation.canProceed) {
      throw StateError('Blocked preflight preparation cannot be written.');
    }
    if (package.datasetId != preparation.session.manifest['dataset_id'] ||
        package.version != preparation.session.manifest['version']) {
      throw ArgumentError('Package identity does not match the import attempt.');
    }

    final included =
        (package.manifest['included_entities'] as List<dynamic>).cast<String>();
    final entities = _order.where(included.contains).toList(growable: false);
    if (entities.length != included.length) {
      throw ArgumentError('Package contains an unsupported entity type.');
    }

    if (preparation.preflight.releaseId != preparation.session.releaseId) {
      throw StateError('Preflight release identity does not match the import session.');
    }

    final decisions = <String, DatasetRecordPreflight>{};
    for (final item in preparation.preflight.records) {
      final key = _decisionKey(item.entityType, item.recordKey);
      if (decisions.containsKey(key)) {
        throw StateError('Preflight contains a duplicate record decision: $key');
      }
      decisions[key] = item;
    }

    final expectedDecisionKeys = <String>{};
    for (final entity in entities) {
      final mapping = _mappings[entity];
      if (mapping == null) {
        throw StateError('No mapping for entity $entity');
      }
      for (final record in package.records[entity] ?? const []) {
        final recordKey = mapping.keyFields
            .map((field) => '$field=${record[field]}')
            .join('|');
        final key = _decisionKey(entity, recordKey);
        if (!expectedDecisionKeys.add(key)) {
          throw StateError('Package contains a duplicate record key: $key');
        }
      }
    }
    if (decisions.length != expectedDecisionKeys.length ||
        !decisions.keys.toSet().containsAll(expectedDecisionKeys) ||
        !expectedDecisionKeys.containsAll(decisions.keys)) {
      throw StateError('Preflight decisions do not exactly match package records.');
    }

    final processed = entities.fold<int>(
      0, (sum, entity) => sum + (package.records[entity]?.length ?? 0),
    );
    var inserted = 0;
    var noOp = 0;

    try {
      await database.transaction(() async {
        for (final entity in entities) {
          final mapping = _mappings[entity];
          if (mapping == null) {
            throw StateError('No mapping for entity $entity');
          }
          for (final record in package.records[entity] ?? const []) {
            final recordKey = mapping.keyFields
                .map((field) => '$field=${record[field]}')
                .join('|');
            final decision = decisions[_decisionKey(entity, recordKey)];
            if (decision == null ||
                decision.disposition == ExistingRecordDisposition.conflict) {
              throw StateError('Missing or conflicting preflight decision: $entity $recordKey');
            }
            if (decision.disposition == ExistingRecordDisposition.noOp) {
              await _verifyNoOp(mapping, record);
              noOp++;
            } else {
              await _insert(mapping, record);
              inserted++;
            }
          }
        }
        if (inserted + noOp != processed) {
          throw StateError('Written record counters do not match package record count.');
        }
      });
    } on Object catch (error, stackTrace) {
      // The production transaction has rolled back before audit persistence.
      await coordinator.recordFailure(
        session: preparation.session,
        errorCode: 'TRANSACTIONAL_WRITE_FAILED',
        errorMessage: error.toString(),
        recordsProcessed: processed,
        recordsRejected: processed,
      );
      Error.throwWithStackTrace(
        DatasetImportWriteException(error.toString()), stackTrace,
      );
    }

    // Separate from the production transaction by design.
    await coordinator.recordCommittedImport(
      preparation: preparation,
      recordsInserted: inserted,
      recordsUpdated: 0,
    );

    return DatasetImportWriteResult(
      recordsProcessed: processed,
      recordsInserted: inserted,
      recordsNoOp: noOp,
    );
  }

  Future<void> _insert(_Mapping mapping, Map<String, dynamic> record) async {
    final fields = mapping.columns.keys.toList(growable: false);
    final columns = fields.map((field) => '"${mapping.columns[field]}"').join(', ');
    final marks = List.filled(fields.length, '?').join(', ');
    await database.customStatement(
      'INSERT INTO "${mapping.table}" ($columns) VALUES ($marks)',
      fields.map((field) => record[field]).toList(growable: false),
    );
  }

  Future<void> _verifyNoOp(
    _Mapping mapping,
    Map<String, dynamic> record,
  ) async {
    final where = mapping.keyFields
        .map((field) => '"${mapping.columns[field]}" = ?')
        .join(' AND ');
    final rows = await database.customSelect(
      'SELECT * FROM "${mapping.table}" WHERE $where LIMIT 1',
      variables: mapping.keyFields
          .map((field) => Variable(record[field])).toList(growable: false),
    ).get();
    if (rows.isEmpty) {
      throw StateError('Preflight no-op record disappeared before write.');
    }
    final stored = rows.single.data;
    final same = mapping.columns.entries.every(
      (entry) => stored[entry.value] == record[entry.key],
    );
    if (!same) {
      throw StateError('Preflight no-op record changed before write.');
    }
  }

  String _decisionKey(String entity, String recordKey) =>
      jsonEncode([entity, recordKey]);
}

class _Mapping {
  const _Mapping(this.table, this.columns, this.keyFields);
  final String table;
  final Map<String, String> columns;
  final List<String> keyFields;
}
