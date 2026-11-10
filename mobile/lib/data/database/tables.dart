import 'package:drift/drift.dart';

part 'tables.g.dart';

@DataClassName('Ayah')
@TableIndex(name: 'ux_ayahs_surah_ayah', columns: {#surahNumber, #ayahNumber}, unique: true)
class Ayahs extends Table {
  TextColumn get id => text()();

  IntColumn get surahNumber =>
      integer().check(surahNumber.isBetweenValues(1, 114))();

  IntColumn get ayahNumber => integer().check(ayahNumber.isBiggerThanValue(0))();

  TextColumn get arabicText => text()();

  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Variant')
@TableIndex(name: 'idx_variants_ayah_id', columns: {#ayahId})
@TableIndex(name: 'ux_variants_variant_code', columns: {#variantCode}, unique: true)
class Variants extends Table {
  TextColumn get id => text()();

  TextColumn get ayahId => text().references(Ayahs, #id)();

  TextColumn get variantCode => text()();

  TextColumn get descriptionAr => text().nullable()();

  TextColumn get descriptionEn => text().nullable()();

  TextColumn get createdAt => text()();

  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('VariantReading')
@TableIndex(name: 'idx_variant_readings_variant_id', columns: {#variantId})
class VariantReadings extends Table {
  TextColumn get id => text()();

  TextColumn get variantId => text().references(Variants, #id)();

  TextColumn get readingTextAr => text()();

  TextColumn get description => text().nullable()();

  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}
