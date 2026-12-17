import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/data/database/app_database.dart';
import 'package:atyafalqiraat/features/explorer/data/variant_explorer_repository.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('fans Rule-subject claim references out only to Variants linked to that Rule',
      () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-a', 2, 1, 'الم', '2026-11-15'), "
      "('ayah-b', 2, 2, 'ذَٰلِكَ الْكِتَابُ', '2026-11-15'), "
      "('ayah-c', 2, 3, 'الَّذِينَ يُؤْمِنُونَ', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('variant-a', 'ayah-a', 'V-A', '2026-11-15', '2026-11-15'), "
      "('variant-b', 'ayah-b', 'V-B', '2026-11-15', '2026-11-15'), "
      "('variant-c', 'ayah-c', 'V-C', '2026-11-15', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO rules (id, name_ar, name_en, created_at) "
      "VALUES ('rule-shared', 'الإِدْغَامُ', 'Idgham', '2026-11-15'), "
      "('rule-other', 'الإِخْفَاءُ', 'Ikhfa', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO variant_rules (variant_id, rule_id) "
      "VALUES ('variant-a', 'rule-shared'), "
      "('variant-b', 'rule-shared'), "
      "('variant-c', 'rule-other')",
    );
    await database.customStatement(
      'INSERT INTO "references" (id, title_ar, author_ar, created_at) '
      "VALUES ('reference-shared', 'التيسير في القراءات', 'الداني', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, rule_id, verification_status, created_at) "
      "VALUES ('claim-shared', 'rule_statement', 'rule-shared', "
      "'unreviewed', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO claim_references (claim_id, reference_id, citation_detail) "
      "VALUES ('claim-shared', 'reference-shared', 'باب الإدغام، ص ٤٢')",
    );

    final items = await VariantExplorerRepository(database).loadItems();
    final first = items.singleWhere((item) => item.id == 'variant-a')
        .searchableMetadata;
    final second = items.singleWhere((item) => item.id == 'variant-b')
        .searchableMetadata;
    final unrelated = items.singleWhere((item) => item.id == 'variant-c')
        .searchableMetadata;

    for (final metadata in [first, second]) {
      expect(metadata, contains('التيسير في القراءات'));
      expect(metadata, contains('الداني'));
      expect(metadata, contains('باب الإدغام، ص ٤٢'));
    }

    expect(unrelated, isNot(contains('التيسير في القراءات')));
    expect(unrelated, isNot(contains('الداني')));
    expect(unrelated, isNot(contains('باب الإدغام، ص ٤٢')));
  });
}
