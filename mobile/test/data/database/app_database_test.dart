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

  test('creates the Stage 3 core tables at schema version 2', () async {
    expect(database.schemaVersion, 2);

    final tables = await database
        .customSelect(
          "SELECT name FROM sqlite_master "
          "WHERE type = 'table' AND name IN "
          "('ayahs', 'variants', 'variant_readings')",
        )
        .get();

    expect(tables.map((row) => row.read<String>('name')).toSet(), {
      'ayahs',
      'variants',
      'variant_readings',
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
}
