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

  test(
    'preserves multiple transmission associations on one reading form',
    () async {
      await database.customStatement(
        "INSERT INTO ayahs (id, surah_number, ayah_number, arabic_text, created_at) "
        "VALUES ('ayah-multiple-routes', 1, 4, 'مَالِكِ يَوْمِ الدِّينِ', '2026-12-02')",
      );
      await database.customStatement(
        "INSERT INTO variants (id, ayah_id, variant_code, created_at, updated_at) "
        "VALUES ('variant-multiple-routes', 'ayah-multiple-routes', "
        "'V-MULTIPLE-ROUTES', '2026-12-02', '2026-12-02')",
      );
      await database.customStatement(
        "INSERT INTO variant_readings (id, variant_id, reading_text_ar, created_at) "
        "VALUES ('reading-shared-form', 'variant-multiple-routes', "
        "'مَالِكِ', '2026-12-02')",
      );

      await database.customStatement(
        "INSERT INTO qaris (id, name_ar, name_en, canonical_order, created_at) "
        "VALUES ('qari-nafi', 'نَافِع', 'Nafiʿ', 1, '2026-12-02'), "
        "('qari-ibn-kathir', 'ابْنُ كَثِير', 'Ibn Kathir', 2, '2026-12-02')",
      );
      await database.customStatement(
        "INSERT INTO riwayat (id, qari_id, name_ar, name_en, created_at) "
        "VALUES ('riwayah-warsh', 'qari-nafi', 'وَرْش', 'Warsh', '2026-12-02'), "
        "('riwayah-bazzi', 'qari-ibn-kathir', 'الْبَزِّي', 'al-Bazzi', '2026-12-02')",
      );
      await database.customStatement(
        "INSERT INTO turuq (id, riwayah_id, name_ar, name_en, created_at) "
        "VALUES ('tariq-azraq', 'riwayah-warsh', 'طَرِيقُ الْأَزْرَقِ', "
        "'Tariq al-Azraq', '2026-12-02'), "
        "('tariq-ibn-mujahid', 'riwayah-bazzi', 'طَرِيقُ ابْنِ مُجَاهِدٍ', "
        "'Tariq Ibn Mujahid', '2026-12-02')",
      );
      await database.customStatement(
        "INSERT INTO transmission_associations "
        "(id, variant_reading_id, tariq_id, created_at) "
        "VALUES ('association-azraq', 'reading-shared-form', 'tariq-azraq', '2026-12-02'), "
        "('association-ibn-mujahid', 'reading-shared-form', "
        "'tariq-ibn-mujahid', '2026-12-02')",
      );

      final detail = await repository.load('variant-multiple-routes');

      expect(detail, isNotNull);
      expect(detail!.readings, hasLength(1));
      expect(detail.readings.single.id, 'reading-shared-form');
      expect(detail.readings.single.textAr, 'مَالِكِ');
      expect(detail.readings.single.transmissions, hasLength(2));

      final routes = detail.readings.single.transmissions;
      expect(
        routes.map((route) => route.associationId).toList(),
        ['association-azraq', 'association-ibn-mujahid'],
      );
      expect(
        routes.map((route) => route.qariNameEn).toList(),
        ['Nafiʿ', 'Ibn Kathir'],
      );
      expect(
        routes.map((route) => route.riwayahNameEn).toList(),
        ['Warsh', 'al-Bazzi'],
      );
      expect(
        routes.map((route) => route.tariqNameEn).toList(),
        ['Tariq al-Azraq', 'Tariq Ibn Mujahid'],
      );
    },
  );
}
