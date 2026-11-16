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

  test('loads related transmission, Rule, and claim-linked reference metadata',
      () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-1', 1, 4, 'مَالِكِ يَوْمِ الدِّينِ', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('variant-1', 'ayah-1', 'V-001', '2026-11-15', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO variant_readings "
      "(id, variant_id, reading_text_ar, created_at) "
      "VALUES ('reading-1', 'variant-1', 'مَالِكِ', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO qaris (id, name_ar, name_en, canonical_order, created_at) "
      "VALUES ('qari-nafi', 'نَافِع', 'Nafi', 1, '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO riwayat (id, qari_id, name_ar, name_en, created_at) "
      "VALUES ('riwayah-warsh', 'qari-nafi', 'وَرْش', 'Warsh', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO turuq (id, riwayah_id, name_ar, name_en, created_at) "
      "VALUES ('tariq-azraq', 'riwayah-warsh', 'طَرِيقُ الْأَزْرَقِ', "
      "'al-Azraq', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO transmission_associations "
      "(id, variant_reading_id, tariq_id, created_at) "
      "VALUES ('association-1', 'reading-1', 'tariq-azraq', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO rules (id, name_ar, name_en, created_at) "
      "VALUES ('rule-idgham', 'الإِدْغَامُ الْكَبِيرُ', "
      "'Idgham Kabir', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO variant_rules (variant_id, rule_id) "
      "VALUES ('variant-1', 'rule-idgham')",
    );
    await database.customStatement(
      'INSERT INTO "references" '
      "(id, title_ar, author_ar, publisher, created_at) "
      "VALUES ('reference-nashr', 'النَّشْرُ فِي الْقِرَاءَاتِ الْعَشْرِ', "
      "'ابْنُ الْجَزَرِيِّ', 'دار الكتب العلمية', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, transmission_association_id, "
      "verification_status, created_at) "
      "VALUES ('claim-transmission', 'transmission_fact', 'association-1', "
      "'unreviewed', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, rule_id, verification_status, created_at) "
      "VALUES ('claim-rule', 'rule_statement', 'rule-idgham', "
      "'unreviewed', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO claim_references (claim_id, reference_id, citation_detail) "
      "VALUES ('claim-rule', 'reference-nashr', 'vol. 1, p. 100')",
    );
    await database.customStatement(
      'INSERT INTO "references" '
      "(id, title_ar, author_ar, created_at) "
      "VALUES ('reference-tabari', 'جامع البيان', "
      "'محمد بن جرير الطبري', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, variant_id, verification_status, created_at) "
      "VALUES ('claim-tabari', 'tafsir_discussion', 'variant-1', "
      "'unreviewed', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO claim_references (claim_id, reference_id, citation_detail) "
      "VALUES ('claim-tabari', 'reference-tabari', 'تفسير الفاتحة، الآية ٤')",
    );

    final items = await VariantExplorerRepository(database).loadItems();

    expect(items, hasLength(1));
    expect(items.single.hasTransmissionInfo, isTrue);
    final metadata = items.single.searchableMetadata;
    expect(metadata, contains('نَافِع'));
    expect(metadata, contains('Nafi'));
    expect(metadata, contains('وَرْش'));
    expect(metadata, contains('طَرِيقُ الْأَزْرَقِ'));
    expect(metadata, contains('rule-idgham'));
    expect(metadata, contains('الإِدْغَامُ الْكَبِيرُ'));
    expect(metadata, contains('Idgham Kabir'));
    expect(metadata, contains('النَّشْرُ فِي الْقِرَاءَاتِ الْعَشْرِ'));
    expect(metadata, contains('ابْنُ الْجَزَرِيِّ'));
    expect(metadata, contains('دار الكتب العلمية'));
    expect(metadata, contains('vol. 1, p. 100'));
    expect(metadata, contains('محمد بن جرير الطبري'));
    expect(metadata, contains('جامع البيان'));

    // Search metadata is derived; original scholarly reading text is untouched.
    expect(items.single.readingForms, contains('مَالِكِ'));
  });

  test("orders Variants deterministically by Qur'anic location", () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-later', 2, 3, '...', '2026-11-15'), "
      "('ayah-earlier', 1, 4, '...', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('variant-later', 'ayah-later', 'V-003', '2026-11-15', '2026-11-15'), "
      "('variant-z', 'ayah-earlier', 'V-002', '2026-11-15', '2026-11-15'), "
      "('variant-a', 'ayah-earlier', 'V-001', '2026-11-15', '2026-11-15')",
    );

    final items = await VariantExplorerRepository(database).loadItems();

    expect(
      items.map((item) => item.id).toList(),
      ['variant-a', 'variant-z', 'variant-later'],
    );
  });

  test('loads Explorer metadata for datasets larger than SQLite bind limits',
      () async {
    const variantCount = 150;
    final ayahValues = List.generate(
      variantCount,
      (index) =>
          "('ayah-$index', 1, ${index + 1}, 'نَصٌّ', '2026-11-15')",
    ).join(', ');
    final variantValues = List.generate(
      variantCount,
      (index) =>
          "('variant-$index', 'ayah-$index', 'V-${index.toString().padLeft(3, '0')}', "
          "'2026-11-15', '2026-11-15')",
    ).join(', ');

    await database.customStatement(
      'INSERT INTO ayahs '
      '(id, surah_number, ayah_number, arabic_text, created_at) '
      'VALUES $ayahValues',
    );
    await database.customStatement(
      'INSERT INTO variants '
      '(id, ayah_id, variant_code, created_at, updated_at) '
      'VALUES $variantValues',
    );

    final items = await VariantExplorerRepository(database).loadItems();

    expect(items, hasLength(variantCount));
    expect(items.first.id, 'variant-0');
    expect(items.last.id, 'variant-149');
  });

}
