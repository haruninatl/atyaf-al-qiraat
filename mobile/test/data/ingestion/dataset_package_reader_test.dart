import 'dart:convert';
import 'dart:io';

import 'package:atyafalqiraat/data/ingestion/dataset_package_reader.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory temporaryDirectory;
  late Directory packageDirectory;
  late DatasetPackageReader reader;

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp('atyaf-package-');
    packageDirectory = temporaryDirectory;
    final manifestSchema = jsonDecode(
      await File('../data/schemas/manifest.schema.json').readAsString(),
    ) as Map<String, dynamic>;
    final entitiesSchema = jsonDecode(
      await File('../data/schemas/entities.schema.json').readAsString(),
    ) as Map<String, dynamic>;
    reader = DatasetPackageReader(
      manifestSchema: manifestSchema,
      entitiesSchema: entitiesSchema,
    );
    await _writeBasePackage(packageDirectory);
  });

  tearDown(() async {
    await temporaryDirectory.delete(recursive: true);
  });

  test('bundled Flutter schemas exactly match canonical repository schemas',
      () async {
    final canonicalManifest =
        await File('../data/schemas/manifest.schema.json').readAsString();
    final canonicalEntities =
        await File('../data/schemas/entities.schema.json').readAsString();
    expect(
      await rootBundle.loadString(
        'assets/dataset_schemas/manifest.schema.json',
      ),
      canonicalManifest,
    );
    expect(
      await rootBundle.loadString(
        'assets/dataset_schemas/entities.schema.json',
      ),
      canonicalEntities,
    );
  });

  test('reads and validates a synthetic package and preserves Arabic tashkīl',
      () async {
    final package = await reader.readAndValidate(packageDirectory);
    expect(package.datasetId, 'synthetic-test-dataset');
    expect(package.version, '0.0.1');
    expect(
      package.records['ayahs']!.single['arabic_text'],
      'نَصٌّ تَجْرِيبِيٌّ',
    );
  });

  test('rejects invalid manifest structure', () async {
    final manifest = jsonDecode(
      await File('${packageDirectory.path}/manifest.json').readAsString(),
    ) as Map<String, dynamic>;
    manifest['schema_version'] = 0;
    await File('${packageDirectory.path}/manifest.json')
        .writeAsString(jsonEncode(manifest));

    await expectLater(
      reader.readAndValidate(packageDirectory),
      throwsA(isA<DatasetPackageValidationException>()),
    );
  });

  test('rejects manifest record count mismatch', () async {
    final manifest = jsonDecode(
      await File('${packageDirectory.path}/manifest.json').readAsString(),
    ) as Map<String, dynamic>;
    manifest['record_counts']['ayahs'] = 2;
    await File('${packageDirectory.path}/manifest.json')
        .writeAsString(jsonEncode(manifest));

    await expectLater(
      reader.readAndValidate(packageDirectory),
      throwsA(
        isA<DatasetPackageValidationException>().having(
          (error) => error.errors.join('\n'),
          'errors',
          contains('expected 2, found 1'),
        ),
      ),
    );
  });

  test('rejects duplicate stable identifiers', () async {
    final path = File('${packageDirectory.path}/ayahs.json');
    final records = jsonDecode(await path.readAsString()) as List<dynamic>;
    records.add(Map<String, dynamic>.from(records.single as Map));
    await path.writeAsString(jsonEncode(records));

    await expectLater(
      reader.readAndValidate(packageDirectory),
      throwsA(
        isA<DatasetPackageValidationException>().having(
          (error) => error.errors.join('\n'),
          'errors',
          contains('duplicate identifier'),
        ),
      ),
    );
  });

  test('rejects unresolved foreign keys', () async {
    final path = File('${packageDirectory.path}/variants.json');
    final records = jsonDecode(await path.readAsString()) as List<dynamic>;
    (records.single as Map<String, dynamic>)['ayah_id'] = 'missing-ayah';
    await path.writeAsString(jsonEncode(records));

    await expectLater(
      reader.readAndValidate(packageDirectory),
      throwsA(
        isA<DatasetPackageValidationException>().having(
          (error) => error.errors.join('\n'),
          'errors',
          contains('unresolved ayahs id'),
        ),
      ),
    );
  });

  test('resolves foreign keys against explicitly supplied existing state',
      () async {
    final ayahs = File('${packageDirectory.path}/ayahs.json');
    await ayahs.writeAsString('[]');
    final manifestPath = File('${packageDirectory.path}/manifest.json');
    final manifest =
        jsonDecode(await manifestPath.readAsString()) as Map<String, dynamic>;
    manifest['record_counts']['ayahs'] = 0;
    await manifestPath.writeAsString(jsonEncode(manifest));

    final package = await reader.readAndValidate(
      packageDirectory,
      existingIds: {
        'ayahs': {'ayah-test-1'},
      },
    );
    expect(package.records['ayahs'], isEmpty);
  });

  test('rejects missing dependencies and accepts available dependencies',
      () async {
    final manifestPath = File('${packageDirectory.path}/manifest.json');
    final manifest =
        jsonDecode(await manifestPath.readAsString()) as Map<String, dynamic>;
    manifest['dependencies'] = ['base-dataset'];
    await manifestPath.writeAsString(jsonEncode(manifest));

    await expectLater(
      reader.readAndValidate(packageDirectory),
      throwsA(isA<DatasetPackageValidationException>()),
    );

    final package = await reader.readAndValidate(
      packageDirectory,
      availableDependencies: {'base-dataset'},
    );
    expect(package.datasetId, 'synthetic-test-dataset');
  });

  test('rejects duplicate composite relationship keys', () async {
    final manifestPath = File('${packageDirectory.path}/manifest.json');
    final manifest =
        jsonDecode(await manifestPath.readAsString()) as Map<String, dynamic>;
    manifest['included_entities'].add('rules');
    manifest['included_entities'].add('variant_rules');
    manifest['record_counts']['rules'] = 1;
    manifest['record_counts']['variant_rules'] = 2;
    await manifestPath.writeAsString(jsonEncode(manifest));

    await File('${packageDirectory.path}/rules.json').writeAsString(
      jsonEncode([
        {
          'id': 'rule-test-1',
          'name_ar': 'قَاعِدَةٌ تَجْرِيبِيَّةٌ',
          'created_at': 'test-fixture',
        }
      ]),
    );
    await File('${packageDirectory.path}/variant_rules.json').writeAsString(
      jsonEncode([
        {'variant_id': 'variant-test-1', 'rule_id': 'rule-test-1'},
        {'variant_id': 'variant-test-1', 'rule_id': 'rule-test-1'},
      ]),
    );

    await expectLater(
      reader.readAndValidate(packageDirectory),
      throwsA(
        isA<DatasetPackageValidationException>().having(
          (error) => error.errors.join('\n'),
          'errors',
          contains('duplicate composite key'),
        ),
      ),
    );
  });

  test('rejects duplicate Ayah, Variant, and Qari natural unique keys',
      () async {
    Future<void> expectNaturalKeyFailure(
      String entity,
      List<Map<String, dynamic>> records,
    ) async {
      final manifestPath = File('${packageDirectory.path}/manifest.json');
      final manifest =
          jsonDecode(await manifestPath.readAsString()) as Map<String, dynamic>;
      if (!(manifest['included_entities'] as List).contains(entity)) {
        (manifest['included_entities'] as List).add(entity);
      }
      manifest['record_counts'][entity] = records.length;
      await manifestPath.writeAsString(jsonEncode(manifest));
      await File('${packageDirectory.path}/$entity.json')
          .writeAsString(jsonEncode(records));

      await expectLater(
        reader.readAndValidate(packageDirectory),
        throwsA(
          isA<DatasetPackageValidationException>().having(
            (error) => error.errors.join('\\n'),
            'errors',
            contains('duplicate natural unique key'),
          ),
        ),
      );
    }

    final ayah = jsonDecode(
      await File('${packageDirectory.path}/ayahs.json').readAsString(),
    ).single as Map<String, dynamic>;
    await expectNaturalKeyFailure('ayahs', [
      Map<String, dynamic>.from(ayah),
      {...ayah, 'id': 'ayah-test-2'},
    ]);

    await _writeBasePackage(packageDirectory);
    final variant = jsonDecode(
      await File('${packageDirectory.path}/variants.json').readAsString(),
    ).single as Map<String, dynamic>;
    await expectNaturalKeyFailure('variants', [
      Map<String, dynamic>.from(variant),
      {...variant, 'id': 'variant-test-2'},
    ]);

    await _writeBasePackage(packageDirectory);
    await expectNaturalKeyFailure('qaris', [
      {
        'id': 'qari-test-1',
        'name_ar': 'قَارِئٌ أَوَّلُ',
        'canonical_order': 1,
        'created_at': 'test-fixture',
      },
      {
        'id': 'qari-test-2',
        'name_ar': 'قَارِئٌ ثَانٍ',
        'canonical_order': 1,
        'created_at': 'test-fixture',
      },
    ]);
  });

}

Future<void> _writeBasePackage(Directory directory) async {
  final manifest = {
    'dataset_id': 'synthetic-test-dataset',
    'version': '0.0.1',
    'schema_version': 1,
    'included_entities': ['ayahs', 'variants'],
    'record_counts': {'ayahs': 1, 'variants': 1},
    'dependencies': [],
    'approval_status': 'test-only',
    'created_at': 'test-fixture',
  };
  final records = {
    'ayahs': [
      {
        'id': 'ayah-test-1',
        'surah_number': 1,
        'ayah_number': 1,
        'arabic_text': 'نَصٌّ تَجْرِيبِيٌّ',
        'created_at': 'test-fixture',
      }
    ],
    'variants': [
      {
        'id': 'variant-test-1',
        'ayah_id': 'ayah-test-1',
        'variant_code': 'TEST-001',
        'created_at': 'test-fixture',
        'updated_at': 'test-fixture',
      }
    ],
  };

  await File('${directory.path}/manifest.json')
      .writeAsString(jsonEncode(manifest));
  for (final entry in records.entries) {
    await File('${directory.path}/${entry.key}.json')
        .writeAsString(jsonEncode(entry.value));
  }
}
