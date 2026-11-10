import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Ayahs,
    Variants,
    VariantReadings,
    Qaris,
    Riwayat,
    Turuq,
    TransmissionAssociations,
    Rules,
    VariantRules,
    References,
    MeaningInsights,
    ScholarlyClaims,
    ClaimReferences,
    DatasetReleases,
    DatasetImports,
    ImportErrors,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'atyaf_qiraat'));

  // The generated Drift superclass constructor does not expose a stable
  // parameter name for a super-parameter here.
  // ignore: use_super_parameters
  AppDatabase.forTesting(QueryExecutor executor) : super(executor);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator migrator) async {
          await migrator.createAll();
        },
        onUpgrade: (Migrator migrator, int from, int to) async {
          if (from < 2) {
            await migrator.createTable(ayahs);
            await migrator.createTable(variants);
            await migrator.createTable(variantReadings);
          }
          if (from < 3) {
            await migrator.createTable(qaris);
            await migrator.createTable(riwayat);
            await migrator.createTable(turuq);
            await migrator.createTable(transmissionAssociations);
          }
          if (from < 4) {
            await migrator.createTable(rules);
            await migrator.createTable(variantRules);
            await migrator.createTable(references);
            await migrator.createTable(meaningInsights);
            await migrator.createTable(scholarlyClaims);
            await migrator.createTable(claimReferences);
          }
          if (from < 5) {
            await migrator.createTable(datasetReleases);
            await migrator.createTable(datasetImports);
            await migrator.createTable(importErrors);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
