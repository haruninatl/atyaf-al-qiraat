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
  int get schemaVersion => 6;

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
          // Versions before 4 create scholarly_claims from the current v6
          // definition in the historical create-table migration above.
          // Only v4 and v5 databases contain the legacy five-subject table.
          if (from >= 4 && from < 6) {
            // SQLite requires foreign keys to be disabled before a transaction
            // when rebuilding a referenced parent table.
            await customStatement('PRAGMA foreign_keys = OFF');
            try {
              await transaction(() async {
                await migrator.alterTable(
                  TableMigration(
                    scholarlyClaims,
                    newColumns: [
                      scholarlyClaims.ayahId,
                      scholarlyClaims.qariId,
                    ],
                  ),
                );

                // TableMigration preserves existing indexes, but does not
                // create indexes declared only for newly added columns.
                await customStatement(
                  'CREATE INDEX IF NOT EXISTS '
                  'idx_scholarly_claims_ayah_id '
                  'ON scholarly_claims (ayah_id)',
                );
                await customStatement(
                  'CREATE INDEX IF NOT EXISTS '
                  'idx_scholarly_claims_qari_id '
                  'ON scholarly_claims (qari_id)',
                );

                final violations =
                    await customSelect('PRAGMA foreign_key_check').get();
                if (violations.isNotEmpty) {
                  throw StateError(
                    'Foreign-key violations after schema v6 migration: '
                    '${violations.map((row) => row.data).toList()}',
                  );
                }
              });
            } finally {
              await customStatement('PRAGMA foreign_keys = ON');
            }
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
