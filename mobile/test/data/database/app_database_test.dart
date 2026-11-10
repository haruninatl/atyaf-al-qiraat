import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:atyafalqiraat/data/database/app_database.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('retains the Stage 3, Stage 4, and Stage 5 tables at schema version 5',
      () async {
    expect(database.schemaVersion, 5);

    final tables = await database
        .customSelect(
          "SELECT name FROM sqlite_master "
          "WHERE type = 'table' AND name IN "
          "('ayahs', 'variants', 'variant_readings', 'qaris', 'riwayat', "
          "'turuq', 'transmission_associations', 'rules', 'variant_rules', 'references', 'meaning_insights', 'scholarly_claims', 'claim_references')",
        )
        .get();

    expect(tables.map((row) => row.read<String>('name')).toSet(), {
      'ayahs',
      'variants',
      'variant_readings',
      'qaris',
      'riwayat',
      'turuq',
      'transmission_associations',
      'rules',
      'variant_rules',
      'references',
      'meaning_insights',
      'scholarly_claims',
      'claim_references',
    });
  });

  test('enables SQLite foreign-key enforcement', () async {
    final result =
        await database.customSelect('PRAGMA foreign_keys').getSingle();

    expect(result.data['foreign_keys'], 1);
  });

  test('enforces the Surah number range', () async {
    await expectLater(
      database.customStatement(
        "INSERT INTO ayahs "
        "(id, surah_number, ayah_number, arabic_text, created_at) "
        "VALUES ('a-invalid', 115, 1, 'نص', '2026-11-09')",
      ),
      throwsA(anything),
    );
  });

  test('enforces unique Qur\'anic locations', () async {
    await database.customStatement(
      "INSERT INTO ayahs "
      "(id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('a-1', 1, 1, 'بِسْمِ اللَّهِ', '2026-11-09')",
    );

    await expectLater(
      database.customStatement(
        "INSERT INTO ayahs "
        "(id, surah_number, ayah_number, arabic_text, created_at) "
        "VALUES ('a-2', 1, 1, 'بِسْمِ اللَّهِ', '2026-11-09')",
      ),
      throwsA(anything),
    );
  });

  test('enforces Variant foreign keys and stable variant-code uniqueness',
      () async {
    await expectLater(
      database.customStatement(
        "INSERT INTO variants "
        "(id, ayah_id, variant_code, created_at, updated_at) "
        "VALUES ('v-invalid', 'missing-ayah', 'V-001', '2026-11-09', "
        "'2026-11-09')",
      ),
      throwsA(anything),
    );

    await database.customStatement(
      "INSERT INTO ayahs "
      "(id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('a-1', 1, 1, 'بِسْمِ اللَّهِ', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO variants "
      "(id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('v-1', 'a-1', 'V-001', '2026-11-09', '2026-11-09')",
    );

    await expectLater(
      database.customStatement(
        "INSERT INTO variants "
        "(id, ayah_id, variant_code, created_at, updated_at) "
        "VALUES ('v-2', 'a-1', 'V-001', '2026-11-09', '2026-11-09')",
      ),
      throwsA(anything),
    );
  });

  test('enforces VariantReading foreign keys', () async {
    await expectLater(
      database.customStatement(
        "INSERT INTO variant_readings "
        "(id, variant_id, reading_text_ar, created_at) "
        "VALUES ('vr-invalid', 'missing-variant', 'مَالِكِ', '2026-11-09')",
      ),
      throwsA(anything),
    );
  });

  test('supports multiple Variants per Ayah and multiple readings per Variant',
      () async {
    await database.customStatement(
      "INSERT INTO ayahs "
      "(id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('a-1', 1, 1, 'بِسْمِ اللَّهِ', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO variants "
      "(id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('v-1', 'a-1', 'V-001', '2026-11-09', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO variants "
      "(id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('v-2', 'a-1', 'V-002', '2026-11-09', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO variant_readings "
      "(id, variant_id, reading_text_ar, created_at) "
      "VALUES ('vr-1', 'v-1', 'مَالِكِ', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO variant_readings "
      "(id, variant_id, reading_text_ar, created_at) "
      "VALUES ('vr-2', 'v-1', 'مَلِكِ', '2026-11-09')",
    );

    final variantCount = await database
        .customSelect(
          "SELECT COUNT(*) AS count FROM variants WHERE ayah_id = 'a-1'",
        )
        .getSingle();
    final readingCount = await database
        .customSelect(
          "SELECT COUNT(*) AS count FROM variant_readings "
          "WHERE variant_id = 'v-1'",
        )
        .getSingle();

    expect(variantCount.read<int>('count'), 2);
    expect(readingCount.read<int>('count'), 2);
  });

  test('enforces uniqueness of canonical Qari order', () async {
    await database.customStatement(
      "INSERT INTO qaris (id, name_ar, canonical_order, created_at) "
      "VALUES ('q-1', 'نَافِع', 1, '2026-11-09')",
    );

    await expectLater(
      database.customStatement(
        "INSERT INTO qaris (id, name_ar, canonical_order, created_at) "
        "VALUES ('q-2', 'ابْنُ كَثِير', 1, '2026-11-09')",
      ),
      throwsA(anything),
    );
  });

  test('enforces the Qari → Riwayah → Tariq foreign-key hierarchy', () async {
    await expectLater(
      database.customStatement(
        "INSERT INTO riwayat (id, qari_id, name_ar, created_at) "
        "VALUES ('r-invalid', 'missing-qari', 'وَرْش', '2026-11-09')",
      ),
      throwsA(anything),
    );

    await database.customStatement(
      "INSERT INTO qaris (id, name_ar, canonical_order, created_at) "
      "VALUES ('q-1', 'نَافِع', 1, '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO riwayat (id, qari_id, name_ar, created_at) "
      "VALUES ('r-1', 'q-1', 'وَرْش', '2026-11-09')",
    );

    await expectLater(
      database.customStatement(
        "INSERT INTO turuq (id, riwayah_id, name_ar, created_at) "
        "VALUES ('t-invalid', 'missing-riwayah', 'طَرِيق', '2026-11-09')",
      ),
      throwsA(anything),
    );

    await database.customStatement(
      "INSERT INTO turuq (id, riwayah_id, name_ar, created_at) "
      "VALUES ('t-1', 'r-1', 'طَرِيق', '2026-11-09')",
    );
  });

  test('associates VariantReadings with Tariq without redundant hierarchy IDs',
      () async {
    await database.customStatement(
      "INSERT INTO ayahs "
      "(id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('a-1', 1, 1, 'بِسْمِ اللَّهِ', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO variants "
      "(id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('v-1', 'a-1', 'V-001', '2026-11-09', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO variant_readings "
      "(id, variant_id, reading_text_ar, created_at) "
      "VALUES ('vr-1', 'v-1', 'مَالِكِ', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO qaris (id, name_ar, canonical_order, created_at) "
      "VALUES ('q-1', 'نَافِع', 1, '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO riwayat (id, qari_id, name_ar, created_at) "
      "VALUES ('r-1', 'q-1', 'وَرْش', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO turuq (id, riwayah_id, name_ar, created_at) "
      "VALUES ('t-1', 'r-1', 'طَرِيق', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO transmission_associations "
      "(id, variant_reading_id, tariq_id, created_at) "
      "VALUES ('ta-1', 'vr-1', 't-1', '2026-11-09')",
    );

    final columns = await database
        .customSelect('PRAGMA table_info(transmission_associations)')
        .get();
    final columnNames =
        columns.map((row) => row.read<String>('name')).toSet();

    expect(
      columnNames,
      {'id', 'variant_reading_id', 'tariq_id', 'created_at'},
    );

    final associationCount = await database
        .customSelect(
          "SELECT COUNT(*) AS count FROM transmission_associations "
          "WHERE variant_reading_id = 'vr-1' AND tariq_id = 't-1'",
        )
        .getSingle();

    expect(associationCount.read<int>('count'), 1);
  });

  test('preserves original Arabic text and tashkīl', () async {
    const original = 'مَالِكِ';
    await database.customStatement(
      "INSERT INTO ayahs "
      "(id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('a-1', 1, 1, 'بِسْمِ اللَّهِ', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO variants "
      "(id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('v-1', 'a-1', 'V-001', '2026-11-09', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO variant_readings "
      "(id, variant_id, reading_text_ar, created_at) "
      "VALUES ('vr-1', 'v-1', '$original', '2026-11-09')",
    );

    final row = await database
        .customSelect(
          "SELECT reading_text_ar FROM variant_readings WHERE id = 'vr-1'",
        )
        .getSingle();

    expect(row.read<String>('reading_text_ar'), original);
  });

  test('creates Stage 5 tables and enforces Variant–Rule relationships',
      () async {
    final tables = await database
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name IN "
          "('rules', 'variant_rules', 'references', 'meaning_insights', "
          "'scholarly_claims', 'claim_references')",
        )
        .get();

    expect(tables.map((row) => row.read<String>('name')).toSet(), {
      'rules',
      'variant_rules',
      'references',
      'meaning_insights',
      'scholarly_claims',
      'claim_references',
    });

    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('a-1', 1, 1, 'بِسْمِ اللَّهِ', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('v-1', 'a-1', 'V-001', '2026-11-09', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO rules (id, name_ar, created_at) "
      "VALUES ('rule-1', 'إِدْغَام', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO variant_rules (variant_id, rule_id) "
      "VALUES ('v-1', 'rule-1')",
    );

    final link = await database
        .customSelect(
          "SELECT COUNT(*) AS count FROM variant_rules "
          "WHERE variant_id = 'v-1' AND rule_id = 'rule-1'",
        )
        .getSingle();
    expect(link.read<int>('count'), 1);

    await expectLater(
      database.customStatement(
        "INSERT INTO variant_rules (variant_id, rule_id) "
        "VALUES ('missing-variant', 'rule-1')",
      ),
      throwsA(anything),
    );
  });

  test('enforces exactly one scholarly claim subject and claim references',
      () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('a-1', 1, 1, 'بِسْمِ اللَّهِ', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('v-1', 'a-1', 'V-001', '2026-11-09', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO variant_readings (id, variant_id, reading_text_ar, created_at) "
      "VALUES ('vr-1', 'v-1', 'مَالِكِ', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO qaris (id, name_ar, canonical_order, created_at) "
      "VALUES ('q-1', 'نَافِع', 1, '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO riwayat (id, qari_id, name_ar, created_at) "
      "VALUES ('r-1', 'q-1', 'وَرْش', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO turuq (id, riwayah_id, name_ar, created_at) "
      "VALUES ('t-1', 'r-1', 'طَرِيق', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO transmission_associations "
      "(id, variant_reading_id, tariq_id, created_at) "
      "VALUES ('ta-1', 'vr-1', 't-1', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO rules (id, name_ar, created_at) "
      "VALUES ('rule-1', 'إِدْغَام', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO meaning_insights "
      "(id, variant_id, insight_type, interpretation_status, created_at, updated_at) "
      "VALUES ('mi-1', 'v-1', 'linguistic_observation', 'unreviewed', "
      "'2026-11-09', '2026-11-09')",
    );
    await database.customStatement(
      'INSERT INTO "references" (id, title_ar, created_at) '
      "VALUES ('ref-1', 'النَّشْر', '2026-11-09')",
    );

    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, variant_id, verification_status, created_at) "
      "VALUES ('claim-1', 'scholarly_statement', 'v-1', 'unreviewed', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, variant_reading_id, verification_status, created_at) "
      "VALUES ('claim-2', 'reading_attribution', 'vr-1', 'unreviewed', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, transmission_association_id, verification_status, created_at) "
      "VALUES ('claim-3', 'transmission_fact', 'ta-1', 'unreviewed', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, meaning_insight_id, verification_status, created_at) "
      "VALUES ('claim-4', 'interpretive_commentary', 'mi-1', 'unreviewed', '2026-11-09')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, rule_id, verification_status, created_at) "
      "VALUES ('claim-5', 'rule_statement', 'rule-1', 'unreviewed', '2026-11-09')",
    );

    await database.customStatement(
      "INSERT INTO claim_references "
      "(claim_id, reference_id, citation_detail, quotation_ar, quotation_en) "
      "VALUES ('claim-1', 'ref-1', 'vol. 1, p. 10', 'نص عربي', 'English translation')",
    );

    final citation = await database
        .customSelect(
          "SELECT COUNT(*) AS count FROM claim_references "
          "WHERE claim_id = 'claim-1' AND reference_id = 'ref-1'",
        )
        .getSingle();
    expect(citation.read<int>('count'), 1);

    await expectLater(
      database.customStatement(
        "INSERT INTO scholarly_claims "
        "(id, claim_type, verification_status, created_at) "
        "VALUES ('claim-none', 'scholarly_statement', 'unreviewed', '2026-11-09')",
      ),
      throwsA(anything),
    );
    await expectLater(
      database.customStatement(
        "INSERT INTO scholarly_claims "
        "(id, claim_type, variant_id, variant_reading_id, "
        "verification_status, created_at) "
        "VALUES ('claim-two', 'scholarly_statement', 'v-1', 'vr-1', "
        "'unreviewed', '2026-11-09')",
      ),
      throwsA(anything),
    );
    await expectLater(
      database.customStatement(
        "INSERT INTO scholarly_claims "
        "(id, claim_type, variant_id, verification_status, created_at) "
        "VALUES ('claim-invalid-fk', 'scholarly_statement', 'missing', "
        "'unreviewed', '2026-11-09')",
      ),
      throwsA(anything),
    );
  });


  test('creates Stage 6 import tracking tables at schema version 5', () async {
    expect(database.schemaVersion, 5);

    final rows = await database.customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name IN "
      "('dataset_releases', 'dataset_imports', 'import_errors')",
    ).get();

    expect(rows.map((row) => row.read<String>('name')).toSet(), {
      'dataset_releases',
      'dataset_imports',
      'import_errors',
    });

    final importIndexes = await database
        .customSelect('PRAGMA index_list(dataset_imports)')
        .get();
    final errorIndexes = await database
        .customSelect('PRAGMA index_list(import_errors)')
        .get();

    expect(
      importIndexes.map((row) => row.read<String>('name')),
      contains('idx_dataset_imports_dataset_release_id'),
    );
    expect(
      errorIndexes.map((row) => row.read<String>('name')),
      contains('idx_import_errors_import_id'),
    );
  });

  test('requires release and import status and defaults all counters to zero',
      () async {
    await database.customStatement(
      "INSERT INTO dataset_releases "
      "(id, version, created_at, schema_version, status) "
      "VALUES ('release-1', '1.0.0', '2026-11-10T00:00:00Z', 1, 'registered')",
    );
    await database.customStatement(
      "INSERT INTO dataset_imports "
      "(id, dataset_release_id, started_at, status) "
      "VALUES ('import-1', 'release-1', '2026-11-10T00:01:00Z', 'in_progress')",
    );

    final row = await database.customSelect(
      "SELECT records_processed, records_inserted, records_updated, "
      "records_rejected, error_count, completed_at "
      "FROM dataset_imports WHERE id = 'import-1'",
    ).getSingle();

    expect(row.read<int>('records_processed'), 0);
    expect(row.read<int>('records_inserted'), 0);
    expect(row.read<int>('records_updated'), 0);
    expect(row.read<int>('records_rejected'), 0);
    expect(row.read<int>('error_count'), 0);
    expect(row.data['completed_at'], isNull);

    await expectLater(
      database.customStatement(
        "INSERT INTO dataset_imports "
        "(id, dataset_release_id, started_at) "
        "VALUES ('import-no-status', 'release-1', '2026-11-10T00:02:00Z')",
      ),
      throwsA(anything),
    );
  });

  test('supports package-level import errors with no record or entity type',
      () async {
    await database.customStatement(
      "INSERT INTO dataset_releases "
      "(id, version, created_at, schema_version, status) "
      "VALUES ('release-1', '1.0.0', '2026-11-10T00:00:00Z', 1, 'registered')",
    );
    await database.customStatement(
      "INSERT INTO dataset_imports "
      "(id, dataset_release_id, started_at, status, error_count) "
      "VALUES ('import-1', 'release-1', '2026-11-10T00:01:00Z', "
      "'failed', 1)",
    );
    await database.customStatement(
      "INSERT INTO import_errors "
      "(id, import_id, error_code, error_message, created_at) "
      "VALUES ('error-1', 'import-1', 'INVALID_MANIFEST', "
      "'Manifest is invalid', '2026-11-10T00:01:01Z')",
    );

    final error = await database.customSelect(
      "SELECT record_id, entity_type FROM import_errors WHERE id = 'error-1'",
    ).getSingle();

    expect(error.data['record_id'], isNull);
    expect(error.data['entity_type'], isNull);
  });

  test('retains import logging after a production transaction rolls back',
      () async {
    await database.customStatement(
      "INSERT INTO dataset_releases "
      "(id, version, created_at, schema_version, status) "
      "VALUES ('release-1', '1.0.0', '2026-11-10T00:00:00Z', 1, 'registered')",
    );
    await database.customStatement(
      "INSERT INTO dataset_imports "
      "(id, dataset_release_id, started_at, status) "
      "VALUES ('import-1', 'release-1', '2026-11-10T00:01:00Z', 'in_progress')",
    );

    await expectLater(
      database.transaction(() async {
        await database.customStatement(
          "INSERT INTO variants "
          "(id, ayah_id, variant_code, created_at, updated_at) "
          "VALUES ('variant-uncommitted', 'missing-ayah', 'V-FAIL', "
          "'2026-11-10T00:01:02Z', '2026-11-10T00:01:02Z')",
        );
      }),
      throwsA(anything),
    );

    await database.customStatement(
      "INSERT INTO import_errors "
      "(id, import_id, error_code, error_message, created_at) "
      "VALUES ('error-1', 'import-1', 'FOREIGN_KEY_FAILURE', "
      "'Production transaction rolled back', '2026-11-10T00:01:03Z')",
    );
    await database.customStatement(
      "UPDATE dataset_imports SET status = 'failed', "
      "completed_at = '2026-11-10T00:01:04Z', error_count = 1 "
      "WHERE id = 'import-1'",
    );

    final productionRows = await database.customSelect(
      "SELECT COUNT(*) AS count FROM variants "
      "WHERE id = 'variant-uncommitted'",
    ).getSingle();
    final logRows = await database.customSelect(
      "SELECT COUNT(*) AS count FROM import_errors WHERE import_id = 'import-1'",
    ).getSingle();
    final importRow = await database.customSelect(
      "SELECT status, error_count FROM dataset_imports WHERE id = 'import-1'",
    ).getSingle();

    expect(productionRows.read<int>('count'), 0);
    expect(logRows.read<int>('count'), 1);
    expect(importRow.read<String>('status'), 'failed');
    expect(importRow.read<int>('error_count'), 1);
  });

  test('enforces import tracking foreign keys', () async {
    await expectLater(
      database.customStatement(
        "INSERT INTO dataset_imports "
        "(id, dataset_release_id, started_at, status) "
        "VALUES ('import-invalid', 'missing-release', "
        "'2026-11-10T00:00:00Z', 'in_progress')",
      ),
      throwsA(anything),
    );
    await expectLater(
      database.customStatement(
        "INSERT INTO import_errors "
        "(id, import_id, error_code, error_message, created_at) "
        "VALUES ('error-invalid', 'missing-import', 'ERR', 'message', "
        "'2026-11-10T00:00:00Z')",
      ),
      throwsA(anything),
    );
  });

}
