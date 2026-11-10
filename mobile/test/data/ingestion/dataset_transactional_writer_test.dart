import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:atyafalqiraat/data/database/app_database.dart';
import 'package:atyafalqiraat/data/ingestion/dataset_database_preflight.dart';
import 'package:atyafalqiraat/data/ingestion/dataset_import_coordinator.dart';
import 'package:atyafalqiraat/data/ingestion/dataset_package_reader.dart';
import 'package:atyafalqiraat/data/ingestion/dataset_transactional_writer.dart';

void main() {
  late AppDatabase database;
  late DatasetDatabasePreflight preflight;
  late DatasetImportCoordinator coordinator;
  late DatasetTransactionalWriter writer;
  var id = 0;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    preflight = DatasetDatabasePreflight(database);
    coordinator = DatasetImportCoordinator(
      database: database,
      preflight: preflight,
      clock: () => DateTime.utc(2026, 11, 10, 12),
      idGenerator: () => 'writer-test-${id++}',
    );
    writer = DatasetTransactionalWriter(
      database: database,
      coordinator: coordinator,
    );
  });

  tearDown(() async {
    await database.close();
  });

  const authorization = ScholarlyAuthorizationAssertion(
    datasetId: 'writer-test',
    version: '1.0.0',
    authorizationReference: 'trusted-synthetic-authorization',
  );

  Map<String, dynamic> ayah({
    String id = 'ayah-1',
    int number = 1,
    String text = 'الْحَمْدُ لِلَّهِ',
  }) => {
    'id': id,
    'surah_number': 1,
    'ayah_number': number,
    'arabic_text': text,
    'created_at': '2026-11-10T00:00:00Z',
  };

  DatasetPackage package({
    List<String> entities = const ['ayahs'],
    Map<String, List<Map<String, dynamic>>> records = const {},
  }) {
    final manifest = <String, dynamic>{
      'dataset_id': 'writer-test',
      'version': '1.0.0',
      'schema_version': 1,
      'description': 'Synthetic writer fixture only',
      'created_at': '2026-11-10T00:00:00Z',
      'included_entities': entities,
      'record_counts': {
        for (final entity in entities) entity: records[entity]?.length ?? 0,
      },
      'dependencies': <String>[],
    };
    return DatasetPackage(
      manifest: manifest,
      records: {
        for (final entity in entities)
          entity: List<Map<String, dynamic>>.unmodifiable(records[entity] ?? const []),
      },
    );
  }

  Future<DatasetImportPreparation> prepare(DatasetPackage data) async {
    final session = await coordinator.startAttempt(data);
    return coordinator.prepare(
      session: session,
      authorization: authorization,
    );
  }

  test('inserts package records and records success only after commit', () async {
    final data = package(records: {'ayahs': [ayah()]});
    final prepared = await prepare(data);
    expect(prepared.canProceed, isTrue);

    final result = await writer.write(preparation: prepared, package: data);

    expect(result.recordsProcessed, 1);
    expect(result.recordsInserted, 1);
    expect(result.recordsNoOp, 0);
    final stored = await database.customSelect(
      "SELECT arabic_text FROM ayahs WHERE id = 'ayah-1'",
    ).getSingle();
    expect(stored.read<String>('arabic_text'), 'الْحَمْدُ لِلَّهِ');

    final attempt = await database.customSelect(
      'SELECT status, records_processed, records_inserted, records_updated, '
      'records_rejected, error_count FROM dataset_imports',
    ).getSingle();
    expect(attempt.read<String>('status'), 'succeeded');
    expect(attempt.read<int>('records_processed'), 1);
    expect(attempt.read<int>('records_inserted'), 1);
    expect(attempt.read<int>('records_updated'), 0);
    expect(attempt.read<int>('records_rejected'), 0);
    expect(attempt.read<int>('error_count'), 0);
  });

  test('identical existing content is a no-op and is not rewritten', () async {
    final data = package(records: {'ayahs': [ayah()]});
    await database.customStatement(
      'INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) '
      'VALUES (?, ?, ?, ?, ?)',
      ['ayah-1', 1, 1, 'الْحَمْدُ لِلَّهِ', '2026-11-10T00:00:00Z'],
    );
    final prepared = await prepare(data);
    expect(prepared.canProceed, isTrue);
    expect(prepared.preflight.records.single.disposition,
        ExistingRecordDisposition.noOp);

    final result = await writer.write(preparation: prepared, package: data);

    expect(result.recordsInserted, 0);
    expect(result.recordsNoOp, 1);
    final attempt = await database.customSelect(
      'SELECT records_inserted, records_updated, status FROM dataset_imports',
    ).getSingle();
    expect(attempt.read<int>('records_inserted'), 0);
    expect(attempt.read<int>('records_updated'), 0);
    expect(attempt.read<String>('status'), 'succeeded');
  });

  test('any entity failure rolls back all package writes but preserves audit', () async {
    final data = package(
      entities: ['ayahs', 'variants'],
      records: {
        'ayahs': [ayah()],
        'variants': [
          {
            'id': 'variant-1',
            'ayah_id': 'ayah-1',
            'variant_code': 'SYNTHETIC-V1',
            'description_ar': null,
            'description_en': 'Synthetic test variant',
            'created_at': '2026-11-10T00:00:00Z',
            'updated_at': '2026-11-10T00:00:00Z',
          },
        ],
      },
    );
    await database.customStatement(
      "CREATE TRIGGER reject_synthetic_variant BEFORE INSERT ON variants "
      "BEGIN SELECT RAISE(ABORT, 'synthetic transactional failure'); END",
    );
    final prepared = await prepare(data);
    expect(prepared.canProceed, isTrue);

    await expectLater(
      writer.write(preparation: prepared, package: data),
      throwsA(isA<DatasetImportWriteException>()),
    );

    final ayahCount = await database.customSelect(
      'SELECT COUNT(*) AS count FROM ayahs',
    ).getSingle();
    final variantCount = await database.customSelect(
      'SELECT COUNT(*) AS count FROM variants',
    ).getSingle();
    expect(ayahCount.read<int>('count'), 0);
    expect(variantCount.read<int>('count'), 0);

    final attempt = await database.customSelect(
      'SELECT status, records_processed, records_rejected, error_count '
      'FROM dataset_imports',
    ).getSingle();
    expect(attempt.read<String>('status'), 'failed');
    expect(attempt.read<int>('records_processed'), 2);
    expect(attempt.read<int>('records_rejected'), 2);
    expect(attempt.read<int>('error_count'), 1);

    final error = await database.customSelect(
      'SELECT error_code, record_id, entity_type FROM import_errors',
    ).getSingle();
    expect(error.read<String>('error_code'), 'TRANSACTIONAL_WRITE_FAILED');
    expect(error.data['record_id'], isNull);
    expect(error.data['entity_type'], isNull);
  });

  test('no-op content is rechecked inside transaction before completion', () async {
    final data = package(records: {'ayahs': [ayah()]});
    await database.customStatement(
      'INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) '
      'VALUES (?, ?, ?, ?, ?)',
      ['ayah-1', 1, 1, 'الْحَمْدُ لِلَّهِ', '2026-11-10T00:00:00Z'],
    );
    final prepared = await prepare(data);
    expect(prepared.canProceed, isTrue);

    await database.customStatement(
      "UPDATE ayahs SET arabic_text = 'نَصٌّ مُغَيَّرٌ' WHERE id = 'ayah-1'",
    );

    await expectLater(
      writer.write(preparation: prepared, package: data),
      throwsA(isA<DatasetImportWriteException>()),
    );

    final attempt = await database.customSelect(
      'SELECT status FROM dataset_imports',
    ).getSingle();
    expect(attempt.read<String>('status'), 'failed');
    final stored = await database.customSelect(
      "SELECT arabic_text FROM ayahs WHERE id = 'ayah-1'",
    ).getSingle();
    expect(stored.read<String>('arabic_text'), 'نَصٌّ مُغَيَّرٌ');
  });

  test('writes dependent ayah and variant records in dependency order', () async {
    final data = package(
      entities: ['ayahs', 'variants'],
      records: {
        'ayahs': [ayah()],
        'variants': [
          {
            'id': 'variant-chain-1',
            'ayah_id': 'ayah-1',
            'variant_code': 'SYNTHETIC-CHAIN-1',
            'description_ar': null,
            'description_en': 'Synthetic dependency-order test',
            'created_at': '2026-11-10T00:00:00Z',
            'updated_at': '2026-11-10T00:00:00Z',
          },
        ],
      },
    );
    final prepared = await prepare(data);
    expect(prepared.canProceed, isTrue);

    final result = await writer.write(preparation: prepared, package: data);

    expect(result.recordsProcessed, 2);
    expect(result.recordsInserted, 2);
    final storedVariant = await database.customSelect(
      "SELECT ayah_id FROM variants WHERE id = 'variant-chain-1'",
    ).getSingle();
    expect(storedVariant.read<String>('ayah_id'), 'ayah-1');
  });


  test('success audit failure is surfaced without rolling back committed data', () async {
    final data = package(records: {'ayahs': [ayah()]});
    final prepared = await prepare(data);
    expect(prepared.canProceed, isTrue);

    await database.customStatement(
      "CREATE TRIGGER reject_success_audit BEFORE UPDATE ON dataset_imports "
      "WHEN NEW.status = 'succeeded' "
      "BEGIN SELECT RAISE(ABORT, 'synthetic success audit failure'); END",
    );

    await expectLater(
      writer.write(preparation: prepared, package: data),
      throwsA(isA<Object>()),
    );

    final stored = await database.customSelect(
      "SELECT arabic_text FROM ayahs WHERE id = 'ayah-1'",
    ).get();
    expect(stored, hasLength(1));
    expect(stored.single.read<String>('arabic_text'), 'الْحَمْدُ لِلَّهِ');

    final attempt = await database.customSelect(
      'SELECT status, completed_at FROM dataset_imports',
    ).getSingle();
    expect(attempt.read<String>('status'), 'active');
    expect(attempt.data['completed_at'], isNull);
  });

  test('writes all thirteen entity mappings as one atomic package', () async {
    const timestamp = '2026-11-10T00:00:00Z';
    final entities = [
      'ayahs',
      'qaris',
      'rules',
      'references',
      'variants',
      'variant_readings',
      'riwayat',
      'turuq',
      'transmission_associations',
      'variant_rules',
      'meaning_insights',
      'scholarly_claims',
      'claim_references',
    ];
    final data = package(
      entities: entities,
      records: {
        'ayahs': [
          ayah(id: 'full-ayah-1', text: 'نَصٌّ تَجْرِيبِيٌّ'),
        ],
        'qaris': [
          {
            'id': 'full-qari-1',
            'name_ar': 'قَارِئٌ تَجْرِيبِيٌّ',
            'name_en': 'Synthetic Qari',
            'kunyah_or_title': null,
            'biography': null,
            'canonical_order': 1,
            'created_at': timestamp,
          },
        ],
        'rules': [
          {
            'id': 'full-rule-1',
            'name_ar': 'قَاعِدَةٌ تَجْرِيبِيَّةٌ',
            'name_en': 'Synthetic rule',
            'description_ar': null,
            'description_en': null,
            'created_at': timestamp,
          },
        ],
        'references': [
          {
            'id': 'full-reference-1',
            'title_ar': 'مَرْجِعٌ تَجْرِيبِيٌّ',
            'title_en': 'Synthetic reference',
            'author_ar': null,
            'author_en': null,
            'work_type': null,
            'edition': null,
            'publisher': null,
            'publication_year': null,
            'volume': null,
            'page': null,
            'source_locator': null,
            'source_notes': null,
            'created_at': timestamp,
          },
        ],
        'variants': [
          {
            'id': 'full-variant-1',
            'ayah_id': 'full-ayah-1',
            'variant_code': 'SYNTHETIC-FULL-1',
            'description_ar': null,
            'description_en': 'Synthetic writer integration fixture',
            'created_at': timestamp,
            'updated_at': timestamp,
          },
        ],
        'variant_readings': [
          {
            'id': 'full-reading-1',
            'variant_id': 'full-variant-1',
            'reading_text_ar': 'قِرَاءَةٌ تَجْرِيبِيَّةٌ',
            'description': null,
            'created_at': timestamp,
          },
        ],
        'riwayat': [
          {
            'id': 'full-riwayah-1',
            'qari_id': 'full-qari-1',
            'name_ar': 'رِوَايَةٌ تَجْرِيبِيَّةٌ',
            'name_en': 'Synthetic Riwayah',
            'created_at': timestamp,
          },
        ],
        'turuq': [
          {
            'id': 'full-tariq-1',
            'riwayah_id': 'full-riwayah-1',
            'name_ar': 'طَرِيقٌ تَجْرِيبِيٌّ',
            'name_en': 'Synthetic Tariq',
            'created_at': timestamp,
          },
        ],
        'transmission_associations': [
          {
            'id': 'full-association-1',
            'variant_reading_id': 'full-reading-1',
            'tariq_id': 'full-tariq-1',
            'created_at': timestamp,
          },
        ],
        'variant_rules': [
          {
            'variant_id': 'full-variant-1',
            'rule_id': 'full-rule-1',
          },
        ],
        'meaning_insights': [
          {
            'id': 'full-insight-1',
            'variant_id': 'full-variant-1',
            'insight_type': 'synthetic',
            'explanation_ar': null,
            'explanation_en': null,
            'interpretation_status': 'unverified',
            'created_at': timestamp,
            'updated_at': timestamp,
          },
        ],
        'scholarly_claims': [
          {
            'id': 'full-claim-1',
            'claim_type': 'synthetic',
            'variant_id': 'full-variant-1',
            'variant_reading_id': null,
            'transmission_association_id': null,
            'meaning_insight_id': null,
            'rule_id': null,
            'claim_text_ar': null,
            'claim_text_en': null,
            'verification_status': 'unverified',
            'created_at': timestamp,
          },
        ],
        'claim_references': [
          {
            'claim_id': 'full-claim-1',
            'reference_id': 'full-reference-1',
            'citation_detail': null,
            'quotation_ar': null,
            'quotation_en': null,
          },
        ],
      },
    );

    final prepared = await prepare(data);
    expect(prepared.canProceed, isTrue, reason: prepared.preflight.errors.join('; '));
    expect(prepared.preflight.records, hasLength(13));

    final result = await writer.write(preparation: prepared, package: data);

    expect(result.recordsProcessed, 13);
    expect(result.recordsInserted, 13);
    expect(result.recordsNoOp, 0);

    for (final entity in entities) {
      final count = await database.customSelect(
        'SELECT COUNT(*) AS count FROM "$entity"',
      ).getSingle();
      expect(count.read<int>('count'), 1, reason: 'Expected one $entity row');
    }

    final attempt = await database.customSelect(
      'SELECT status, records_processed, records_inserted, records_updated, '
      'records_rejected FROM dataset_imports',
    ).getSingle();
    expect(attempt.read<String>('status'), 'succeeded');
    expect(attempt.read<int>('records_processed'), 13);
    expect(attempt.read<int>('records_inserted'), 13);
    expect(attempt.read<int>('records_updated'), 0);
    expect(attempt.read<int>('records_rejected'), 0);
  });


  test('reimporting an identical package is idempotent across attempts', () async {
    final data = package(records: {'ayahs': [ayah()]});

    final firstPreparation = await prepare(data);
    expect(firstPreparation.canProceed, isTrue);
    final firstResult = await writer.write(
      preparation: firstPreparation,
      package: data,
    );
    expect(firstResult.recordsInserted, 1);
    expect(firstResult.recordsNoOp, 0);

    final secondPreparation = await prepare(data);
    expect(secondPreparation.canProceed, isTrue);
    final secondResult = await writer.write(
      preparation: secondPreparation,
      package: data,
    );

    expect(secondResult.recordsProcessed, 1);
    expect(secondResult.recordsInserted, 0);
    expect(secondResult.recordsNoOp, 1);

    final ayahCount = await database.customSelect(
      "SELECT COUNT(*) AS count FROM ayahs WHERE id = 'ayah-1'",
    ).getSingle();
    expect(ayahCount.read<int>('count'), 1);

    final firstAttempt = await database.customSelect(
      'SELECT status, records_processed, records_inserted, records_updated, '
      'records_rejected FROM dataset_imports WHERE id = ?',
      variables: [Variable.withString(firstPreparation.session.importId)],
    ).getSingle();
    final secondAttempt = await database.customSelect(
      'SELECT status, records_processed, records_inserted, records_updated, '
      'records_rejected FROM dataset_imports WHERE id = ?',
      variables: [Variable.withString(secondPreparation.session.importId)],
    ).getSingle();

    expect(firstPreparation.session.importId,
        isNot(secondPreparation.session.importId));
    expect(firstAttempt.read<String>('status'), 'succeeded');
    expect(firstAttempt.read<int>('records_inserted'), 1);
    expect(secondAttempt.read<String>('status'), 'succeeded');
    expect(secondAttempt.read<int>('records_processed'), 1);
    expect(secondAttempt.read<int>('records_inserted'), 0);
    expect(secondAttempt.read<int>('records_updated'), 0);
    expect(secondAttempt.read<int>('records_rejected'), 0);
  });

}
