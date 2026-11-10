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

  const authorization = ScholarlyAuthorizationAssertion(
    datasetId: 'mapping-fixture',
    version: '1.0.0',
    authorizationReference: 'synthetic-test-authorization',
  );

  const timestamp = '2026-11-10T00:00:00Z';

  final fixtures = <String, List<Map<String, dynamic>>>{
    'ayahs': [
      {
        'id': 'ayah-1',
        'surah_number': 1,
        'ayah_number': 1,
        'arabic_text': 'نَصٌّ تَجْرِيبِيٌّ',
        'created_at': timestamp,
      },
    ],
    'qaris': [
      {
        'id': 'qari-1',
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
        'id': 'rule-1',
        'name_ar': 'قَاعِدَةٌ تَجْرِيبِيَّةٌ',
        'name_en': 'Synthetic rule',
        'description_ar': null,
        'description_en': null,
        'created_at': timestamp,
      },
    ],
    'references': [
      {
        'id': 'reference-1',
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
        'id': 'variant-1',
        'ayah_id': 'ayah-1',
        'variant_code': 'SYN-1',
        'description_ar': null,
        'description_en': null,
        'created_at': timestamp,
        'updated_at': timestamp,
      },
    ],
    'variant_readings': [
      {
        'id': 'reading-1',
        'variant_id': 'variant-1',
        'reading_text_ar': 'قِرَاءَةٌ تَجْرِيبِيَّةٌ',
        'description': null,
        'created_at': timestamp,
      },
    ],
    'riwayat': [
      {
        'id': 'riwayah-1',
        'qari_id': 'qari-1',
        'name_ar': 'رِوَايَةٌ تَجْرِيبِيَّةٌ',
        'name_en': 'Synthetic Riwayah',
        'created_at': timestamp,
      },
    ],
    'turuq': [
      {
        'id': 'tariq-1',
        'riwayah_id': 'riwayah-1',
        'name_ar': 'طَرِيقٌ تَجْرِيبِيٌّ',
        'name_en': 'Synthetic Tariq',
        'created_at': timestamp,
      },
    ],
    'transmission_associations': [
      {
        'id': 'association-1',
        'variant_reading_id': 'reading-1',
        'tariq_id': 'tariq-1',
        'created_at': timestamp,
      },
    ],
    'variant_rules': [
      {'variant_id': 'variant-1', 'rule_id': 'rule-1'},
    ],
    'meaning_insights': [
      {
        'id': 'insight-1',
        'variant_id': 'variant-1',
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
        'id': 'claim-1',
        'claim_type': 'synthetic',
        'variant_id': 'variant-1',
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
        'claim_id': 'claim-1',
        'reference_id': 'reference-1',
        'citation_detail': null,
        'quotation_ar': null,
        'quotation_en': null,
      },
    ],
  };

  test('all thirteen non-empty entity mappings match persisted SQLite columns',
      () async {
    // Seed each table using the exact package field names. This independently
    // exercises every mapped SQL column, including nullable fields and links.
    for (final entry in fixtures.entries) {
      for (final record in entry.value) {
        final columns = record.keys.map((key) => '"$key"').join(', ');
        final placeholders = List.filled(record.length, '?').join(', ');
        await database.customStatement(
          'INSERT INTO "${entry.key}" ($columns) VALUES ($placeholders)',
          record.values.toList(),
        );
      }
    }

    final manifest = <String, dynamic>{
      'dataset_id': 'mapping-fixture',
      'version': '1.0.0',
      'schema_version': 1,
      'description': 'Synthetic mapping verification',
      'created_at': timestamp,
      'included_entities': fixtures.keys.toList(),
      'record_counts': {
        for (final entry in fixtures.entries) entry.key: entry.value.length,
      },
      'dependencies': <String>[],
      'approval_status': 'synthetic-test-only',
    };

    final package = DatasetPackage(
      manifest: manifest,
      records: fixtures,
    );

    final result = await preflight.analyze(
      package,
      authorization: authorization,
    );

    expect(result.errors, isEmpty);
    expect(result.records, hasLength(13));
    expect(
      result.records.map((record) => record.disposition).toSet(),
      {ExistingRecordDisposition.noOp},
    );
    expect(result.canImport, isTrue);
  });

  for (final entity in ['ayahs', 'variants', 'qaris']) {
    test('$entity natural unique-key collision is rejected', () async {
      final existing = fixtures[entity]!.single;
      if (entity == 'variants') {
        final ayah = fixtures['ayahs']!.single;
        await database.customStatement(
          'INSERT INTO "ayahs" ("id", "surah_number", "ayah_number", '
          '"arabic_text", "created_at") VALUES (?, ?, ?, ?, ?)',
          [
            ayah['id'],
            ayah['surah_number'],
            ayah['ayah_number'],
            ayah['arabic_text'],
            ayah['created_at'],
          ],
        );
      }
      final columns = existing.keys.map((key) => '"$key"').join(', ');
      final placeholders = List.filled(existing.length, '?').join(', ');
      await database.customStatement(
        'INSERT INTO "$entity" ($columns) VALUES ($placeholders)',
        existing.values.toList(),
      );

      final incoming = Map<String, dynamic>.from(existing)
        ..['id'] = 'different-stable-id';
      final package = DatasetPackage(
        manifest: {
          'dataset_id': 'natural-key-fixture',
          'version': '1.0.0',
          'schema_version': 1,
          'description': 'Synthetic unique-key test',
          'created_at': timestamp,
          'included_entities': [entity],
          'record_counts': {entity: 1},
          'dependencies': <String>[],
          'approval_status': 'synthetic-test-only',
        },
        records: {entity: [incoming]},
      );

      final result = await preflight.analyze(
        package,
        authorization: const ScholarlyAuthorizationAssertion(
          datasetId: 'natural-key-fixture',
          version: '1.0.0',
          authorizationReference: 'synthetic-test-authorization',
        ),
      );

      expect(result.records, hasLength(1));
      expect(
        result.records.single.disposition,
        ExistingRecordDisposition.conflict,
      );
      expect(result.canImport, isFalse);
      expect(
        result.errors.any((error) => error.contains('RECORD_CONTENT_CONFLICT')),
        isTrue,
      );
    });
  }

}
