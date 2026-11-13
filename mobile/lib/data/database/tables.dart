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


@DataClassName('Rule')
class Rules extends Table {
  TextColumn get id => text()();

  TextColumn get nameAr => text()();

  TextColumn get nameEn => text().nullable()();

  TextColumn get descriptionAr => text().nullable()();

  TextColumn get descriptionEn => text().nullable()();

  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('VariantRule')
@TableIndex(name: 'idx_variant_rules_rule_id', columns: {#ruleId})
class VariantRules extends Table {
  TextColumn get variantId => text().references(Variants, #id)();

  TextColumn get ruleId => text().references(Rules, #id)();

  @override
  Set<Column> get primaryKey => {variantId, ruleId};
}

@DataClassName('ScholarlyReference')
class References extends Table {
  TextColumn get id => text()();

  TextColumn get titleAr => text().nullable()();

  TextColumn get titleEn => text().nullable()();

  TextColumn get authorAr => text().nullable()();

  TextColumn get authorEn => text().nullable()();

  TextColumn get workType => text().nullable()();

  TextColumn get edition => text().nullable()();

  TextColumn get publisher => text().nullable()();

  TextColumn get publicationYear => text().nullable()();

  TextColumn get volume => text().nullable()();

  TextColumn get page => text().nullable()();

  TextColumn get sourceLocator => text().nullable()();

  TextColumn get sourceNotes => text().nullable()();

  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  String get tableName => 'references';
}

@DataClassName('MeaningInsight')
@TableIndex(name: 'idx_meaning_insights_variant_id', columns: {#variantId})
class MeaningInsights extends Table {
  TextColumn get id => text()();

  TextColumn get variantId => text().references(Variants, #id)();

  TextColumn get insightType => text()();

  TextColumn get explanationAr => text().nullable()();

  TextColumn get explanationEn => text().nullable()();

  TextColumn get interpretationStatus => text()();

  TextColumn get createdAt => text()();

  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ScholarlyClaim')
@TableIndex(name: 'idx_scholarly_claims_variant_id', columns: {#variantId})
@TableIndex(name: 'idx_scholarly_claims_variant_reading_id', columns: {#variantReadingId})
@TableIndex(name: 'idx_scholarly_claims_transmission_association_id', columns: {#transmissionAssociationId})
@TableIndex(name: 'idx_scholarly_claims_meaning_insight_id', columns: {#meaningInsightId})
@TableIndex(name: 'idx_scholarly_claims_rule_id', columns: {#ruleId})
@TableIndex(name: 'idx_scholarly_claims_ayah_id', columns: {#ayahId})
@TableIndex(name: 'idx_scholarly_claims_qari_id', columns: {#qariId})
class ScholarlyClaims extends Table {
  TextColumn get id => text().customConstraint(
        'CHECK ((variant_id IS NOT NULL) + '
        '(variant_reading_id IS NOT NULL) + '
        '(transmission_association_id IS NOT NULL) + '
        '(meaning_insight_id IS NOT NULL) + '
        '(rule_id IS NOT NULL) + '
        '(ayah_id IS NOT NULL) + '
        '(qari_id IS NOT NULL) = 1)',
      )();

  TextColumn get claimType => text()();

  TextColumn get variantId => text().nullable().references(Variants, #id)();

  TextColumn get variantReadingId =>
      text().nullable().references(VariantReadings, #id)();

  TextColumn get transmissionAssociationId =>
      text().nullable().references(TransmissionAssociations, #id)();

  TextColumn get meaningInsightId =>
      text().nullable().references(MeaningInsights, #id)();

  TextColumn get ruleId => text().nullable().references(Rules, #id)();

  TextColumn get ayahId => text().nullable().references(Ayahs, #id)();

  TextColumn get qariId => text().nullable().references(Qaris, #id)();

  TextColumn get claimTextAr => text().nullable()();

  TextColumn get claimTextEn => text().nullable()();

  TextColumn get verificationStatus => text()();

  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ClaimReference')
@TableIndex(name: 'idx_claim_references_reference_id', columns: {#referenceId})
class ClaimReferences extends Table {
  TextColumn get claimId => text().references(ScholarlyClaims, #id)();

  TextColumn get referenceId => text().references(References, #id)();

  TextColumn get citationDetail => text().nullable()();

  TextColumn get quotationAr => text().nullable()();

  TextColumn get quotationEn => text().nullable()();

  @override
  Set<Column> get primaryKey => {claimId, referenceId};
}


@DataClassName('DatasetRelease')
class DatasetReleases extends Table {
  TextColumn get id => text()();

  TextColumn get version => text()();

  TextColumn get description => text().nullable()();

  TextColumn get createdAt => text()();

  TextColumn get approvedAt => text().nullable()();

  TextColumn get checksum => text().nullable()();

  IntColumn get schemaVersion => integer()();

  TextColumn get status => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DatasetImport')
@TableIndex(name: 'idx_dataset_imports_dataset_release_id', columns: {#datasetReleaseId})
class DatasetImports extends Table {
  TextColumn get id => text()();

  TextColumn get datasetReleaseId =>
      text().references(DatasetReleases, #id)();

  TextColumn get startedAt => text()();

  TextColumn get completedAt => text().nullable()();

  TextColumn get status => text()();

  IntColumn get recordsProcessed =>
      integer().withDefault(const Constant(0))();

  IntColumn get recordsInserted =>
      integer().withDefault(const Constant(0))();

  IntColumn get recordsUpdated =>
      integer().withDefault(const Constant(0))();

  IntColumn get recordsRejected =>
      integer().withDefault(const Constant(0))();

  IntColumn get errorCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ImportError')
@TableIndex(name: 'idx_import_errors_import_id', columns: {#importId})
class ImportErrors extends Table {
  TextColumn get id => text()();

  TextColumn get importId => text().references(DatasetImports, #id)();

  TextColumn get recordId => text().nullable()();

  TextColumn get entityType => text().nullable()();

  TextColumn get errorCode => text()();

  TextColumn get errorMessage => text()();

  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}
