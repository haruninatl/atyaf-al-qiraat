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
    this.descriptionAr,
    this.descriptionEn,
    this.isDevelopmentPreview = false,
    this.sourceCitation,
    this.sourceUrl,
  });

  final String id;
  final String variantCode;
  final int surahNumber;
  final int ayahNumber;
  final List<String> readingForms;
  final bool hasMeaningInsights;
  final String? descriptionAr;
  final String? descriptionEn;
  final bool isDevelopmentPreview;
  final String? sourceCitation;
  final String? sourceUrl;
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
    final ayahsByVariantId = {
      for (final row in variantRows)
        row.readTable(_database.variants).id: row.readTable(_database.ayahs),
    };
    final variantIds = variants.map((variant) => variant.id).toList();

    final readings = await (_database.select(_database.variantReadings)
          ..where((reading) => reading.variantId.isIn(variantIds))
          ..orderBy([
            (reading) => OrderingTerm.asc(reading.createdAt),
            (reading) => OrderingTerm.asc(reading.id),
          ]))
        .get();

    final readingsByVariantId = <String, List<String>>{};
    for (final reading in readings) {
      readingsByVariantId
          .putIfAbsent(reading.variantId, () => [])
          .add(reading.readingTextAr);
    }

    final insights = await (_database.select(_database.meaningInsights)
          ..where((insight) => insight.variantId.isIn(variantIds)))
        .get();
    final variantsWithInsights =
        insights.map((insight) => insight.variantId).toSet();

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
          descriptionAr: variant.descriptionAr,
          descriptionEn: variant.descriptionEn,
        ),
    ];
  }
}
