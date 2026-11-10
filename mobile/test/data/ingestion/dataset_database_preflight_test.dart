import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:atyafalqiraat/data/database/app_database.dart';
import 'package:atyafalqiraat/data/ingestion/dataset_database_preflight.dart';
import 'package:atyafalqiraat/data/ingestion/dataset_package_reader.dart';

void main() {
  late AppDatabase database;
  late DatasetDatabasePreflight preflight;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    preflight = DatasetDatabasePreflight(database);
  });

  tearDown(() async {
    await database.close();
  });

  DatasetPackage package({
    List<String> entities = const ['ayahs'],
    Map<String, List<Map<String, dynamic>>>? records,
    Map<String, dynamic>? manifestOverrides,
  }) {
    final manifest = <String, dynamic>{
      'dataset_id': 'preflight-test',
      'version': '1.0.0',
      'schema_version': 1,
      'description': 'Synthetic preflight fixture',
      'created_at': '2026-11-10T00:00:00Z',
      'included_entities': entities,
      'record_counts': {
        for (final entity in entities) entity: records?[entity]?.length ?? 0,
      },
      'dependencies': <String>[],
      'approval_status': 'test-only',
    };
    manifest.addAll(manifestOverrides ?? {});
    return DatasetPackage(
      manifest: manifest,
      records: {
        for (final entity in entities)
          entity: List<Map<String, dynamic>>.unmodifiable(
            records?[entity] ?? const [],
          ),
      },
    );
  }

  const authorization = ScholarlyAuthorizationAssertion(
    datasetId: 'preflight-test',
    version: '1.0.0',
    authorizationReference: 'external-test-authorization',
  );

  test('derives deterministic release identity from exact dataset/version pair',
      () {
    final first = DatasetDatabasePreflight.releaseIdFor('dataset', '1.0');
    final same = DatasetDatabasePreflight.releaseIdFor('dataset', '1.0');
    final differentDataset =
        DatasetDatabasePreflight.releaseIdFor('dataset-other', '1.0');
    final differentVersion =
        DatasetDatabasePreflight.releaseIdFor('dataset', '1.1');

    expect(first, same);
    expect(first, isNot(differentDataset));
    expect(first, isNot(differentVersion));
  });

  test('requires external authorization bound to exact release identity',
      () async {
    final result = await preflight.analyze(package());
    expect(result.authorizationMatches, isFalse);
    expect(result.canImport, isFalse);
    expect(result.errors, contains(startsWith('SCHOLARLY_AUTHORIZATION_REQUIRED')));

    final wrongRelease = await preflight.analyze(
      package(),
      authorization: const ScholarlyAuthorizationAssertion(
        datasetId: 'preflight-test',
        version: '0.9.0',
        authorizationReference: 'external-test-authorization',
      ),
    );
    expect(wrongRelease.authorizationMatches, isFalse);
  });

  test('maps all thirteen package entity types without schema changes',
      () async {
    const entities = [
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
    final result = await preflight.analyze(
      package(entities: entities),
      authorization: authorization,
    );

    expect(result.records, isEmpty);
    expect(result.errors, isEmpty);
    expect(result.canImport, isTrue);
  });

  test('classifies a new Ayah as insert without writing to production tables',
      () async {
    final result = await preflight.analyze(
      package(
        records: {
          'ayahs': [
            {
              'id': 'ayah-1',
              'surah_number': 1,
              'ayah_number': 1,
              'arabic_text': 'نَصٌّ قُرْآنِيٌّ تَجْرِيبِيٌّ',
              'created_at': '2026-11-10T00:00:00Z',
            },
          ],
        },
      ),
      authorization: authorization,
    );

    expect(result.records.single.disposition, ExistingRecordDisposition.insert);
    expect(result.canImport, isTrue);

    final count = await database
        .customSelect('SELECT COUNT(*) AS count FROM ayahs')
        .getSingle();
    expect(count.read<int>('count'), 0);
  });

  test('classifies identical existing content as a no-op', () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-1', 1, 1, 'نَصٌّ قُرْآنِيٌّ تَجْرِيبِيٌّ', "
      "'2026-11-10T00:00:00Z')",
    );

    final result = await preflight.analyze(
      package(
        records: {
          'ayahs': [
            {
              'id': 'ayah-1',
              'surah_number': 1,
              'ayah_number': 1,
              'arabic_text': 'نَصٌّ قُرْآنِيٌّ تَجْرِيبِيٌّ',
              'created_at': '2026-11-10T00:00:00Z',
            },
          ],
        },
      ),
      authorization: authorization,
    );

    expect(result.records.single.disposition, ExistingRecordDisposition.noOp);
    expect(result.canImport, isTrue);
  });

  test('rejects changed content for an existing stable ID', () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-1', 1, 1, 'النَّصُّ الْأَصْلِيُّ', "
      "'2026-11-10T00:00:00Z')",
    );

    final result = await preflight.analyze(
      package(
        records: {
          'ayahs': [
            {
              'id': 'ayah-1',
              'surah_number': 1,
              'ayah_number': 1,
              'arabic_text': 'نَصٌّ مُخْتَلِفٌ',
              'created_at': '2026-11-10T00:00:00Z',
            },
          ],
        },
      ),
      authorization: authorization,
    );

    expect(
      result.records.single.disposition,
      ExistingRecordDisposition.conflict,
    );
    expect(result.canImport, isFalse);
    expect(result.errors, contains(startsWith('RECORD_CONTENT_CONFLICT')));
  });

  test('rejects release metadata conflict without changing existing release',
      () async {
    final releaseId =
        DatasetDatabasePreflight.releaseIdFor('preflight-test', '1.0.0');
    await database.customStatement(
      "INSERT INTO dataset_releases "
      "(id, version, description, created_at, schema_version, status) "
      "VALUES ('$releaseId', '1.0.0', 'Older description', "
      "'2026-11-10T00:00:00Z', 1, 'succeeded')",
    );

    final result = await preflight.analyze(
      package(),
      authorization: authorization,
    );

    expect(result.releaseExists, isTrue);
    expect(result.canImport, isFalse);
    expect(result.errors, contains(startsWith('RELEASE_METADATA_CONFLICT')));

    final row = await database.customSelect(
      'SELECT description, status FROM dataset_releases WHERE id = ?',
      variables: [Variable.withString(releaseId)],
    ).getSingle();
    expect(row.read<String>('description'), 'Older description');
    expect(row.read<String>('status'), 'succeeded');
  });

  test('loads existing stable IDs and only successful dependency releases',
      () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-existing', 1, 1, 'نَصٌّ', '2026-11-10T00:00:00Z')",
    );
    await database.customStatement(
      "INSERT INTO dataset_releases "
      "(id, version, created_at, schema_version, status) "
      "VALUES ('release-success', '1.0', '2026-11-10T00:00:00Z', 1, 'succeeded')",
    );
    await database.customStatement(
      "INSERT INTO dataset_releases "
      "(id, version, created_at, schema_version, status) "
      "VALUES ('release-pending', '1.0', '2026-11-10T00:00:00Z', 1, 'active')",
    );

    final ids = await preflight.loadExistingIds();
    final dependencies = await preflight.loadAvailableDependencyReferences();

    expect(ids['ayahs'], contains('ayah-existing'));
    expect(dependencies, contains('release-success'));
    expect(dependencies, isNot(contains('release-pending')));
  });

  test('checks composite keys and compares their full content', () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-1', 1, 1, 'نَصٌّ', '2026-11-10T00:00:00Z')",
    );
    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('variant-1', 'ayah-1', 'V-1', "
      "'2026-11-10T00:00:00Z', '2026-11-10T00:00:00Z')",
    );
    await database.customStatement(
      "INSERT INTO rules (id, name_ar, created_at) "
      "VALUES ('rule-1', 'إِدْغَام', '2026-11-10T00:00:00Z')",
    );
    await database.customStatement(
      "INSERT INTO variant_rules (variant_id, rule_id) "
      "VALUES ('variant-1', 'rule-1')",
    );

    final same = await preflight.analyze(
      package(
        entities: ['variant_rules'],
        records: {
          'variant_rules': [
            {'variant_id': 'variant-1', 'rule_id': 'rule-1'},
          ],
        },
      ),
      authorization: authorization,
    );
    expect(same.records.single.disposition, ExistingRecordDisposition.noOp);

    final newLink = await preflight.analyze(
      package(
        entities: ['variant_rules'],
        records: {
          'variant_rules': [
            {'variant_id': 'variant-1', 'rule_id': 'rule-2'},
          ],
        },
      ),
      authorization: authorization,
    );
    expect(
      newLink.records.single.disposition,
      ExistingRecordDisposition.insert,
    );
  });
}
