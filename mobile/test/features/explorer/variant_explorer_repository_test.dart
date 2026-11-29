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

  test('loads Explorer metadata beyond SQLite bind-variable limits',
      () async {
    const variantCount = 1200;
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

    // Put linked scholarly data on a Variant in the third metadata batch.
    await database.customStatement(
      "INSERT INTO variant_readings "
      "(id, variant_id, reading_text_ar, created_at) "
      "VALUES ('reading-last', 'variant-1199', 'يَخْدَعُونَ', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO qaris (id, name_ar, name_en, canonical_order, created_at) "
      "VALUES ('qari-last', 'نَافِع', 'Nafi', 1, '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO riwayat (id, qari_id, name_ar, name_en, created_at) "
      "VALUES ('riwayah-last', 'qari-last', 'وَرْش', 'Warsh', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO turuq (id, riwayah_id, name_ar, name_en, created_at) "
      "VALUES ('tariq-last', 'riwayah-last', 'طَرِيقُ الْأَزْرَقِ', "
      "'al-Azraq', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO transmission_associations "
      "(id, variant_reading_id, tariq_id, created_at) "
      "VALUES ('association-last', 'reading-last', 'tariq-last', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO rules (id, name_ar, name_en, created_at) "
      "VALUES ('rule-last', 'الإِدْغَامُ', 'Idgham', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO variant_rules (variant_id, rule_id) "
      "VALUES ('variant-1199', 'rule-last')",
    );
    await database.customStatement(
      "INSERT INTO meaning_insights "
      "(id, variant_id, insight_type, interpretation_status, created_at, updated_at) "
      "VALUES ('insight-last', 'variant-1199', 'linguistic_observation', "
      "'unreviewed', '2026-11-15', '2026-11-15')",
    );
    await database.customStatement(
      'INSERT INTO "references" (id, title_ar, author_ar, created_at) '
      "VALUES ('reference-last', 'النَّشْرُ فِي الْقِرَاءَاتِ الْعَشْرِ', "
      "'ابْنُ الْجَزَرِيِّ', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, variant_id, verification_status, created_at) "
      "VALUES ('claim-last', 'tafsir_discussion', 'variant-1199', "
      "'unreviewed', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO claim_references (claim_id, reference_id, citation_detail) "
      "VALUES ('claim-last', 'reference-last', 'المجلد الثاني، ص ٢٠٧')",
    );

    final items = await VariantExplorerRepository(database).loadItems();

    expect(items, hasLength(variantCount));
    expect(items.first.id, 'variant-0');
    expect(items.last.id, 'variant-1199');
    final lastVariant = items.last;
    expect(lastVariant.hasTransmissionInfo, isTrue);
    expect(lastVariant.hasMeaningInsights, isTrue);
    expect(lastVariant.readingForms, ['يَخْدَعُونَ']);
    expect(lastVariant.searchableMetadata, contains('نَافِع'));
    expect(lastVariant.searchableMetadata, contains('وَرْش'));
    expect(lastVariant.searchableMetadata, contains('طَرِيقُ الْأَزْرَقِ'));
    expect(lastVariant.searchableMetadata, contains('rule-last'));
    expect(lastVariant.searchableMetadata, contains('الإِدْغَامُ'));
    expect(
      lastVariant.searchableMetadata,
      contains('النَّشْرُ فِي الْقِرَاءَاتِ الْعَشْرِ'),
    );
    expect(lastVariant.searchableMetadata, contains('ابْنُ الْجَزَرِيِّ'));
    expect(lastVariant.searchableMetadata, contains('المجلد الثاني، ص ٢٠٧'));
  });

  test('keeps searchable scholarly metadata isolated to its related Variant',
      () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-a', 1, 1, 'بِسْمِ اللَّهِ', '2026-11-15'), "
      "('ayah-b', 1, 2, 'الْحَمْدُ لِلَّهِ', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('variant-a', 'ayah-a', 'V-A', '2026-11-15', '2026-11-15'), "
      "('variant-b', 'ayah-b', 'V-B', '2026-11-15', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO rules (id, name_ar, name_en, created_at) "
      "VALUES ('rule-a', 'إِظْهَارٌ', 'Izhar', '2026-11-15'), "
      "('rule-b', 'إِخْفَاءٌ', 'Ikhfa', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO variant_rules (variant_id, rule_id) "
      "VALUES ('variant-a', 'rule-a'), ('variant-b', 'rule-b')",
    );
    await database.customStatement(
      'INSERT INTO "references" (id, title_ar, author_ar, created_at) '
      "VALUES ('reference-a', 'المبسوط', 'ابن مهران', '2026-11-15'), "
      "('reference-b', 'النشر', 'ابن الجزري', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, variant_id, verification_status, created_at) "
      "VALUES ('claim-a', 'transmission_fact', 'variant-a', "
      "'unreviewed', '2026-11-15'), "
      "('claim-b', 'transmission_fact', 'variant-b', "
      "'unreviewed', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO claim_references (claim_id, reference_id, citation_detail) "
      "VALUES ('claim-a', 'reference-a', 'ص ٨٢'), "
      "('claim-b', 'reference-b', 'ج ١، ص ١٠٧')",
    );

    final items = await VariantExplorerRepository(database).loadItems();
    final firstMetadata = items.singleWhere((item) => item.id == 'variant-a')
        .searchableMetadata;
    final secondMetadata = items.singleWhere((item) => item.id == 'variant-b')
        .searchableMetadata;

    expect(firstMetadata, contains('rule-a'));
    expect(firstMetadata, contains('إِظْهَارٌ'));
    expect(firstMetadata, contains('المبسوط'));
    expect(firstMetadata, contains('ابن مهران'));
    expect(firstMetadata, contains('ص ٨٢'));
    expect(firstMetadata, isNot(contains('rule-b')));
    expect(firstMetadata, isNot(contains('إِخْفَاءٌ')));
    expect(firstMetadata, isNot(contains('النشر')));
    expect(firstMetadata, isNot(contains('ابن الجزري')));
    expect(firstMetadata, isNot(contains('ج ١، ص ١٠٧')));

    expect(secondMetadata, contains('rule-b'));
    expect(secondMetadata, contains('إِخْفَاءٌ'));
    expect(secondMetadata, contains('النشر'));
    expect(secondMetadata, contains('ابن الجزري'));
    expect(secondMetadata, contains('ج ١، ص ١٠٧'));
    expect(secondMetadata, isNot(contains('rule-a')));
    expect(secondMetadata, isNot(contains('إِظْهَارٌ')));
    expect(secondMetadata, isNot(contains('المبسوط')));
    expect(secondMetadata, isNot(contains('ابن مهران')));
    expect(secondMetadata, isNot(contains('ص ٨٢')));
  });

  test('includes Ayah- and Qari-subject claim references only in their scope',
      () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-a', 1, 1, 'بِسْمِ اللَّهِ', '2026-11-15'), "
      "('ayah-b', 1, 2, 'الْحَمْدُ لِلَّهِ', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('variant-a', 'ayah-a', 'V-A', '2026-11-15', '2026-11-15'), "
      "('variant-b', 'ayah-b', 'V-B', '2026-11-15', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO variant_readings "
      "(id, variant_id, reading_text_ar, created_at) "
      "VALUES ('reading-a', 'variant-a', 'مَالِكِ', '2026-11-15'), "
      "('reading-b', 'variant-b', 'مَلِكِ', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO qaris (id, name_ar, name_en, canonical_order, created_at) "
      "VALUES ('qari-a', 'نَافِع', 'Nafi', 1, '2026-11-15'), "
      "('qari-b', 'ابْنُ كَثِير', 'Ibn Kathir', 2, '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO riwayat (id, qari_id, name_ar, name_en, created_at) "
      "VALUES ('riwayah-a', 'qari-a', 'وَرْش', 'Warsh', '2026-11-15'), "
      "('riwayah-b', 'qari-b', 'الْبَزِّي', 'Al-Bazzi', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO turuq (id, riwayah_id, name_ar, name_en, created_at) "
      "VALUES ('tariq-a', 'riwayah-a', 'طَرِيقُ الْأَزْرَقِ', "
      "'al-Azraq', '2026-11-15'), "
      "('tariq-b', 'riwayah-b', 'طَرِيقُ أَبِي رَبِيعَةَ', "
      "'Tariq Abi Rabiah', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO transmission_associations "
      "(id, variant_reading_id, tariq_id, created_at) "
      "VALUES ('association-a', 'reading-a', 'tariq-a', '2026-11-15'), "
      "('association-b', 'reading-b', 'tariq-b', '2026-11-15')",
    );
    await database.customStatement(
      'INSERT INTO "references" (id, title_ar, author_ar, created_at) '
      "VALUES ('reference-ayah', 'تفسير الطبري', 'الطبري', '2026-11-15'), "
      "('reference-qari', 'معرفة القراء الكبار', 'الذهبي', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, ayah_id, verification_status, created_at) "
      "VALUES ('claim-ayah', 'revelation_context', 'ayah-a', "
      "'unreviewed', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, qari_id, verification_status, created_at) "
      "VALUES ('claim-qari', 'reciter_history', 'qari-a', "
      "'unreviewed', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO claim_references (claim_id, reference_id, citation_detail) "
      "VALUES ('claim-ayah', 'reference-ayah', 'الفاتحة، الآية ١'), "
      "('claim-qari', 'reference-qari', 'ترجمة نافع')",
    );

    final items = await VariantExplorerRepository(database).loadItems();
    final firstMetadata = items.singleWhere((item) => item.id == 'variant-a')
        .searchableMetadata;
    final secondMetadata = items.singleWhere((item) => item.id == 'variant-b')
        .searchableMetadata;

    expect(firstMetadata, contains('تفسير الطبري'));
    expect(firstMetadata, contains('الطبري'));
    expect(firstMetadata, contains('الفاتحة، الآية ١'));
    expect(firstMetadata, contains('معرفة القراء الكبار'));
    expect(firstMetadata, contains('الذهبي'));
    expect(firstMetadata, contains('ترجمة نافع'));

    expect(secondMetadata, isNot(contains('تفسير الطبري')));
    expect(secondMetadata, isNot(contains('الفاتحة، الآية ١')));
    expect(secondMetadata, isNot(contains('معرفة القراء الكبار')));
    expect(secondMetadata, isNot(contains('ترجمة نافع')));
  });

  test('scopes reading- and transmission-claim references to their Variants',
      () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-reading', 1, 3, 'الرَّحْمَٰنِ', '2026-11-15'), "
      "('ayah-transmission', 1, 4, 'مَالِكِ', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('variant-reading', 'ayah-reading', 'V-R', '2026-11-15', '2026-11-15'), "
      "('variant-transmission', 'ayah-transmission', 'V-T', '2026-11-15', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO variant_readings "
      "(id, variant_id, reading_text_ar, created_at) "
      "VALUES ('reading-r', 'variant-reading', 'الرَّحْمَٰنِ', '2026-11-15'), "
      "('reading-t', 'variant-transmission', 'مَالِكِ', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO qaris (id, name_ar, name_en, canonical_order, created_at) "
      "VALUES ('qari-test', 'نَافِع', 'Nafi', 1, '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO riwayat (id, qari_id, name_ar, name_en, created_at) "
      "VALUES ('riwayah-test', 'qari-test', 'وَرْش', 'Warsh', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO turuq (id, riwayah_id, name_ar, name_en, created_at) "
      "VALUES ('tariq-test', 'riwayah-test', 'طَرِيقُ الْأَزْرَقِ', "
      "'al-Azraq', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO transmission_associations "
      "(id, variant_reading_id, tariq_id, created_at) "
      "VALUES ('association-test', 'reading-t', 'tariq-test', '2026-11-15')",
    );
    await database.customStatement(
      'INSERT INTO "references" (id, title_ar, author_ar, created_at) '
      "VALUES ('reference-reading', 'الحجة في القراءات', 'أبو علي الفارسي', '2026-11-15'), "
      "('reference-transmission', 'النشر', 'ابن الجزري', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, variant_reading_id, verification_status, created_at) "
      "VALUES ('claim-reading', 'phonological_observation', 'reading-r', "
      "'unreviewed', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, transmission_association_id, verification_status, created_at) "
      "VALUES ('claim-transmission', 'transmission_fact', 'association-test', "
      "'unreviewed', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO claim_references (claim_id, reference_id, citation_detail) "
      "VALUES ('claim-reading', 'reference-reading', 'ج ١، ص ١٢٣'), "
      "('claim-transmission', 'reference-transmission', 'ج ١، ص ١٠٧')",
    );

    final items = await VariantExplorerRepository(database).loadItems();
    final readingMetadata = items
        .singleWhere((item) => item.id == 'variant-reading')
        .searchableMetadata;
    final transmissionMetadata = items
        .singleWhere((item) => item.id == 'variant-transmission')
        .searchableMetadata;

    expect(readingMetadata, contains('الحجة في القراءات'));
    expect(readingMetadata, contains('أبو علي الفارسي'));
    expect(readingMetadata, contains('ج ١، ص ١٢٣'));
    expect(readingMetadata, isNot(contains('النشر')));
    expect(readingMetadata, isNot(contains('ج ١، ص ١٠٧')));

    expect(transmissionMetadata, contains('النشر'));
    expect(transmissionMetadata, contains('ابن الجزري'));
    expect(transmissionMetadata, contains('ج ١، ص ١٠٧'));
    expect(transmissionMetadata, isNot(contains('الحجة في القراءات')));
    expect(transmissionMetadata, isNot(contains('ج ١، ص ١٢٣')));
  });

  test('scopes Rule-subject claim references to Variants linked to that Rule',
      () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-rule-a', 2, 1, 'الم', '2026-11-15'), "
      "('ayah-rule-b', 2, 2, 'ذَٰلِكَ الْكِتَابُ', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('variant-rule-a', 'ayah-rule-a', 'V-RA', '2026-11-15', '2026-11-15'), "
      "('variant-rule-b', 'ayah-rule-b', 'V-RB', '2026-11-15', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO rules (id, name_ar, name_en, created_at) "
      "VALUES ('rule-shared-a', 'إِدْغَامٌ', 'Idgham', '2026-11-15'), "
      "('rule-shared-b', 'إِخْفَاءٌ', 'Ikhfa', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO variant_rules (variant_id, rule_id) "
      "VALUES ('variant-rule-a', 'rule-shared-a'), "
      "('variant-rule-b', 'rule-shared-b')",
    );
    await database.customStatement(
      'INSERT INTO "references" (id, title_ar, author_ar, created_at) '
      "VALUES ('reference-rule-a', 'التيسير في القراءات', 'الداني', '2026-11-15'), "
      "('reference-rule-b', 'جامع البيان', 'الطبري', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, rule_id, verification_status, created_at) "
      "VALUES ('claim-rule-a', 'rule_statement', 'rule-shared-a', "
      "'unreviewed', '2026-11-15'), "
      "('claim-rule-b', 'rule_statement', 'rule-shared-b', "
      "'unreviewed', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO claim_references (claim_id, reference_id, citation_detail) "
      "VALUES ('claim-rule-a', 'reference-rule-a', 'باب الإدغام'), "
      "('claim-rule-b', 'reference-rule-b', 'موضع الإخفاء')",
    );

    final items = await VariantExplorerRepository(database).loadItems();
    final firstMetadata = items
        .singleWhere((item) => item.id == 'variant-rule-a')
        .searchableMetadata;
    final secondMetadata = items
        .singleWhere((item) => item.id == 'variant-rule-b')
        .searchableMetadata;

    expect(firstMetadata, contains('التيسير في القراءات'));
    expect(firstMetadata, contains('الداني'));
    expect(firstMetadata, contains('باب الإدغام'));
    expect(firstMetadata, isNot(contains('جامع البيان')));
    expect(firstMetadata, isNot(contains('موضع الإخفاء')));

    expect(secondMetadata, contains('جامع البيان'));
    expect(secondMetadata, contains('الطبري'));
    expect(secondMetadata, contains('موضع الإخفاء'));
    expect(secondMetadata, isNot(contains('التيسير في القراءات')));
    expect(secondMetadata, isNot(contains('باب الإدغام')));
  });


  test('scopes Meaning Insight-subject claim references to their Variant',
      () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-insight-a', 3, 1, 'الم', '2026-11-15'), "
      "('ayah-insight-b', 3, 2, 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('variant-insight-a', 'ayah-insight-a', 'V-MA', '2026-11-15', '2026-11-15'), "
      "('variant-insight-b', 'ayah-insight-b', 'V-MB', '2026-11-15', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO meaning_insights "
      "(id, variant_id, insight_type, interpretation_status, created_at, updated_at) "
      "VALUES ('insight-a', 'variant-insight-a', 'linguistic_observation', "
      "'unreviewed', '2026-11-15', '2026-11-15'), "
      "('insight-b', 'variant-insight-b', 'tafsir_implication', "
      "'unreviewed', '2026-11-15', '2026-11-15')",
    );
    await database.customStatement(
      'INSERT INTO "references" (id, title_ar, author_ar, created_at) '
      "VALUES ('reference-insight-a', 'معاني القرآن', 'الفراء', '2026-11-15'), "
      "('reference-insight-b', 'تأويل مشكل القرآن', 'ابن قتيبة', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, meaning_insight_id, verification_status, created_at) "
      "VALUES ('claim-insight-a', 'linguistic_observation', 'insight-a', "
      "'unreviewed', '2026-11-15'), "
      "('claim-insight-b', 'tafsir_discussion', 'insight-b', "
      "'unreviewed', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO claim_references (claim_id, reference_id, citation_detail) "
      "VALUES ('claim-insight-a', 'reference-insight-a', 'ج ١، ص ٤٥'), "
      "('claim-insight-b', 'reference-insight-b', 'ص ١٢')",
    );

    final items = await VariantExplorerRepository(database).loadItems();
    final firstMetadata = items
        .singleWhere((item) => item.id == 'variant-insight-a')
        .searchableMetadata;
    final secondMetadata = items
        .singleWhere((item) => item.id == 'variant-insight-b')
        .searchableMetadata;

    expect(firstMetadata, contains('معاني القرآن'));
    expect(firstMetadata, contains('الفراء'));
    expect(firstMetadata, contains('ج ١، ص ٤٥'));
    expect(firstMetadata, isNot(contains('تأويل مشكل القرآن')));
    expect(firstMetadata, isNot(contains('ص ١٢')));

    expect(secondMetadata, contains('تأويل مشكل القرآن'));
    expect(secondMetadata, contains('ابن قتيبة'));
    expect(secondMetadata, contains('ص ١٢'));
    expect(secondMetadata, isNot(contains('معاني القرآن')));
    expect(secondMetadata, isNot(contains('ج ١، ص ٤٥')));
  });


  test('shares Qari-claim reference metadata only with Variants linked to that Qari',
      () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-nafi-a', 1, 1, 'بِسْمِ اللَّهِ', '2026-11-15'), "
      "('ayah-nafi-b', 1, 2, 'الْحَمْدُ لِلَّهِ', '2026-11-15'), "
      "('ayah-other-qari', 2, 1, 'الم', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('variant-nafi-a', 'ayah-nafi-a', 'V-NA', '2026-11-15', '2026-11-15'), "
      "('variant-nafi-b', 'ayah-nafi-b', 'V-NB', '2026-11-15', '2026-11-15'), "
      "('variant-other-qari', 'ayah-other-qari', 'V-OTHER', '2026-11-15', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO variant_readings "
      "(id, variant_id, reading_text_ar, created_at) "
      "VALUES ('reading-nafi-a', 'variant-nafi-a', 'مَالِكِ', '2026-11-15'), "
      "('reading-nafi-b', 'variant-nafi-b', 'مَلِكِ', '2026-11-15'), "
      "('reading-other-qari', 'variant-other-qari', 'يَعْلَمُونَ', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO qaris (id, name_ar, name_en, canonical_order, created_at) "
      "VALUES ('qari-nafi-shared', 'نَافِع', 'Nafi', 1, '2026-11-15'), "
      "('qari-ibn-kathir', 'ابْنُ كَثِير', 'Ibn Kathir', 2, '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO riwayat (id, qari_id, name_ar, name_en, created_at) "
      "VALUES ('riwayah-warsh-shared', 'qari-nafi-shared', 'وَرْش', 'Warsh', '2026-11-15'), "
      "('riwayah-qalun-shared', 'qari-nafi-shared', 'قَالُون', 'Qalun', '2026-11-15'), "
      "('riwayah-bazzi-other', 'qari-ibn-kathir', 'الْبَزِّي', 'Al-Bazzi', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO turuq (id, riwayah_id, name_ar, name_en, created_at) "
      "VALUES ('tariq-warsh-shared', 'riwayah-warsh-shared', 'طَرِيقُ الْأَزْرَقِ', "
      "'al-Azraq', '2026-11-15'), "
      "('tariq-qalun-shared', 'riwayah-qalun-shared', 'طَرِيقُ أَبِي نَشِيطٍ', "
      "'Abi Nashit', '2026-11-15'), "
      "('tariq-bazzi-other', 'riwayah-bazzi-other', 'طَرِيقُ أَبِي رَبِيعَةَ', "
      "'Abi Rabiah', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO transmission_associations "
      "(id, variant_reading_id, tariq_id, created_at) "
      "VALUES ('association-nafi-a', 'reading-nafi-a', 'tariq-warsh-shared', '2026-11-15'), "
      "('association-nafi-b', 'reading-nafi-b', 'tariq-qalun-shared', '2026-11-15'), "
      "('association-other-qari', 'reading-other-qari', 'tariq-bazzi-other', '2026-11-15')",
    );
    await database.customStatement(
      'INSERT INTO "references" (id, title_ar, author_ar, created_at) '
      "VALUES ('reference-nafi-history', 'معرفة القراء الكبار', 'الذهبي', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, qari_id, verification_status, created_at) "
      "VALUES ('claim-nafi-history', 'reciter_history', 'qari-nafi-shared', "
      "'unreviewed', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO claim_references (claim_id, reference_id, citation_detail) "
      "VALUES ('claim-nafi-history', 'reference-nafi-history', 'ترجمة الإمام نافع')",
    );

    final items = await VariantExplorerRepository(database).loadItems();
    final nafiA = items
        .singleWhere((item) => item.id == 'variant-nafi-a')
        .searchableMetadata;
    final nafiB = items
        .singleWhere((item) => item.id == 'variant-nafi-b')
        .searchableMetadata;
    final otherQari = items
        .singleWhere((item) => item.id == 'variant-other-qari')
        .searchableMetadata;

    for (final metadata in [nafiA, nafiB]) {
      expect(metadata, contains('معرفة القراء الكبار'));
      expect(metadata, contains('الذهبي'));
      expect(metadata, contains('ترجمة الإمام نافع'));
    }
    expect(otherQari, isNot(contains('معرفة القراء الكبار')));
    expect(otherQari, isNot(contains('ترجمة الإمام نافع')));
  });

}
