import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'dataset_package_reader.dart';

/// An authorization assertion issued by the trusted external scholarly
/// authorization process. This value is not derived from manifest metadata.
class ScholarlyAuthorizationAssertion {
  const ScholarlyAuthorizationAssertion({
    required this.datasetId,
    required this.version,
    required this.authorizationReference,
  });

  final String datasetId;
  final String version;
  final String authorizationReference;

  bool matches(DatasetPackage package) =>
      datasetId == package.datasetId &&
      version == package.version &&
      authorizationReference.trim().isNotEmpty;
}

enum ExistingRecordDisposition { insert, noOp, conflict }

class DatasetRecordPreflight {
  const DatasetRecordPreflight({
    required this.entityType,
    required this.recordKey,
    required this.disposition,
    this.message,
  });

  final String entityType;
  final String recordKey;
  final ExistingRecordDisposition disposition;
  final String? message;
}

class DatasetPreflightResult {
  const DatasetPreflightResult({
    required this.releaseId,
    required this.releaseExists,
    required this.authorizationMatches,
    required this.records,
    required this.errors,
  });

  final String releaseId;
  final bool releaseExists;
  final bool authorizationMatches;
  final List<DatasetRecordPreflight> records;
  final List<String> errors;

  bool get canImport =>
      errors.isEmpty &&
      authorizationMatches &&
      records.every((record) =>
          record.disposition != ExistingRecordDisposition.conflict);
}

/// Read-only database analysis for a structurally validated package.
///
/// This class deliberately performs no inserts, updates, deletes, or
/// migrations. Version 1 permits only inserts and identical-content no-ops.
class DatasetDatabasePreflight {
  DatasetDatabasePreflight(this.database);

  final AppDatabase database;

  static final Map<String, _EntityMapping> _mappings = {
    'ayahs': _EntityMapping('ayahs', {
      'id': 'id',
      'surah_number': 'surah_number',
      'ayah_number': 'ayah_number',
      'arabic_text': 'arabic_text',
      'created_at': 'created_at',
    }, const ['id'], uniqueKeyFields: const [['surah_number', 'ayah_number']]),
    'variants': _EntityMapping('variants', {
      'id': 'id',
      'ayah_id': 'ayah_id',
      'variant_code': 'variant_code',
      'description_ar': 'description_ar',
      'description_en': 'description_en',
      'created_at': 'created_at',
      'updated_at': 'updated_at',
    }, const ['id'], uniqueKeyFields: const [['variant_code']]),
    'variant_readings': _EntityMapping('variant_readings', {
      'id': 'id',
      'variant_id': 'variant_id',
      'reading_text_ar': 'reading_text_ar',
      'description': 'description',
      'created_at': 'created_at',
    }, const ['id']),
    'qaris': _EntityMapping('qaris', {
      'id': 'id',
      'name_ar': 'name_ar',
      'name_en': 'name_en',
      'kunyah_or_title': 'kunyah_or_title',
      'biography': 'biography',
      'canonical_order': 'canonical_order',
      'created_at': 'created_at',
    }, const ['id'], uniqueKeyFields: const [['canonical_order']]),
    'riwayat': _EntityMapping('riwayat', {
      'id': 'id',
      'qari_id': 'qari_id',
      'name_ar': 'name_ar',
      'name_en': 'name_en',
      'created_at': 'created_at',
    }, const ['id']),
    'turuq': _EntityMapping('turuq', {
      'id': 'id',
      'riwayah_id': 'riwayah_id',
      'name_ar': 'name_ar',
      'name_en': 'name_en',
      'created_at': 'created_at',
    }, const ['id']),
    'transmission_associations': _EntityMapping(
      'transmission_associations',
      {
        'id': 'id',
        'variant_reading_id': 'variant_reading_id',
        'tariq_id': 'tariq_id',
        'created_at': 'created_at',
      },
      const ['id'],
    ),
    'rules': _EntityMapping('rules', {
      'id': 'id',
      'name_ar': 'name_ar',
      'name_en': 'name_en',
      'description_ar': 'description_ar',
      'description_en': 'description_en',
      'created_at': 'created_at',
    }, const ['id']),
    'variant_rules': _EntityMapping('variant_rules', {
      'variant_id': 'variant_id',
      'rule_id': 'rule_id',
    }, const ['variant_id', 'rule_id']),
    'references': _EntityMapping('references', {
      'id': 'id',
      'title_ar': 'title_ar',
      'title_en': 'title_en',
      'author_ar': 'author_ar',
      'author_en': 'author_en',
      'work_type': 'work_type',
      'edition': 'edition',
      'publisher': 'publisher',
      'publication_year': 'publication_year',
      'volume': 'volume',
      'page': 'page',
      'source_locator': 'source_locator',
      'source_notes': 'source_notes',
      'created_at': 'created_at',
    }, const ['id']),
    'meaning_insights': _EntityMapping('meaning_insights', {
      'id': 'id',
      'variant_id': 'variant_id',
      'insight_type': 'insight_type',
      'explanation_ar': 'explanation_ar',
      'explanation_en': 'explanation_en',
      'interpretation_status': 'interpretation_status',
      'created_at': 'created_at',
      'updated_at': 'updated_at',
    }, const ['id']),
    'scholarly_claims': _EntityMapping('scholarly_claims', {
      'id': 'id',
      'claim_type': 'claim_type',
      'variant_id': 'variant_id',
      'variant_reading_id': 'variant_reading_id',
      'transmission_association_id': 'transmission_association_id',
      'meaning_insight_id': 'meaning_insight_id',
      'rule_id': 'rule_id',
      'claim_text_ar': 'claim_text_ar',
      'claim_text_en': 'claim_text_en',
      'verification_status': 'verification_status',
      'created_at': 'created_at',
    }, const ['id']),
    'claim_references': _EntityMapping('claim_references', {
      'claim_id': 'claim_id',
      'reference_id': 'reference_id',
      'citation_detail': 'citation_detail',
      'quotation_ar': 'quotation_ar',
      'quotation_en': 'quotation_en',
    }, const ['claim_id', 'reference_id']),
  };

  /// Returns persisted stable IDs for the package reader's FK validation.
  /// Composite-link entities intentionally have no standalone ID column.
  Future<Map<String, Set<String>>> loadExistingIds() async {
    const idTables = {
      'ayahs': 'ayahs',
      'variants': 'variants',
      'variant_readings': 'variant_readings',
      'qaris': 'qaris',
      'riwayat': 'riwayat',
      'turuq': 'turuq',
      'transmission_associations': 'transmission_associations',
      'rules': 'rules',
      'references': 'references',
      'meaning_insights': 'meaning_insights',
      'scholarly_claims': 'scholarly_claims',
    };
    final result = <String, Set<String>>{};
    for (final entry in idTables.entries) {
      final rows = await database
          .customSelect('SELECT id FROM "${entry.value}"')
          .get();
      result[entry.key] = rows.map((row) => row.read<String>('id')).toSet();
    }
    return result;
  }

  /// Dependency references are exact deterministic release IDs. Only
  /// successfully imported releases satisfy a dependency.
  Future<Set<String>> loadAvailableDependencyReferences() async {
    final rows = await database.customSelect(
      "SELECT id FROM dataset_releases WHERE status = 'succeeded'",
    ).get();
    return rows.map((row) => row.read<String>('id')).toSet();
  }

  /// Deterministic, unambiguous release identity derived from the exact pair.
  static String releaseIdFor(String datasetId, String version) {
    final encoded = base64Url
        .encode(utf8.encode(jsonEncode([datasetId, version])))
        .replaceAll('=', '');
    return 'release:$encoded';
  }

  Future<DatasetPreflightResult> analyze(
    DatasetPackage package, {
    ScholarlyAuthorizationAssertion? authorization,
    Set<String> availableDependencyReferences = const {},
  }) async {
    final errors = <String>[];
    final releaseId = releaseIdFor(package.datasetId, package.version);
    final authorizationMatches =
        authorization != null && authorization.matches(package);
    if (!authorizationMatches) {
      errors.add(
        'SCHOLARLY_AUTHORIZATION_REQUIRED: no matching external authorization '
        'assertion was supplied for this exact dataset_id and version.',
      );
    }

    final manifest = package.manifest;
    final releaseRows = await database.customSelect(
      'SELECT id, version, description, created_at, schema_version '
      'FROM dataset_releases WHERE id = ? LIMIT 1',
      variables: [Variable.withString(releaseId)],
    ).get();
    final releaseExists = releaseRows.isNotEmpty;
    if (releaseExists) {
      final row = releaseRows.single.data;
      final expected = {
        'version': package.version,
        'description': manifest['description'],
        'created_at': manifest['created_at'],
        'schema_version': manifest['schema_version'],
      };
      for (final entry in expected.entries) {
        if (row[entry.key] != entry.value) {
          errors.add(
            'RELEASE_METADATA_CONFLICT: existing release $releaseId has a '
            'different ${entry.key}; release metadata is immutable in v1.',
          );
        }
      }
    }

    final dependencies =
        (manifest['dependencies'] as List<dynamic>).cast<String>();
    for (final dependency in dependencies) {
      if (!availableDependencyReferences.contains(dependency)) {
        errors.add(
          'UNAVAILABLE_DEPENDENCY: required dependency reference '
          '"$dependency" is not in the explicitly supplied available set.',
        );
      }
    }

    final decisions = <DatasetRecordPreflight>[];
    for (final entity in (manifest['included_entities'] as List<dynamic>)
        .cast<String>()) {
      final mapping = _mappings[entity];
      final entityRecords = package.records[entity];
      if (mapping == null || entityRecords == null) {
        errors.add('UNSUPPORTED_ENTITY: no database mapping for "$entity".');
        continue;
      }

      for (final record in entityRecords) {
        final whereValues = mapping.keyFields
            .map((field) => record[field])
            .toList(growable: false);
        final whereClause = mapping.keyFields
            .map((field) => '"$field" = ?')
            .join(' AND ');
        final query = await database.customSelect(
          'SELECT * FROM "${mapping.tableName}" '
          'WHERE $whereClause LIMIT 1',
          variables: whereValues
              .map((value) => Variable(value))
              .toList(growable: false),
        ).get();

        final recordKey = mapping.keyFields
            .map((field) => '$field=${record[field]}')
            .join('|');
        if (query.isEmpty) {
          QueryRow? naturalKeyMatch;
          List<String>? matchedUniqueKey;
          for (final uniqueKey in mapping.uniqueKeyFields) {
            final uniqueWhere = uniqueKey
                .map((field) => '"$field" = ?')
                .join(' AND ');
            final uniqueRows = await database.customSelect(
              'SELECT * FROM "${mapping.tableName}" '
              'WHERE $uniqueWhere LIMIT 1',
              variables: uniqueKey
                  .map((field) => Variable(record[field]))
                  .toList(growable: false),
            ).get();
            if (uniqueRows.isNotEmpty) {
              naturalKeyMatch = uniqueRows.single;
              matchedUniqueKey = uniqueKey;
              break;
            }
          }

          if (naturalKeyMatch != null) {
            final collisionKey = matchedUniqueKey!
                .map((field) => '$field=${record[field]}')
                .join('|');
            decisions.add(DatasetRecordPreflight(
              entityType: entity,
              recordKey: recordKey,
              disposition: ExistingRecordDisposition.conflict,
              message: 'Natural unique key collision ($collisionKey) with '
                  'a different stable ID; v1 does not permit identity changes.',
            ));
          } else {
            decisions.add(DatasetRecordPreflight(
              entityType: entity,
              recordKey: recordKey,
              disposition: ExistingRecordDisposition.insert,
            ));
          }
          continue;
        }

        final expected = <String, dynamic>{
          for (final entry in mapping.columns.entries)
            entry.value: record[entry.key],
        };
        final persisted = query.single.data;
        final identical = expected.entries.every(
          (entry) => persisted[entry.key] == entry.value,
        );
        decisions.add(DatasetRecordPreflight(
          entityType: entity,
          recordKey: recordKey,
          disposition: identical
              ? ExistingRecordDisposition.noOp
              : ExistingRecordDisposition.conflict,
          message: identical
              ? null
              : 'Existing stable/composite key has different content; '
                  'v1 does not permit updates.',
        ));
      }
    }

    for (final decision in decisions) {
      if (decision.disposition == ExistingRecordDisposition.conflict) {
        errors.add(
          'RECORD_CONTENT_CONFLICT: ${decision.entityType} '
          '${decision.recordKey} already exists with different content.',
        );
      }
    }

    return DatasetPreflightResult(
      releaseId: releaseId,
      releaseExists: releaseExists,
      authorizationMatches: authorizationMatches,
      records: List.unmodifiable(decisions),
      errors: List.unmodifiable(errors),
    );
  }
}

class _EntityMapping {
  _EntityMapping(
    this.tableName,
    this.columns,
    this.keyFields, {
    this.uniqueKeyFields = const [],
  });

  final String tableName;
  final Map<String, String> columns;
  final List<String> keyFields;
  final List<List<String>> uniqueKeyFields;
}
