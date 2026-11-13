import 'dart:io';

import 'package:atyafalqiraat/data/database/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<({AppDatabase database, Directory directory})> openLegacyDatabase(
    int version, {bool invalidReference = false}) async {
    final directory = await Directory.systemTemp.createTemp('atyaf-v$version-');
    final file = File('${directory.path}/legacy.sqlite');

    final database = AppDatabase.forTesting(
      NativeDatabase(
        file,
        setup: (rawDatabase) {
          final statements = [
            'PRAGMA foreign_keys = ON',
            'CREATE TABLE ayahs (id TEXT PRIMARY KEY NOT NULL)',
            'CREATE TABLE variants (id TEXT PRIMARY KEY NOT NULL)',
            'CREATE TABLE variant_readings (id TEXT PRIMARY KEY NOT NULL)',
            'CREATE TABLE qaris (id TEXT PRIMARY KEY NOT NULL)',
            'CREATE TABLE transmission_associations (id TEXT PRIMARY KEY NOT NULL)',
            'CREATE TABLE rules (id TEXT PRIMARY KEY NOT NULL)',
            'CREATE TABLE meaning_insights (id TEXT PRIMARY KEY NOT NULL)',
            'CREATE TABLE "references" (id TEXT PRIMARY KEY NOT NULL)',
            'CREATE TABLE scholarly_claims ('
                'id TEXT PRIMARY KEY NOT NULL, '
                'claim_type TEXT NOT NULL, '
                'variant_id TEXT REFERENCES variants(id), '
                'variant_reading_id TEXT REFERENCES variant_readings(id), '
                'transmission_association_id TEXT REFERENCES transmission_associations(id), '
                'meaning_insight_id TEXT REFERENCES meaning_insights(id), '
                'rule_id TEXT REFERENCES rules(id), '
                'claim_text_ar TEXT, '
                'claim_text_en TEXT, '
                'verification_status TEXT NOT NULL, '
                'created_at TEXT NOT NULL, '
                'CHECK ((variant_id IS NOT NULL) + '
                '(variant_reading_id IS NOT NULL) + '
                '(transmission_association_id IS NOT NULL) + '
                '(meaning_insight_id IS NOT NULL) + '
                '(rule_id IS NOT NULL) = 1))',
            'CREATE INDEX idx_scholarly_claims_variant_id ON scholarly_claims(variant_id)',
            'CREATE INDEX idx_scholarly_claims_variant_reading_id ON scholarly_claims(variant_reading_id)',
            'CREATE INDEX idx_scholarly_claims_transmission_association_id ON scholarly_claims(transmission_association_id)',
            'CREATE INDEX idx_scholarly_claims_meaning_insight_id ON scholarly_claims(meaning_insight_id)',
            'CREATE INDEX idx_scholarly_claims_rule_id ON scholarly_claims(rule_id)',
            'CREATE TABLE claim_references ('
                'claim_id TEXT NOT NULL REFERENCES scholarly_claims(id), '
                'reference_id TEXT NOT NULL REFERENCES "references"(id), '
                'citation_detail TEXT, '
                'quotation_ar TEXT, '
                'quotation_en TEXT, '
                'PRIMARY KEY (claim_id, reference_id))',
            'INSERT INTO variants (id) VALUES ("variant-1")',
            'INSERT INTO variant_readings (id) VALUES ("reading-1")',
            'INSERT INTO transmission_associations (id) VALUES ("association-1")',
            'INSERT INTO rules (id) VALUES ("rule-1")',
            'INSERT INTO meaning_insights (id) VALUES ("insight-1")',
            'INSERT INTO ayahs (id) VALUES ("ayah-1")',
            'INSERT INTO qaris (id) VALUES ("qari-1")',
            'INSERT INTO "references" (id) VALUES ("reference-1"), ("reference-2")',
            "INSERT INTO scholarly_claims "
                "(id, claim_type, variant_id, claim_text_ar, claim_text_en, verification_status, created_at) "
                "VALUES ('claim-variant', 'scholarly_statement', 'variant-1', 'نَصٌّ عَرَبِيٌّ', 'Arabic text', 'approved', '2026-11-01')",
            "INSERT INTO scholarly_claims "
                "(id, claim_type, variant_reading_id, claim_text_ar, claim_text_en, verification_status, created_at) "
                "VALUES ('claim-reading', 'reading_attribution', 'reading-1', 'قِرَاءَةٌ', 'Reading', 'under_review', '2026-11-02')",
            "INSERT INTO scholarly_claims "
                "(id, claim_type, transmission_association_id, claim_text_ar, claim_text_en, verification_status, created_at) "
                "VALUES ('claim-transmission', 'transmission_fact', 'association-1', 'نَقْلٌ', 'Transmission', 'unreviewed', '2026-11-03')",
            "INSERT INTO scholarly_claims "
                "(id, claim_type, meaning_insight_id, claim_text_ar, claim_text_en, verification_status, created_at) "
                "VALUES ('claim-meaning', 'interpretive_commentary', 'insight-1', 'مَعْنًى', 'Meaning', 'rejected', '2026-11-04')",
            "INSERT INTO scholarly_claims "
                "(id, claim_type, rule_id, claim_text_ar, claim_text_en, verification_status, created_at) "
                "VALUES ('claim-rule', 'rule_statement', 'rule-1', 'حُكْمٌ', 'Rule', 'superseded', '2026-11-05')",
            "INSERT INTO claim_references "
                "(claim_id, reference_id, citation_detail, quotation_ar, quotation_en) "
                "VALUES ('claim-variant', 'reference-1', 'ج ١، ص ١٠', 'اقتباس عربي', 'English quotation')",
            "INSERT INTO claim_references "
                "(claim_id, reference_id, citation_detail, quotation_ar, quotation_en) "
                "VALUES ('claim-variant', 'reference-2', 'ج ٢، ص ٢٠', 'اقتباس ثانٍ', 'Second quotation')",
            'PRAGMA user_version = $version',
          ];

          for (final statement in statements) {
            rawDatabase.execute(statement);
          }
        },
      ),
    );

    // Keep the directory alive for the lifetime of this database. The caller
    // closes the connection and removes the temporary directory in each test.
    if (invalidReference) {
      rawDatabase.execute('PRAGMA foreign_keys = OFF');
      rawDatabase.execute(
        "INSERT INTO claim_references "
        "(claim_id, reference_id, citation_detail) "
        "VALUES ('claim-variant', 'missing-reference', 'invalid fixture')",
      );
      rawDatabase.execute('PRAGMA foreign_keys = ON');
    }

    return (database: database, directory: directory);
  }

  test('migrates persisted v5 claims and claim references without data loss',
      () async {
    final fixture = await openLegacyDatabase(5);
    final database = fixture.database;
    addTearDown(() async {
      await database.close();
      await fixture.directory.delete(recursive: true);
    });

    expect(database.schemaVersion, 6);

    final claims = await database.customSelect(
      'SELECT id, claim_type, claim_text_ar, claim_text_en, '
      'verification_status, created_at, ayah_id, qari_id '
      'FROM scholarly_claims ORDER BY id',
    ).get();

    expect(claims, hasLength(5));
    expect(
      claims.map((row) => row.read<String>('id')).toList(),
      [
        'claim-meaning',
        'claim-reading',
        'claim-rule',
        'claim-transmission',
        'claim-variant',
      ],
    );
    expect(
      claims.map((row) => row.read<String>('verification_status')).toSet(),
      {'approved', 'under_review', 'unreviewed', 'rejected', 'superseded'},
    );
    expect(claims.every((row) => row.data['ayah_id'] == null), isTrue);
    expect(claims.every((row) => row.data['qari_id'] == null), isTrue);
    expect(
      claims.firstWhere((row) => row.read<String>('id') == 'claim-variant')
          .read<String>('claim_text_ar'),
      'نَصٌّ عَرَبِيٌّ',
    );

    final citations = await database.customSelect(
      'SELECT claim_id, reference_id, citation_detail, quotation_ar, quotation_en '
      'FROM claim_references ORDER BY reference_id',
    ).get();
    expect(citations, hasLength(2));
    expect(citations[0].read<String>('quotation_ar'), 'اقتباس عربي');
    expect(citations[1].read<String>('quotation_en'), 'Second quotation');

    final violations =
        await database.customSelect('PRAGMA foreign_key_check').get();
    expect(violations, isEmpty);

    final foreignKeys =
        await database.customSelect('PRAGMA foreign_keys').getSingle();
    expect(foreignKeys.read<int>('foreign_keys'), 1);

    final indexes =
        await database.customSelect('PRAGMA index_list(scholarly_claims)').get();
    final indexNames = indexes.map((row) => row.read<String>('name')).toSet();
    expect(indexNames, containsAll({
      'idx_scholarly_claims_variant_id',
      'idx_scholarly_claims_variant_reading_id',
      'idx_scholarly_claims_transmission_association_id',
      'idx_scholarly_claims_meaning_insight_id',
      'idx_scholarly_claims_rule_id',
      'idx_scholarly_claims_ayah_id',
      'idx_scholarly_claims_qari_id',
    }));

    final referenceForeignKeys = await database
        .customSelect('PRAGMA foreign_key_list(claim_references)')
        .get();
    expect(
      referenceForeignKeys.map((row) => row.read<String>('table')),
      contains('scholarly_claims'),
    );
  });

  test('supports Ayah and Qari claims and enforces all seven subjects',
      () async {
    final fixture = await openLegacyDatabase(5);
    final database = fixture.database;
    addTearDown(() async {
      await database.close();
      await fixture.directory.delete(recursive: true);
    });

    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, ayah_id, verification_status, created_at) "
      "VALUES ('claim-ayah', 'revelation_context', 'ayah-1', 'unreviewed', '2026-11-13')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, qari_id, verification_status, created_at) "
      "VALUES ('claim-qari', 'reciter_history', 'qari-1', 'unreviewed', '2026-11-13')",
    );

    await expectLater(
      database.customStatement(
        "INSERT INTO scholarly_claims "
        "(id, claim_type, ayah_id, qari_id, verification_status, created_at) "
        "VALUES ('claim-two-new', 'invalid', 'ayah-1', 'qari-1', 'unreviewed', '2026-11-13')",
      ),
      throwsA(anything),
    );
    await expectLater(
      database.customStatement(
        "INSERT INTO scholarly_claims "
        "(id, claim_type, ayah_id, verification_status, created_at) "
        "VALUES ('claim-invalid-ayah', 'revelation_context', 'missing', 'unreviewed', '2026-11-13')",
      ),
      throwsA(anything),
    );
    await expectLater(
      database.customStatement(
        "INSERT INTO scholarly_claims "
        "(id, claim_type, qari_id, verification_status, created_at) "
        "VALUES ('claim-invalid-qari', 'reciter_history', 'missing', 'unreviewed', '2026-11-13')",
      ),
      throwsA(anything),
    );
    await expectLater(
      database.customStatement(
        "INSERT INTO scholarly_claims "
        "(id, claim_type, verification_status, created_at) "
        "VALUES ('claim-no-subject', 'invalid', 'unreviewed', '2026-11-13')",
      ),
      throwsA(anything),
    );
  });


  test('rolls back the rebuild when foreign-key validation fails', () async {
    final fixture = await openLegacyDatabase(5, invalidReference: true);
    final database = fixture.database;

    await expectLater(
      database.customSelect('PRAGMA user_version').get(),
      throwsA(anything),
    );
    await database.close();

    final inspector = AppDatabase.forTesting(
      NativeDatabase(
        File('${fixture.directory.path}/legacy.sqlite'),
        enableMigrations: false,
      ),
    );
    addTearDown(() async {
      await inspector.close();
      await fixture.directory.delete(recursive: true);
    });

    final version =
        await inspector.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 5);

    final columns = await inspector
        .customSelect('PRAGMA table_info(scholarly_claims)')
        .get();
    final columnNames = columns.map((row) => row.read<String>('name')).toSet();
    expect(columnNames, isNot(contains('ayah_id')));
    expect(columnNames, isNot(contains('qari_id')));

    final claims = await inspector
        .customSelect('SELECT COUNT(*) AS count FROM scholarly_claims')
        .getSingle();
    expect(claims.read<int>('count'), 5);

    final citations = await inspector
        .customSelect('SELECT COUNT(*) AS count FROM claim_references')
        .getSingle();
    expect(citations.read<int>('count'), 3);
  });

  test('upgrades a v4 database through the existing v5 step and into v6',
      () async {
    final fixture = await openLegacyDatabase(4);
    final database = fixture.database;
    addTearDown(() async {
      await database.close();
      await fixture.directory.delete(recursive: true);
    });

    expect(database.schemaVersion, 6);
    final rows = await database.customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name IN "
      "('dataset_releases', 'dataset_imports', 'import_errors')",
    ).get();
    expect(rows.map((row) => row.read<String>('name')).toSet(), {
      'dataset_releases',
      'dataset_imports',
      'import_errors',
    });

    final columns =
        await database.customSelect('PRAGMA table_info(scholarly_claims)').get();
    expect(columns.map((row) => row.read<String>('name')), containsAll({
      'ayah_id',
      'qari_id',
    }));
  });
}
