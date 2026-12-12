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

  test('keeps one shared source attached to each claim with its own citation details',
      () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-shared-source', 1, 4, 'مَالِكِ يَوْمِ الدِّينِ', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('variant-shared-source', 'ayah-shared-source', 'V-SHARED-SOURCE', "
      "'2026-11-14', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, variant_id, claim_text_en, verification_status, created_at) "
      "VALUES ('claim-reading-evidence', 'linguistic_analysis', "
      "'variant-shared-source', 'A claim about the reading form.', "
      "'unreviewed', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, ayah_id, claim_text_en, verification_status, created_at) "
      "VALUES ('claim-ayah-evidence', 'revelation_context', "
      "'ayah-shared-source', 'A claim about the verse context.', "
      "'unreviewed', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO \"references\" "
      "(id, title_ar, title_en, author_ar, created_at) "
      "VALUES ('ref-shared-source', 'النشر في القراءات العشر', "
      "'Al-Nashr fi al-Qiraat al-Ashr', 'ابن الجزري', '2026-11-14')",
    );
    await database.customStatement(
      "INSERT INTO claim_references "
      "(claim_id, reference_id, citation_detail, quotation_ar, quotation_en) "
      "VALUES "
      "('claim-reading-evidence', 'ref-shared-source', 'ج ١، ص ١٠٧', "
      "'نصٌّ متعلق بوجه القراءة', 'Quotation supporting the reading claim.'), "
      "('claim-ayah-evidence', 'ref-shared-source', 'ج ١، ص ١٠٨', "
      "'نصٌّ متعلق بسياق الآية', 'Quotation supporting the context claim.')",
    );

    final detail = await repository.load('variant-shared-source');

    expect(detail, isNotNull);
    expect(detail!.claims, hasLength(2));

    final readingClaim = detail.claims.singleWhere(
      (claim) => claim.id == 'claim-reading-evidence',
    );
    final ayahClaim = detail.claims.singleWhere(
      (claim) => claim.id == 'claim-ayah-evidence',
    );

    expect(readingClaim.subjectLabel, 'Variant');
    expect(ayahClaim.subjectLabel, 'Ayah');
    expect(readingClaim.references, hasLength(1));
    expect(ayahClaim.references, hasLength(1));

    final readingReference = readingClaim.references.single;
    final ayahReference = ayahClaim.references.single;
    expect(readingReference.id, 'ref-shared-source');
    expect(ayahReference.id, 'ref-shared-source');
    expect(readingReference.titleAr, 'النشر في القراءات العشر');
    expect(ayahReference.titleAr, 'النشر في القراءات العشر');
    expect(readingReference.citationDetail, 'ج ١، ص ١٠٧');
    expect(ayahReference.citationDetail, 'ج ١، ص ١٠٨');
    expect(readingReference.quotationAr, 'نصٌّ متعلق بوجه القراءة');
    expect(ayahReference.quotationAr, 'نصٌّ متعلق بسياق الآية');
    expect(readingReference.quotationEn,
        'Quotation supporting the reading claim.');
    expect(ayahReference.quotationEn,
        'Quotation supporting the context claim.');
  });
}
