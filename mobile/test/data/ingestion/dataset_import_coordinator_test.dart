import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:atyafalqiraat/data/database/app_database.dart';
import 'package:atyafalqiraat/data/ingestion/dataset_database_preflight.dart';
import 'package:atyafalqiraat/data/ingestion/dataset_import_coordinator.dart';
import 'package:atyafalqiraat/data/ingestion/dataset_package_reader.dart';

void main() {
  late AppDatabase database;
  late DatasetDatabasePreflight preflight;
  late DatasetImportCoordinator coordinator;
  var id = 0;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    preflight = DatasetDatabasePreflight(database);
    coordinator = DatasetImportCoordinator(
      database: database,
      preflight: preflight,
      clock: () => DateTime.utc(2026, 11, 10, 12),
      idGenerator: () => 'synthetic-id-${id++}',
    );
  });

  tearDown(() async {
    await database.close();
  });

  DatasetPackage package({
    String datasetId = 'coordinator-test',
    String version = '1.0.0',
    List<String> entities = const ['ayahs'],
    Map<String, List<Map<String, dynamic>>> records = const {},
    Map<String, dynamic> overrides = const {},
  }) {
    final manifest = <String, dynamic>{
      'dataset_id': datasetId,
      'version': version,
      'schema_version': 1,
      'description': 'Synthetic coordinator fixture',
      'created_at': '2026-11-10T00:00:00Z',
      'included_entities': entities,
      'record_counts': {
        for (final entity in entities) entity: records[entity]?.length ?? 0,
      },
      'dependencies': <String>[],
      'approval_status': 'not-an-authorization',
    }..addAll(overrides);
    return DatasetPackage(
      manifest: manifest,
      records: {
        for (final entity in entities)
          entity: List<Map<String, dynamic>>.unmodifiable(
            records[entity] ?? const [],
          ),
      },
    );
  }

  const authorization = ScholarlyAuthorizationAssertion(
    datasetId: 'coordinator-test',
    version: '1.0.0',
    authorizationReference: 'trusted-external-test-reference',
  );

  test('starts a new active attempt and resolves deterministic release', () async {
    final current = await coordinator.startAttempt(package());
    final sameReleaseRetry = await coordinator.startAttempt(package());

    expect(current.releaseId, sameReleaseRetry.releaseId);
    expect(current.importId, isNot(sameReleaseRetry.importId));

    final rows = await database.customSelect(
      'SELECT id, status, completed_at FROM dataset_imports ORDER BY started_at',
    ).get();
    expect(rows, hasLength(2));
    expect(rows.every((row) => row.read<String>('status') == 'active'), isTrue);
    expect(rows.every((row) => row.data['completed_at'] == null), isTrue);

    final releases = await database.customSelect(
      'SELECT id, status FROM dataset_releases',
    ).get();
    expect(releases, hasLength(1));
    expect(releases.single.read<String>('id'), current.releaseId);
  });

  test('can audit entity validation failure after manifest tracking begins',
      () async {
    final manifest = package().manifest;
    final session = await coordinator.startAttemptFromManifest(manifest);

    await coordinator.recordFailure(
      session: session,
      errorCode: 'PACKAGE_VALIDATION_FAILURE',
      errorMessage: 'Synthetic malformed entity fixture',
    );

    final attempt = await database.customSelect(
      'SELECT status, error_count FROM dataset_imports WHERE id = ?',
      variables: [Variable.withString(session.importId)],
    ).getSingle();
    expect(attempt.read<String>('status'), 'failed');
    expect(attempt.read<int>('error_count'), 1);
  });

  test('manifest approval metadata does not satisfy authorization gate', () async {
    final session = await coordinator.startAttempt(package(
      overrides: {
        'approval_status': 'approved',
        'approved_at': '2026-11-10T00:00:00Z',
      },
    ));

    final prepared = await coordinator.prepare(session: session);

    expect(prepared.canProceed, isFalse);
    final attempt = await database.customSelect(
      'SELECT status, error_count, records_rejected FROM dataset_imports WHERE id = ?',
      variables: [Variable.withString(session.importId)],
    ).getSingle();
    expect(attempt.read<String>('status'), 'failed');
    expect(attempt.read<int>('error_count'), 1);
    expect(attempt.read<int>('records_rejected'), 0);

    final error = await database.customSelect(
      'SELECT record_id, entity_type, error_code FROM import_errors WHERE import_id = ?',
      variables: [Variable.withString(session.importId)],
    ).getSingle();
    expect(error.data['record_id'], isNull);
    expect(error.data['entity_type'], isNull);
    expect(error.read<String>('error_code'), 'SCHOLARLY_AUTHORIZATION_REQUIRED');
  });

  test('matching external authorization leaves a ready attempt active', () async {
    final session = await coordinator.startAttempt(package());
    final prepared = await coordinator.prepare(
      session: session,
      authorization: authorization,
    );

    expect(prepared.canProceed, isTrue);
    final attempt = await database.customSelect(
      'SELECT status, records_processed, records_rejected, error_count '
      'FROM dataset_imports WHERE id = ?',
      variables: [Variable.withString(session.importId)],
    ).getSingle();
    expect(attempt.read<String>('status'), 'active');
    expect(attempt.read<int>('records_processed'), 0);
    expect(attempt.read<int>('records_rejected'), 0);
    expect(attempt.read<int>('error_count'), 0);
  });

  test('records success and final counters after production commit', () async {
    final currentPackage = package(
      records: {
        'ayahs': [
          {
            'id': 'committed-ayah',
            'surah_number': 1,
            'ayah_number': 1,
            'arabic_text': 'الْحَمْدُ لِلَّهِ',
            'created_at': '2026-11-10T00:00:00Z',
          },
        ],
      },
    );
    final session = await coordinator.startAttempt(currentPackage);
    final prepared = await coordinator.prepare(
      session: session,
      authorization: authorization,
    );
    expect(prepared.canProceed, isTrue);

    // Simulate the transactional writer having committed its production row.
    await database.transaction(() async {
      await database.customStatement(
        'INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) '
        'VALUES (?, ?, ?, ?, ?)',
        [
          'committed-ayah',
          1,
          1,
          'الْحَمْدُ لِلَّهِ',
          '2026-11-10T00:00:00Z',
        ],
      );
    });

    await coordinator.recordCommittedImport(
      preparation: prepared,
      recordsInserted: 1,
      recordsUpdated: 0,
    );

    final attempt = await database.customSelect(
      'SELECT status, completed_at, records_processed, records_inserted, '
      'records_updated, records_rejected, error_count '
      'FROM dataset_imports WHERE id = ?',
      variables: [Variable.withString(session.importId)],
    ).getSingle();
    expect(attempt.read<String>('status'), 'succeeded');
    expect(attempt.data['completed_at'], isNotNull);
    expect(attempt.read<int>('records_processed'), 1);
    expect(attempt.read<int>('records_inserted'), 1);
    expect(attempt.read<int>('records_updated'), 0);
    expect(attempt.read<int>('records_rejected'), 0);
    expect(attempt.read<int>('error_count'), 0);

    final release = await database.customSelect(
      'SELECT status FROM dataset_releases WHERE id = ?',
      variables: [Variable.withString(session.releaseId)],
    ).getSingle();
    expect(release.read<String>('status'), 'succeeded');
  });

  test('persists preflight conflicts and fails attempt without production writes',
      () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('existing-ayah', 1, 1, 'النَّصُّ الْأَصْلِيُّ', '2026-11-10T00:00:00Z')",
    );
    final session = await coordinator.startAttempt(package(
      records: {
        'ayahs': [
          {
            'id': 'existing-ayah',
            'surah_number': 1,
            'ayah_number': 1,
            'arabic_text': 'نَصٌّ مُخْتَلِفٌ',
            'created_at': '2026-11-10T00:00:00Z',
          },
        ],
      },
    ));

    final prepared = await coordinator.prepare(
      session: session,
      authorization: authorization,
    );

    expect(prepared.canProceed, isFalse);
    final attempt = await database.customSelect(
      'SELECT status, records_processed, records_rejected, error_count '
      'FROM dataset_imports WHERE id = ?',
      variables: [Variable.withString(session.importId)],
    ).getSingle();
    expect(attempt.read<String>('status'), 'failed');
    expect(attempt.read<int>('records_processed'), 1);
    expect(attempt.read<int>('records_rejected'), 1);
    expect(attempt.read<int>('error_count'), 1);

    final diagnostic = await database.customSelect(
      'SELECT record_id, entity_type, error_code FROM import_errors WHERE import_id = ?',
      variables: [Variable.withString(session.importId)],
    ).getSingle();
    expect(diagnostic.read<String>('error_code'), 'RECORD_CONTENT_CONFLICT');
    expect(diagnostic.read<String>('record_id'), 'existing-ayah');
    expect(diagnostic.read<String>('entity_type'), 'ayahs');

    final productionCount = await database.customSelect(
      "SELECT COUNT(*) AS count FROM ayahs WHERE id = 'existing-ayah'",
    ).getSingle();
    expect(productionCount.read<int>('count'), 1);
  });

  test('records package-level failures with nullable record and entity fields',
      () async {
    final session = await coordinator.startAttempt(package());
    await coordinator.recordFailure(
      session: session,
      errorCode: 'PACKAGE_READ_FAILURE',
      errorMessage: 'Synthetic package-level failure',
    );

    final row = await database.customSelect(
      'SELECT record_id, entity_type, error_code FROM import_errors WHERE import_id = ?',
      variables: [Variable.withString(session.importId)],
    ).getSingle();
    expect(row.data['record_id'], isNull);
    expect(row.data['entity_type'], isNull);
    expect(row.read<String>('error_code'), 'PACKAGE_READ_FAILURE');
  });

  test('failed retry does not invalidate a previously successful release',
      () async {
    final initial = await coordinator.startAttempt(package());
    await database.customStatement(
      "UPDATE dataset_releases SET status = 'succeeded' WHERE id = ?",
      [initial.releaseId],
    );

    final retry = await coordinator.startAttempt(package());
    final failed = await coordinator.prepare(session: retry);
    expect(failed.canProceed, isFalse);

    final release = await database.customSelect(
      'SELECT status FROM dataset_releases WHERE id = ?',
      variables: [Variable.withString(initial.releaseId)],
    ).getSingle();
    expect(release.read<String>('status'), 'succeeded');
  });

  test('marks abandoned active attempts interrupted without resuming them',
      () async {
    final first = await coordinator.startAttempt(package());
    final second = await coordinator.startAttempt(package(
      datasetId: 'another-dataset',
    ));

    final recovered = await coordinator.recoverInterruptedImports();

    expect(recovered, 2);
    final rows = await database.customSelect(
      'SELECT status, completed_at FROM dataset_imports',
    ).get();
    expect(rows.every((row) => row.read<String>('status') == 'interrupted'), isTrue);
    expect(rows.every((row) => row.data['completed_at'] != null), isTrue);

    final third = await coordinator.startAttempt(package());
    expect(third.importId, isNot(first.importId));
    expect(third.importId, isNot(second.importId));
  });
}
