import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Ayahs, Variants, VariantReadings])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'atyaf_qiraat'));

  // The generated Drift superclass constructor does not expose a stable
  // parameter name for a super-parameter here.
  // ignore: use_super_parameters
  AppDatabase.forTesting(QueryExecutor executor) : super(executor);

  @override
  int get schemaVersion => 2;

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
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
