import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:atyafalqiraat/data/database/app_database.dart';
import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';

void main() {
  late AppDatabase database;
  late VariantDetailRepository repository;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    repository = VariantDetailRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('loads Variant context, readings, transmission, insights, rules and claim references',
      () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-1', 1, 4, 'مَالِكِ يَوْمِ الدِّينِ', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, description_en, created_at, updated_at) "
      "VALUES ('variant-1', 'ayah-1', 'V-001', 'A recorded reading difference.', '2026-11-14', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO variant_readings (id, variant_id, reading_text_ar, created_at) "
      "VALUES ('reading-1', 'variant-1', 'مَالِكِ', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO qaris (id, name_ar, name_en, canonical_order, created_at) "
      "VALUES ('qari-1', 'نَافِع', 'Nafiʿ', 1, '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO riwayat (id, qari_id, name_ar, name_en, created_at) "
      "VALUES ('riwayah-1', 'qari-1', 'وَرْش', 'Warsh', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO turuq (id, riwayah_id, name_ar, name_en, created_at) "
      "VALUES ('tariq-1', 'riwayah-1', 'طَرِيقُ الْأَزْرَقِ', 'Tariq al-Azraq', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO transmission_associations (id, variant_reading_id, tariq_id, created_at) "
      "VALUES ('association-1', 'reading-1', 'tariq-1', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO meaning_insights (id, variant_id, insight_type, explanation_en, interpretation_status, created_at, updated_at) "
      "VALUES ('insight-1', 'variant-1', 'linguistic_observation', 'A recorded linguistic observation.', 'unreviewed', '2026-11-14', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO rules (id, name_ar, name_en, created_at) "
      "VALUES ('rule-1', 'إِمَالَة', 'Imālah', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO variant_rules (variant_id, rule_id) VALUES ('variant-1', 'rule-1')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims (id, claim_type, variant_reading_id, claim_text_en, verification_status, created_at) "
      "VALUES ('claim-reading', 'reading_attribution', 'reading-1', 'Reading-form claim.', 'unreviewed', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims (id, claim_type, meaning_insight_id, claim_text_en, verification_status, created_at) "
      "VALUES ('claim-insight', 'linguistic_analysis', 'insight-1', 'Insight claim.', 'unreviewed', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO \"references\" "
      "(id, title_ar, title_en, author_ar, author_en, edition, publisher, "
      "publication_year, volume, page, source_locator, created_at) "
      "VALUES ('ref-1', 'الْمَبْسُوط', 'Al-Mabsut', 'ابْنُ مِهْرَان', "
      "'Ibn Mihran', 'First edition', 'Dar al-Kutub', '1989', '1', '٨٢', "
      "'Printed edition, vol. 1', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO claim_references "
      "(claim_id, reference_id, citation_detail, quotation_ar, quotation_en) "
      "VALUES ('claim-reading', 'ref-1', 'Chapter on Fatiha readings', "
      "'قرأ ...', 'The original reading quotation.')",
    );
    await database.customStatement(
      "INSERT INTO \"references\" (id, title_ar, author_ar, page, created_at) "
      "VALUES ('ref-2', 'جَامِعُ الْبَيَان', 'الطَّبَرِيّ', '١٠٧', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO claim_references (claim_id, reference_id, quotation_ar) "
      "VALUES ('claim-insight', 'ref-2', 'قول المفسر ...')",
    );

    final detail = await repository.load('variant-1');

    expect(detail, isNotNull);
    expect(detail!.variantCode, 'V-001');
    expect(detail.surahNumber, 1);
    expect(detail.ayahNumber, 4);
    expect(detail.ayahTextAr, 'مَالِكِ يَوْمِ الدِّينِ');
    expect(detail.readings.single.textAr, 'مَالِكِ');
    expect(detail.readings.single.transmissions.single.qariNameAr, 'نَافِع');
    expect(detail.readings.single.transmissions.single.riwayahNameAr, 'وَرْش');
    expect(detail.readings.single.transmissions.single.tariqNameAr, 'طَرِيقُ الْأَزْرَقِ');
    expect(detail.insights.single.type, 'linguistic_observation');
    expect(detail.insights.single.interpretationStatus, 'unreviewed');
    expect(detail.insights.single.claims.single.id, 'claim-insight');
    expect(detail.insights.single.claims.single.references, hasLength(1));
    expect(detail.insights.single.claims.single.references.single.id, 'ref-2');
    expect(detail.insights.single.claims.single.references.single.quotationAr, 'قول المفسر ...');
    expect(detail.rules.single.nameAr, 'إِمَالَة');
    expect(detail.claims, hasLength(2));

    final readingClaim = detail.claims.singleWhere((claim) => claim.id == 'claim-reading');
    expect(readingClaim.references.single.titleAr, 'الْمَبْسُوط');
    expect(readingClaim.references.single.authorAr, 'ابْنُ مِهْرَان');
    expect(readingClaim.references.single.titleEn, 'Al-Mabsut');
    expect(readingClaim.references.single.authorEn, 'Ibn Mihran');
    expect(readingClaim.references.single.edition, 'First edition');
    expect(readingClaim.references.single.publisher, 'Dar al-Kutub');
    expect(readingClaim.references.single.publicationYear, '1989');
    expect(readingClaim.references.single.volume, '1');
    expect(readingClaim.references.single.page, '٨٢');
    expect(readingClaim.references.single.sourceLocator, 'Printed edition, vol. 1');
    expect(readingClaim.references.single.citationDetail, 'Chapter on Fatiha readings');
    expect(readingClaim.references.single.quotationAr, 'قرأ ...');
    expect(readingClaim.references.single.quotationEn, 'The original reading quotation.');

    final insightClaim = detail.claims.singleWhere((claim) => claim.id == 'claim-insight');
    expect(insightClaim.references, hasLength(1));
    expect(insightClaim.references.single.id, 'ref-2');
    expect(insightClaim.references.single.titleAr, 'جَامِعُ الْبَيَان');
    expect(insightClaim.references.single.quotationAr, 'قول المفسر ...');
    expect(readingClaim.references.map((reference) => reference.id), ['ref-1']);
  });


  test('associates Meaning Insight claims through a single indexed pass',
      () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-insights', 1, 1, 'بِسْمِ اللَّهِ', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('variant-insights', 'ayah-insights', 'V-INSIGHTS', '2026-11-14', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO meaning_insights "
      "(id, variant_id, insight_type, explanation_en, interpretation_status, created_at, updated_at) "
      "VALUES ('insight-first', 'variant-insights', 'linguistic_observation', "
      "'First insight.', 'unreviewed', '2026-11-14', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO meaning_insights "
      "(id, variant_id, insight_type, explanation_en, interpretation_status, created_at, updated_at) "
      "VALUES ('insight-second', 'variant-insights', 'tafsir_implication', "
      "'Second insight.', 'unreviewed', '2026-11-14', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, meaning_insight_id, claim_text_en, verification_status, created_at) "
      "VALUES ('claim-first', 'linguistic_analysis', 'insight-first', "
      "'First claim.', 'unreviewed', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, meaning_insight_id, claim_text_en, verification_status, created_at) "
      "VALUES ('claim-second', 'tafsir_discussion', 'insight-second', "
      "'Second claim.', 'unreviewed', '2026-11-14')",
    );

    final detail = await repository.load('variant-insights');

    expect(detail, isNotNull);
    expect(detail!.insights, hasLength(2));
    final claimsByInsight = {
      for (final insight in detail.insights)
        insight.id: insight.claims.map((claim) => claim.id).toList(),
    };
    expect(claimsByInsight['insight-first'], ['claim-first']);
    expect(claimsByInsight['insight-second'], ['claim-second']);
  });

  test('loads large reading collections without SQLite bind-variable overflow',
      () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-large', 1, 1, 'بِسْمِ اللَّهِ', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('variant-large', 'ayah-large', 'V-LARGE', '2026-11-14', '2026-11-14')",
    );

    for (var index = 0; index < 1100; index++) {
      await database.customStatement(
        'INSERT INTO variant_readings '
        '(id, variant_id, reading_text_ar, created_at) VALUES (?, ?, ?, ?)',
        [
          'reading-large-$index',
          'variant-large',
          'نَصٌّ $index',
          '2026-11-14',
        ],
      );
    }
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, variant_reading_id, claim_text_en, verification_status, created_at) "
      "VALUES ('claim-large-reading', 'reading_attribution', "
      "'reading-large-1099', 'Large collection claim.', 'unreviewed', '2026-11-14')",
    );

    final detail = await repository.load('variant-large');

    expect(detail, isNotNull);
    expect(detail!.readings, hasLength(1100));
    expect(
      detail.claims.single.id,
      'claim-large-reading',
    );
  });

  test('loads Ayah-level and Qari-level claims with their own provenance',
      () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-subjects', 1, 4, 'مَالِكِ يَوْمِ الدِّينِ', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('variant-subjects', 'ayah-subjects', 'V-SUBJECTS', '2026-11-14', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO variant_readings (id, variant_id, reading_text_ar, created_at) "
      "VALUES ('reading-subjects', 'variant-subjects', 'مَالِكِ', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO qaris (id, name_ar, name_en, canonical_order, created_at) "
      "VALUES ('qari-subjects', 'نَافِع', 'Nafiʿ', 1, '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO riwayat (id, qari_id, name_ar, name_en, created_at) "
      "VALUES ('riwayah-subjects', 'qari-subjects', 'وَرْش', 'Warsh', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO turuq (id, riwayah_id, name_ar, name_en, created_at) "
      "VALUES ('tariq-subjects', 'riwayah-subjects', 'طَرِيقُ الْأَزْرَقِ', "
      "'Tariq al-Azraq', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO transmission_associations "
      "(id, variant_reading_id, tariq_id, created_at) "
      "VALUES ('association-subjects', 'reading-subjects', 'tariq-subjects', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, ayah_id, claim_text_ar, verification_status, created_at) "
      "VALUES ('claim-ayah-subject', 'revelation_context', 'ayah-subjects', "
      "'سياق الآية', 'unreviewed', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, qari_id, claim_text_en, verification_status, created_at) "
      "VALUES ('claim-qari-subject', 'reciter_history', 'qari-subjects', "
      "'A historical claim about the Qari.', 'unreviewed', '2026-11-14')",
    );
    await database.customStatement(
      'INSERT INTO "references" (id, title_ar, created_at) '
      "VALUES ('ref-ayah-subject', 'تفسير الآية', '2026-11-14'), "
      "('ref-qari-subject', 'ترجمة القارئ', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO claim_references (claim_id, reference_id, citation_detail) "
      "VALUES ('claim-ayah-subject', 'ref-ayah-subject', 'موضع الآية'), "
      "('claim-qari-subject', 'ref-qari-subject', 'ترجمة نافع')",
    );

    final detail = await repository.load('variant-subjects');

    expect(detail, isNotNull);
    final ayahClaim =
        detail!.claims.singleWhere((claim) => claim.id == 'claim-ayah-subject');
    expect(ayahClaim.subjectId, 'ayah-subjects');
    expect(ayahClaim.subjectLabel, 'Ayah');
    expect(ayahClaim.textAr, 'سياق الآية');
    expect(ayahClaim.references.single.id, 'ref-ayah-subject');
    expect(ayahClaim.references.single.citationDetail, 'موضع الآية');

    final qariClaim =
        detail.claims.singleWhere((claim) => claim.id == 'claim-qari-subject');
    expect(qariClaim.subjectId, 'qari-subjects');
    expect(qariClaim.subjectLabel, 'Qāriʾ');
    expect(qariClaim.textEn, 'A historical claim about the Qari.');
    expect(qariClaim.references.single.id, 'ref-qari-subject');
    expect(qariClaim.references.single.citationDetail, 'ترجمة نافع');
    expect(detail.claims, hasLength(2));
  });

  test('loads Transmission-association claims with their own provenance',
      () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-transmission-claim', 1, 4, 'مَالِكِ يَوْمِ الدِّينِ', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('variant-transmission-claim', 'ayah-transmission-claim', "
      "'V-TRANSMISSION-CLAIM', '2026-11-14', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO variant_readings (id, variant_id, reading_text_ar, created_at) "
      "VALUES ('reading-transmission-claim', 'variant-transmission-claim', "
      "'مَالِكِ', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO qaris (id, name_ar, name_en, canonical_order, created_at) "
      "VALUES ('qari-transmission-claim', 'نَافِع', 'Nafiʿ', 1, '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO riwayat (id, qari_id, name_ar, name_en, created_at) "
      "VALUES ('riwayah-transmission-claim', 'qari-transmission-claim', "
      "'وَرْش', 'Warsh', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO turuq (id, riwayah_id, name_ar, name_en, created_at) "
      "VALUES ('tariq-transmission-claim', 'riwayah-transmission-claim', "
      "'طَرِيقُ الْأَزْرَقِ', 'Tariq al-Azraq', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO transmission_associations "
      "(id, variant_reading_id, tariq_id, created_at) "
      "VALUES ('association-transmission-claim', 'reading-transmission-claim', "
      "'tariq-transmission-claim', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, transmission_association_id, claim_text_ar, "
      "verification_status, created_at) "
      "VALUES ('claim-transmission-subject', 'transmission_fact', "
      "'association-transmission-claim', 'طريق الأزرق عن ورش', "
      "'unreviewed', '2026-11-14')",
    );
    await database.customStatement(
      'INSERT INTO "references" (id, title_ar, created_at) '
      "VALUES ('ref-transmission-subject', 'النشر في القراءات العشر', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO claim_references (claim_id, reference_id, citation_detail) "
      "VALUES ('claim-transmission-subject', 'ref-transmission-subject', 'ج ١، ص ١٠٧')",
    );

    final detail = await repository.load('variant-transmission-claim');

    expect(detail, isNotNull);
    final claim = detail!.claims.single;
    expect(claim.id, 'claim-transmission-subject');
    expect(claim.subjectId, 'association-transmission-claim');
    expect(claim.subjectLabel, 'Transmission');
    expect(claim.textAr, 'طريق الأزرق عن ورش');
    expect(claim.references, hasLength(1));
    expect(claim.references.single.id, 'ref-transmission-subject');
    expect(claim.references.single.titleAr, 'النشر في القراءات العشر');
    expect(claim.references.single.citationDetail, 'ج ١، ص ١٠٧');

    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('variant-unrelated-transmission', 'ayah-transmission-claim', "
      "'V-UNRELATED-TRANSMISSION', '2026-11-14', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO variant_readings (id, variant_id, reading_text_ar, created_at) "
      "VALUES ('reading-unrelated-transmission', 'variant-unrelated-transmission', "
      "'مَلِكِ', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO transmission_associations "
      "(id, variant_reading_id, tariq_id, created_at) "
      "VALUES ('association-unrelated-transmission', "
      "'reading-unrelated-transmission', 'tariq-transmission-claim', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, transmission_association_id, claim_text_ar, "
      "verification_status, created_at) "
      "VALUES ('claim-unrelated-transmission', 'transmission_fact', "
      "'association-unrelated-transmission', 'نسبة طريق آخر', "
      "'unreviewed', '2026-11-14')",
    );
    await database.customStatement(
      'INSERT INTO "references" (id, title_ar, created_at) '
      "VALUES ('ref-unrelated-transmission', 'مرجع الطريق الآخر', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO claim_references (claim_id, reference_id) "
      "VALUES ('claim-unrelated-transmission', 'ref-unrelated-transmission')",
    );

    final unrelatedDetail =
        await repository.load('variant-unrelated-transmission');
    expect(unrelatedDetail, isNotNull);
    expect(unrelatedDetail!.claims, hasLength(1));
    expect(unrelatedDetail.claims.single.id, 'claim-unrelated-transmission');
    expect(
      unrelatedDetail.claims.single.references.single.id,
      'ref-unrelated-transmission',
    );
    expect(
      unrelatedDetail.claims.any((item) => item.id == 'claim-transmission-subject'),
      isFalse,
    );
  });

  test('keeps Variant claims local while shared Rule claims follow each linked Variant', () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-shared-rule', 1, 4, 'مَالِكِ يَوْمِ الدِّينِ', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('variant-claim-owner', 'ayah-shared-rule', 'V-OWNER', '2026-11-14', '2026-11-14'), "
      "('variant-claim-peer', 'ayah-shared-rule', 'V-PEER', '2026-11-14', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO rules (id, name_ar, name_en, created_at) "
      "VALUES ('rule-shared-claim', 'إِمَالَة', 'Imālah', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO variant_rules (variant_id, rule_id) "
      "VALUES ('variant-claim-owner', 'rule-shared-claim'), "
      "('variant-claim-peer', 'rule-shared-claim')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, variant_id, claim_text_en, verification_status, created_at) "
      "VALUES ('claim-variant-specific', 'linguistic_analysis', 'variant-claim-owner', "
      "'A claim about this Variant only.', 'unreviewed', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, rule_id, claim_text_ar, verification_status, created_at) "
      "VALUES ('claim-shared-rule', 'rule_application', 'rule-shared-claim', "
      "'بيان متعلق بالإمالة', 'unreviewed', '2026-11-14')",
    );
    await database.customStatement(
      'INSERT INTO "references" (id, title_ar, created_at) '
      "VALUES ('ref-variant-specific', 'مرجع الاختلاف', '2026-11-14'), "
      "('ref-shared-rule', 'مرجع الإمالة', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO claim_references (claim_id, reference_id, citation_detail) "
      "VALUES ('claim-variant-specific', 'ref-variant-specific', 'ص ١٢'), "
      "('claim-shared-rule', 'ref-shared-rule', 'باب الإمالة')",
    );

    final owner = await repository.load('variant-claim-owner');
    final peer = await repository.load('variant-claim-peer');

    expect(owner, isNotNull);
    expect(peer, isNotNull);
    expect(
      owner!.claims.map((claim) => claim.id).toSet(),
      {'claim-variant-specific', 'claim-shared-rule'},
    );
    expect(
      peer!.claims.map((claim) => claim.id).toSet(),
      {'claim-shared-rule'},
    );
    final variantClaim =
        owner.claims.singleWhere((claim) => claim.id == 'claim-variant-specific');
    expect(variantClaim.subjectId, 'variant-claim-owner');
    expect(variantClaim.subjectLabel, 'Variant');
    expect(variantClaim.references.single.id, 'ref-variant-specific');
    final sharedRuleClaim =
        peer.claims.singleWhere((claim) => claim.id == 'claim-shared-rule');
    expect(sharedRuleClaim.subjectId, 'rule-shared-claim');
    expect(sharedRuleClaim.subjectLabel, 'Rule');
    expect(sharedRuleClaim.textAr, 'بيان متعلق بالإمالة');
    expect(sharedRuleClaim.references.single.id, 'ref-shared-rule');
    expect(
      peer.claims.any((claim) => claim.references.any(
            (reference) => reference.id == 'ref-variant-specific',
          )),
      isFalse,
    );
  });

  test('shares Ayah and Qari claims only with Variants linked to those subjects', () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-shared-subjects', 1, 4, 'مَالِكِ يَوْمِ الدِّينِ', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('variant-subject-a', 'ayah-shared-subjects', 'V-SUBJECT-A', '2026-11-14', '2026-11-14'), "
      "('variant-subject-b', 'ayah-shared-subjects', 'V-SUBJECT-B', '2026-11-14', '2026-11-14'), "
      "('variant-subject-unrelated', 'ayah-shared-subjects', 'V-SUBJECT-X', '2026-11-14', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO variant_readings (id, variant_id, reading_text_ar, created_at) "
      "VALUES ('reading-subject-a', 'variant-subject-a', 'مَالِكِ', '2026-11-14'), "
      "('reading-subject-b', 'variant-subject-b', 'مَلِكِ', '2026-11-14'), "
      "('reading-subject-x', 'variant-subject-unrelated', 'مَلِكِ', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO qaris (id, name_ar, name_en, canonical_order, created_at) "
      "VALUES ('qari-shared-subject', 'نَافِع', 'Nafiʿ', 1, '2026-11-14'), "
      "('qari-unrelated-subject', 'عَاصِم', 'Asim', 7, '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO riwayat (id, qari_id, name_ar, name_en, created_at) "
      "VALUES ('riwayah-shared-subject', 'qari-shared-subject', 'وَرْش', 'Warsh', '2026-11-14'), "
      "('riwayah-unrelated-subject', 'qari-unrelated-subject', 'حَفْص', 'Hafs', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO turuq (id, riwayah_id, name_ar, name_en, created_at) "
      "VALUES ('tariq-shared-subject', 'riwayah-shared-subject', 'طَرِيقُ الْأَزْرَقِ', "
      "'Tariq al-Azraq', '2026-11-14'), "
      "('tariq-unrelated-subject', 'riwayah-unrelated-subject', 'طَرِيقُ عُبَيْدِ بْنِ الصَّبَّاحِ', "
      "'Tariq Ubayd ibn al-Sabbah', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO transmission_associations (id, variant_reading_id, tariq_id, created_at) "
      "VALUES ('association-subject-a', 'reading-subject-a', 'tariq-shared-subject', '2026-11-14'), "
      "('association-subject-b', 'reading-subject-b', 'tariq-shared-subject', '2026-11-14'), "
      "('association-subject-x', 'reading-subject-x', 'tariq-unrelated-subject', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, ayah_id, claim_text_ar, verification_status, created_at) "
      "VALUES ('claim-shared-ayah', 'revelation_context', 'ayah-shared-subjects', "
      "'سياق مشترك للآية', 'unreviewed', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, qari_id, claim_text_en, verification_status, created_at) "
      "VALUES ('claim-shared-qari', 'reciter_history', 'qari-shared-subject', "
      "'A documented biographical claim about Nafiʿ.', 'unreviewed', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, qari_id, claim_text_en, verification_status, created_at) "
      "VALUES ('claim-unrelated-qari', 'reciter_history', 'qari-unrelated-subject', "
      "'A claim about a Qari not linked to this Variant.', 'unreviewed', '2026-11-14')",
    );
    await database.customStatement(
      'INSERT INTO "references" (id, title_ar, created_at) '
      "VALUES ('ref-shared-ayah', 'مرجع سياق الآية', '2026-11-14'), "
      "('ref-shared-qari', 'ترجمة نافع', '2026-11-14'), "
      "('ref-unrelated-qari', 'ترجمة عاصم', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO claim_references (claim_id, reference_id) "
      "VALUES ('claim-shared-ayah', 'ref-shared-ayah'), "
      "('claim-shared-qari', 'ref-shared-qari'), "
      "('claim-unrelated-qari', 'ref-unrelated-qari')",
    );

    final first = await repository.load('variant-subject-a');
    final second = await repository.load('variant-subject-b');
    final unrelated = await repository.load('variant-subject-unrelated');

    expect(first, isNotNull);
    expect(second, isNotNull);
    expect(unrelated, isNotNull);
    for (final detail in [first!, second!]) {
      expect(
        detail.claims.map((claim) => claim.id).toSet(),
        {'claim-shared-ayah', 'claim-shared-qari'},
      );
      expect(
        detail.claims.singleWhere((claim) => claim.id == 'claim-shared-ayah')
            .references.single.id,
        'ref-shared-ayah',
      );
      final qariClaim =
          detail.claims.singleWhere((claim) => claim.id == 'claim-shared-qari');
      expect(qariClaim.subjectId, 'qari-shared-subject');
      expect(qariClaim.subjectLabel, 'Qāriʾ');
      expect(qariClaim.references.single.id, 'ref-shared-qari');
    }
    expect(
      unrelated!.claims.map((claim) => claim.id).toSet(),
      {'claim-shared-ayah', 'claim-unrelated-qari'},
    );
    expect(
      unrelated.claims.any((claim) => claim.references.any(
            (reference) => reference.id == 'ref-shared-qari',
          )),
      isFalse,
    );
  });

  test('keeps reading-form claims and their references within the owning Variant', () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-reading-claim-scope', 1, 4, 'مَالِكِ يَوْمِ الدِّينِ', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('variant-reading-claim-owner', 'ayah-reading-claim-scope', 'V-READING-A', '2026-11-14', '2026-11-14'), "
      "('variant-reading-claim-peer', 'ayah-reading-claim-scope', 'V-READING-B', '2026-11-14', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO variant_readings (id, variant_id, reading_text_ar, created_at) "
      "VALUES ('reading-claim-owner', 'variant-reading-claim-owner', 'مَالِكِ', '2026-11-14'), "
      "('reading-claim-peer', 'variant-reading-claim-peer', 'مَلِكِ', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, variant_reading_id, claim_text_ar, verification_status, created_at) "
      "VALUES ('claim-reading-specific', 'reading_attribution', 'reading-claim-owner', "
      "'نص متعلق بوجه القراءة المحدد', 'unreviewed', '2026-11-14')",
    );
    await database.customStatement(
      'INSERT INTO "references" (id, title_ar, created_at) '
      "VALUES ('ref-reading-specific', 'مرجع وجه القراءة', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO claim_references (claim_id, reference_id, citation_detail) "
      "VALUES ('claim-reading-specific', 'ref-reading-specific', 'ص ٨٢')",
    );

    final owner = await repository.load('variant-reading-claim-owner');
    final peer = await repository.load('variant-reading-claim-peer');

    expect(owner, isNotNull);
    expect(peer, isNotNull);
    expect(owner!.claims, hasLength(1));
    final claim = owner.claims.single;
    expect(claim.id, 'claim-reading-specific');
    expect(claim.subjectId, 'reading-claim-owner');
    expect(claim.subjectLabel, 'Reading form');
    expect(claim.references, hasLength(1));
    expect(claim.references.single.id, 'ref-reading-specific');
    expect(claim.references.single.citationDetail, 'ص ٨٢');
    expect(peer!.claims, isEmpty);
  });

  test('returns null when a Variant is not in the local database', () async {
    expect(await repository.load('missing-variant'), isNull);
  });
}
