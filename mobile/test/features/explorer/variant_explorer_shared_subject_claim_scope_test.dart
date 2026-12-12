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

  test('fans Ayah- and Qari-subject claim references out only to related Variants',
      () async {
    await database.customStatement(
      "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
      "VALUES ('ayah-shared', 1, 4, 'مَالِكِ يَوْمِ الدِّينِ', '2026-11-15'), "
      "('ayah-other', 1, 5, 'إِيَّاكَ نَعْبُدُ', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
      "VALUES ('variant-a', 'ayah-shared', 'V-A', '2026-11-15', '2026-11-15'), "
      "('variant-b', 'ayah-shared', 'V-B', '2026-11-15', '2026-11-15'), "
      "('variant-c', 'ayah-other', 'V-C', '2026-11-15', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO variant_readings (id, variant_id, reading_text_ar, created_at) "
      "VALUES ('reading-a', 'variant-a', 'مَالِكِ', '2026-11-15'), "
      "('reading-b', 'variant-b', 'مَلِكِ', '2026-11-15'), "
      "('reading-c', 'variant-c', 'نَعْبُدُ', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO qaris (id, name_ar, name_en, canonical_order, created_at) "
      "VALUES ('qari-nafi', 'نَافِع', 'Nafi', 1, '2026-11-15'), "
      "('qari-ibn-kathir', 'ابْنُ كَثِير', 'Ibn Kathir', 2, '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO riwayat (id, qari_id, name_ar, name_en, created_at) "
      "VALUES ('riwayah-warsh', 'qari-nafi', 'وَرْش', 'Warsh', '2026-11-15'), "
      "('riwayah-bazzi', 'qari-ibn-kathir', 'الْبَزِّي', 'Al-Bazzi', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO turuq (id, riwayah_id, name_ar, name_en, created_at) "
      "VALUES ('tariq-a', 'riwayah-warsh', 'طَرِيقُ الْأَزْرَقِ', "
      "'al-Azraq', '2026-11-15'), "
      "('tariq-b', 'riwayah-bazzi', 'طَرِيقُ أَبِي رَبِيعَةَ', "
      "'Tariq Abi Rabiah', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO transmission_associations "
      "(id, variant_reading_id, tariq_id, created_at) "
      "VALUES ('association-a', 'reading-a', 'tariq-a', '2026-11-15'), "
      "('association-b', 'reading-b', 'tariq-a', '2026-11-15'), "
      "('association-c', 'reading-c', 'tariq-b', '2026-11-15')",
    );
    await database.customStatement(
      'INSERT INTO "references" (id, title_ar, author_ar, created_at) '
      "VALUES ('reference-ayah', 'تفسير الطبري', 'الطبري', '2026-11-15'), "
      "('reference-qari', 'معرفة القراء الكبار', 'الذهبي', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, ayah_id, verification_status, created_at) "
      "VALUES ('claim-ayah', 'revelation_context', 'ayah-shared', "
      "'unreviewed', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO scholarly_claims "
      "(id, claim_type, qari_id, verification_status, created_at) "
      "VALUES ('claim-qari', 'reciter_history', 'qari-nafi', "
      "'unreviewed', '2026-11-15')",
    );
    await database.customStatement(
      "INSERT INTO claim_references (claim_id, reference_id, citation_detail) "
      "VALUES ('claim-ayah', 'reference-ayah', 'الفاتحة، الآية ٤'), "
      "('claim-qari', 'reference-qari', 'ترجمة نافع')",
    );

    final items = await VariantExplorerRepository(database).loadItems();
    final first = items.singleWhere((item) => item.id == 'variant-a')
        .searchableMetadata;
    final second = items.singleWhere((item) => item.id == 'variant-b')
        .searchableMetadata;
    final unrelated = items.singleWhere((item) => item.id == 'variant-c')
        .searchableMetadata;

    for (final metadata in [first, second]) {
      expect(metadata, contains('تفسير الطبري'));
      expect(metadata, contains('الفاتحة، الآية ٤'));
      expect(metadata, contains('معرفة القراء الكبار'));
      expect(metadata, contains('ترجمة نافع'));
    }

    expect(unrelated, isNot(contains('تفسير الطبري')));
    expect(unrelated, isNot(contains('الفاتحة، الآية ٤')));
    expect(unrelated, isNot(contains('معرفة القراء الكبار')));
    expect(unrelated, isNot(contains('ترجمة نافع')));
  });
}
