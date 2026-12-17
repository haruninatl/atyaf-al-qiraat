import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/app_database.dart';
import 'development_variant_preview.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(() {
    database.close();
  });
  return database;
});

final variantExplorerRepositoryProvider =
    Provider<VariantExplorerRepository>((ref) {
  return VariantExplorerRepository(ref.watch(appDatabaseProvider));
});

final variantExplorerItemsProvider =
    FutureProvider<List<VariantExplorerItem>>((ref) async {
  final items = await ref.watch(variantExplorerRepositoryProvider).loadItems();
  if (items.isNotEmpty) return items;

  // Review builds can opt into the source-traceable preview independently
  // of Flutter's build mode. The preview remains separate from the database.
  const previewEnabled = bool.fromEnvironment(
    'ATYAF_DEVELOPMENT_PREVIEW',
    defaultValue: kDebugMode,
  );
  if (!previewEnabled) return items;
  return developmentVariantPreviewItems;
});

class VariantExplorerItem {
  const VariantExplorerItem({
    required this.id,
    required this.variantCode,
    required this.surahNumber,
    required this.ayahNumber,
    required this.readingForms,
    required this.hasMeaningInsights,
    this.hasTransmissionInfo = false,
    this.descriptionAr,
    this.descriptionEn,
    this.isDevelopmentPreview = false,
    this.sourceCitation,
    this.sourceUrl,
    this.searchableMetadata = const [],
  });

  final String id;
  final String variantCode;
  final int surahNumber;
  final int ayahNumber;
  final List<String> readingForms;
  final bool hasMeaningInsights;
  final bool hasTransmissionInfo;
  final String? descriptionAr;
  final String? descriptionEn;
  final bool isDevelopmentPreview;
  final String? sourceCitation;
  final String? sourceUrl;
  final List<String> searchableMetadata;
}

class VariantExplorerRepository {
  const VariantExplorerRepository(this._database);

  final AppDatabase _database;

  Future<List<VariantExplorerItem>> loadItems() async {
    final variantRows = await (_database.select(_database.variants).join([
      innerJoin(
        _database.ayahs,
        _database.ayahs.id.equalsExp(_database.variants.ayahId),
      ),
    ])
          ..orderBy([
            OrderingTerm.asc(_database.ayahs.surahNumber),
            OrderingTerm.asc(_database.ayahs.ayahNumber),
            OrderingTerm.asc(_database.variants.variantCode),
          ]))
        .get();

    if (variantRows.isEmpty) return const [];

    final variants = variantRows.map((row) => row.readTable(_database.variants)).toList();
    final variantIds = variants.map((variant) => variant.id).toList();
    final ayahsByVariantId = {
      for (final row in variantRows)
        row.readTable(_database.variants).id: row.readTable(_database.ayahs),
    };
    const metadataBatchSize = 500;
    final readingsByVariantId = <String, List<String>>{};
    for (var offset = 0; offset < variantIds.length; offset += metadataBatchSize) {
      final batch = variantIds.skip(offset).take(metadataBatchSize).toList();
      final readings = await (_database.select(_database.variantReadings)
            ..where((reading) => reading.variantId.isIn(batch))
            ..orderBy([
              (reading) => OrderingTerm.asc(reading.createdAt),
              (reading) => OrderingTerm.asc(reading.id),
            ]))
          .get();
      for (final reading in readings) {
        readingsByVariantId
            .putIfAbsent(reading.variantId, () => [])
            .add(reading.readingTextAr);
      }
    }

    final searchableMetadataByVariantId = <String, List<String>>{
      for (final id in variantIds) id: <String>[],
    };

    void addSearchMetadata(String variantId, Iterable<String?> values) {
      searchableMetadataByVariantId[variantId]!.addAll(
        values.whereType<String>().where((value) => value.trim().isNotEmpty),
      );
    }

    // Keep each raw SQL batch comfortably below SQLite's bind-variable
    // limit while retaining exact variant scoping for large datasets.
    final variantsWithTransmission = <String>{};

    for (var offset = 0; offset < variantIds.length; offset += metadataBatchSize) {
      final batch = variantIds.skip(offset).take(metadataBatchSize).toList();
      final placeholders = List.filled(batch.length, '?').join(', ');
      final variables = [
        for (final id in batch) Variable.withString(id),
      ];

      final transmissionRows = await _database.customSelect(
        'SELECT vr.variant_id, q.id AS qari_id, q.name_ar AS qari_name_ar, '
        'q.name_en AS qari_name_en, r.id AS riwayah_id, '
        'r.name_ar AS riwayah_name_ar, r.name_en AS riwayah_name_en, '
        't.id AS tariq_id, t.name_ar AS tariq_name_ar, '
        't.name_en AS tariq_name_en '
        'FROM transmission_associations ta '
        'INNER JOIN variant_readings vr ON vr.id = ta.variant_reading_id '
        'INNER JOIN variants v ON v.id = vr.variant_id '
        'INNER JOIN turuq t ON t.id = ta.tariq_id '
        'INNER JOIN riwayat r ON r.id = t.riwayah_id '
        'INNER JOIN qaris q ON q.id = r.qari_id '
        'WHERE vr.variant_id IN ($placeholders)',
        variables: variables,
      ).get();
      for (final row in transmissionRows) {
        final variantId = row.read<String>('variant_id');
        variantsWithTransmission.add(variantId);
        addSearchMetadata(variantId, [
          row.read<String>('qari_id'),
          row.read<String>('qari_name_ar'),
          row.read<String?>('qari_name_en'),
          row.read<String>('riwayah_id'),
          row.read<String>('riwayah_name_ar'),
          row.read<String?>('riwayah_name_en'),
          row.read<String>('tariq_id'),
          row.read<String>('tariq_name_ar'),
          row.read<String?>('tariq_name_en'),
        ]);
      }

      final ruleRows = await _database.customSelect(
        'SELECT vr.variant_id, r.id, r.name_ar, r.name_en '
        'FROM variant_rules vr '
        'INNER JOIN variants v ON v.id = vr.variant_id '
        'INNER JOIN rules r ON r.id = vr.rule_id '
        'WHERE vr.variant_id IN ($placeholders)',
        variables: variables,
      ).get();
      for (final row in ruleRows) {
        addSearchMetadata(row.read<String>('variant_id'), [
          row.read<String>('id'),
          row.read<String>('name_ar'),
          row.read<String?>('name_en'),
        ]);
      }

      final scopedClaimSql = '''
        WITH variant_scope AS (
          SELECT sc.id AS claim_id, v.id AS variant_id
          FROM scholarly_claims sc
          INNER JOIN variants v ON v.id = sc.variant_id
          UNION
          SELECT sc.id, v.id
          FROM scholarly_claims sc
          INNER JOIN variants v ON v.ayah_id = sc.ayah_id
          UNION
          SELECT sc.id, vr.variant_id
          FROM scholarly_claims sc
          INNER JOIN variant_readings vr ON vr.id = sc.variant_reading_id
          INNER JOIN variants v ON v.id = vr.variant_id
          UNION
          SELECT sc.id, vr.variant_id
          FROM scholarly_claims sc
          INNER JOIN transmission_associations ta
            ON ta.id = sc.transmission_association_id
          INNER JOIN variant_readings vr ON vr.id = ta.variant_reading_id
          INNER JOIN variants v ON v.id = vr.variant_id
          UNION
          SELECT sc.id, mi.variant_id
          FROM scholarly_claims sc
          INNER JOIN meaning_insights mi ON mi.id = sc.meaning_insight_id
          INNER JOIN variants v ON v.id = mi.variant_id
          UNION
          SELECT sc.id, vru.variant_id
          FROM scholarly_claims sc
          INNER JOIN variant_rules vru ON vru.rule_id = sc.rule_id
          INNER JOIN variants v ON v.id = vru.variant_id
          UNION
          SELECT sc.id, vr.variant_id
          FROM scholarly_claims sc
          INNER JOIN qaris q ON q.id = sc.qari_id
          INNER JOIN riwayat r ON r.qari_id = q.id
          INNER JOIN turuq t ON t.riwayah_id = r.id
          INNER JOIN transmission_associations ta ON ta.tariq_id = t.id
          INNER JOIN variant_readings vr ON vr.id = ta.variant_reading_id
          INNER JOIN variants v ON v.id = vr.variant_id
        )
        SELECT DISTINCT vs.variant_id, ref.title_ar, ref.title_en,
          ref.author_ar, ref.author_en, ref.work_type, ref.edition,
          ref.publisher, ref.publication_year, ref.volume, ref.page,
          ref.source_locator, ref.source_notes, cr.citation_detail
        FROM variant_scope vs
        INNER JOIN claim_references cr ON cr.claim_id = vs.claim_id
        INNER JOIN "references" ref ON ref.id = cr.reference_id
        WHERE vs.variant_id IN ($placeholders)
      ''';
      final referenceRows = await _database.customSelect(
        scopedClaimSql,
        variables: variables,
      ).get();
      for (final row in referenceRows) {
        addSearchMetadata(row.read<String>('variant_id'), [
          row.read<String?>('title_ar'),
          row.read<String?>('title_en'),
          row.read<String?>('author_ar'),
          row.read<String?>('author_en'),
          row.read<String?>('work_type'),
          row.read<String?>('edition'),
          row.read<String?>('publisher'),
          row.read<String?>('publication_year'),
          row.read<String?>('volume'),
          row.read<String?>('page'),
          row.read<String?>('source_locator'),
          row.read<String?>('source_notes'),
          row.read<String?>('citation_detail'),
        ]);
      }
    }

    final variantsWithInsights = <String>{};
    for (var offset = 0; offset < variantIds.length; offset += metadataBatchSize) {
      final batch = variantIds.skip(offset).take(metadataBatchSize).toList();
      final insights = await (_database.select(_database.meaningInsights)
            ..where((insight) => insight.variantId.isIn(batch)))
          .get();
      variantsWithInsights.addAll(
        insights.map((insight) => insight.variantId),
      );
    }

    return [
      for (final variant in variants)
        VariantExplorerItem(
          id: variant.id,
          variantCode: variant.variantCode,
          surahNumber: ayahsByVariantId[variant.id]!.surahNumber,
          ayahNumber: ayahsByVariantId[variant.id]!.ayahNumber,
          readingForms:
              List.unmodifiable(readingsByVariantId[variant.id] ?? const []),
          hasMeaningInsights: variantsWithInsights.contains(variant.id),
          hasTransmissionInfo: variantsWithTransmission.contains(variant.id),
          descriptionAr: variant.descriptionAr,
          descriptionEn: variant.descriptionEn,
          searchableMetadata: List.unmodifiable(
            searchableMetadataByVariantId[variant.id] ?? const [],
          ),
        ),
    ];
  }
}
