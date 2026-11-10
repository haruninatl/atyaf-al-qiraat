import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:atyafalqiraat/data/database/app_database.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('initializes an empty version 1 database', () async {
    expect(database.schemaVersion, 1);

    // Opening the database runs the migration strategy.
    final result = await database.customSelect('PRAGMA foreign_keys').getSingle();
    expect(result.data['foreign_keys'], 1);
  });
}
