import 'package:drift/drift.dart';


@DataClassName('Ayah')
@TableIndex(name: 'ux_ayahs_surah_ayah', columns: {#surahNumber, #ayahNumber}, unique: true)
class Ayahs extends Table {
  TextColumn get id => text()();

  IntColumn get surahNumber =>
      integer().customConstraint('CHECK (surah_number BETWEEN 1 AND 114)')();

  IntColumn get ayahNumber => integer().customConstraint('CHECK (ayah_number > 0)')();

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

@DataClassName('Qari')
@TableIndex(name: 'ux_qaris_canonical_order', columns: {#canonicalOrder}, unique: true)
class Qaris extends Table {
  TextColumn get id => text()();

  TextColumn get nameAr => text()();

  TextColumn get nameEn => text().nullable()();

  TextColumn get kunyahOrTitle => text().nullable()();

  TextColumn get biography => text().nullable()();

  IntColumn get canonicalOrder => integer()();

  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Riwayah')
@TableIndex(name: 'idx_riwayat_qari_id', columns: {#qariId})
class Riwayat extends Table {
  TextColumn get id => text()();

  TextColumn get qariId => text().references(Qaris, #id)();

  TextColumn get nameAr => text()();

  TextColumn get nameEn => text().nullable()();

  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Tariq')
@TableIndex(name: 'idx_turuq_riwayah_id', columns: {#riwayahId})
class Turuq extends Table {
  TextColumn get id => text()();

  TextColumn get riwayahId => text().references(Riwayat, #id)();

  TextColumn get nameAr => text()();

  TextColumn get nameEn => text().nullable()();

  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TransmissionAssociation')
@TableIndex(name: 'idx_transmission_associations_variant_reading_id', columns: {#variantReadingId})
@TableIndex(name: 'idx_transmission_associations_tariq_id', columns: {#tariqId})
class TransmissionAssociations extends Table {
  TextColumn get id => text()();

  TextColumn get variantReadingId =>
      text().references(VariantReadings, #id)();

  TextColumn get tariqId => text().references(Turuq, #id)();

  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}
