import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:json_schema/json_schema.dart';

const Map<String, String> _entityDefinitions = {
  'ayahs': 'ayah',
  'variants': 'variant',
  'variant_readings': 'variant_reading',
  'qaris': 'qari',
  'riwayat': 'riwayah',
  'turuq': 'tariq',
  'transmission_associations': 'transmission_association',
  'rules': 'rule',
  'variant_rules': 'variant_rule',
  'references': 'reference',
  'meaning_insights': 'meaning_insight',
  'scholarly_claims': 'scholarly_claim',
  'claim_references': 'claim_reference',
};

const Map<String, Map<String, String>> _foreignKeys = {
  'variants': {'ayah_id': 'ayahs'},
  'variant_readings': {'variant_id': 'variants'},
  'riwayat': {'qari_id': 'qaris'},
  'turuq': {'riwayah_id': 'riwayat'},
  'transmission_associations': {
    'variant_reading_id': 'variant_readings',
    'tariq_id': 'turuq',
  },
  'variant_rules': {'variant_id': 'variants', 'rule_id': 'rules'},
  'meaning_insights': {'variant_id': 'variants'},
  'scholarly_claims': {
    'variant_id': 'variants',
    'variant_reading_id': 'variant_readings',
    'transmission_association_id': 'transmission_associations',
    'meaning_insight_id': 'meaning_insights',
    'rule_id': 'rules',
  },
  'claim_references': {
    'claim_id': 'scholarly_claims',
    'reference_id': 'references',
  },
};

const Map<String, List<String>> _compositeKeys = {
  'variant_rules': ['variant_id', 'rule_id'],
  'claim_references': ['claim_id', 'reference_id'],
};

const Map<String, List<String>> _naturalUniqueKeys = {
  'ayahs': ['surah_number', 'ayah_number'],
  'variants': ['variant_code'],
  'qaris': ['canonical_order'],
};

class DatasetPackage {
  const DatasetPackage({
    required this.manifest,
    required this.records,
  });

  final Map<String, dynamic> manifest;
  final Map<String, List<Map<String, dynamic>>> records;

  String get datasetId => manifest['dataset_id'] as String;
  String get version => manifest['version'] as String;
}

class DatasetPackageValidationException implements Exception {
  DatasetPackageValidationException(this.errors);

  final List<String> errors;

  @override
  String toString() => errors.join('\n');
}

/// Reads and structurally validates a local dataset package.
///
/// The JSON Schemas bundled with the app are checked against the canonical
/// repository schemas in CI. This reader never determines scholarly validity.
class DatasetPackageReader {
  DatasetPackageReader({
    required Map<String, dynamic> manifestSchema,
    required Map<String, dynamic> entitiesSchema,
  })  : _manifestValidator = JsonSchema.create(
          manifestSchema,
          schemaVersion: SchemaVersion.draft2020_12,
        ),
        _entityValidators = {
          for (final entry
              in (entitiesSchema[r'$defs'] as Map<String, dynamic>).entries)
            entry.key: JsonSchema.create(
              entry.value as Map<String, dynamic>,
              schemaVersion: SchemaVersion.draft2020_12,
            ),
        };

  final JsonSchema _manifestValidator;
  final Map<String, JsonSchema> _entityValidators;

  static Future<DatasetPackageReader> fromAssets({
    AssetBundle? bundle,
  }) async {
    final assets = bundle ?? rootBundle;
    final manifestSchema = jsonDecode(
      await assets.loadString('assets/dataset_schemas/manifest.schema.json'),
    ) as Map<String, dynamic>;
    final entitiesSchema = jsonDecode(
      await assets.loadString('assets/dataset_schemas/entities.schema.json'),
    ) as Map<String, dynamic>;
    return DatasetPackageReader(
      manifestSchema: manifestSchema,
      entitiesSchema: entitiesSchema,
    );
  }

  Future<DatasetPackage> readAndValidate(
    Directory packageDirectory, {
    Map<String, Set<String>> existingIds = const {},
    Set<String> availableDependencies = const {},
  }) async {
    final errors = <String>[];
    final manifestFile = File('${packageDirectory.path}/manifest.json');
    late final dynamic decodedManifest;

    try {
      decodedManifest = jsonDecode(await manifestFile.readAsString(encoding: utf8));
    } on Object catch (error) {
      throw DatasetPackageValidationException([
        'manifest.json: unable to read valid UTF-8 JSON ($error)',
      ]);
    }

    if (decodedManifest is! Map<String, dynamic>) {
      throw DatasetPackageValidationException([
        'manifest.json: expected a JSON object',
      ]);
    }

    final manifest = decodedManifest;
    final manifestResult = _manifestValidator.validate(manifest);
    if (!manifestResult.isValid) {
      errors.addAll(
        manifestResult.errors.map((error) => 'manifest: $error'),
      );
      throw DatasetPackageValidationException(errors);
    }

    for (final dependency in (manifest['dependencies'] as List).cast<String>()) {
      if (!availableDependencies.contains(dependency)) {
        errors.add('manifest.dependencies: unsatisfied dependency "$dependency"');
      }
    }

    final includedEntities =
        (manifest['included_entities'] as List).cast<String>();
    final recordCounts = manifest['record_counts'] as Map<String, dynamic>;
    final recordsByEntity = <String, List<Map<String, dynamic>>>{};
    final idsByEntity = <String, Set<String>>{};

    for (final entity in includedEntities) {
      final definitionName = _entityDefinitions[entity];
      final validator = definitionName == null
          ? null
          : _entityValidators[definitionName];
      if (validator == null) {
        errors.add('entities.schema.json: missing definition for "$entity"');
        continue;
      }

      final file = File('${packageDirectory.path}/$entity.json');
      dynamic decodedRecords;
      try {
        decodedRecords = jsonDecode(await file.readAsString(encoding: utf8));
      } on Object catch (error) {
        errors.add('$entity.json: unable to read valid UTF-8 JSON ($error)');
        continue;
      }

      if (decodedRecords is! List) {
        errors.add('$entity.json: expected a JSON array');
        continue;
      }

      final expectedCount = recordCounts[entity];
      if (expectedCount != decodedRecords.length) {
        errors.add(
          'manifest.record_counts.$entity: expected $expectedCount, '
          'found ${decodedRecords.length}',
        );
      }

      final ids = <String>{};
      final composites = <String>{};
      final naturalKeys = <String>{};
      final validRecords = <Map<String, dynamic>>[];

      for (var index = 0; index < decodedRecords.length; index++) {
        final record = decodedRecords[index];
        final label = '$entity.json[$index]';
        final result = validator.validate(record);
        if (!result.isValid) {
          errors.addAll(result.errors.map((error) => '$label: $error'));
        }
        if (record is! Map<String, dynamic>) {
          continue;
        }

        validRecords.add(record);
        final id = record['id'];
        if (id is String && !ids.add(id)) {
          errors.add('$label.id: duplicate identifier "$id"');
        }

        final fields = _compositeKeys[entity];
        if (fields != null) {
          final key = jsonEncode(fields.map((field) => record[field]).toList());
          if (!composites.add(key)) {
            errors.add('$label: duplicate composite key $fields');
          }
        }

        final uniqueFields = _naturalUniqueKeys[entity];
        if (uniqueFields != null) {
          final key = jsonEncode(
            uniqueFields.map((field) => record[field]).toList(),
          );
          if (!naturalKeys.add(key)) {
            errors.add('$label: duplicate natural unique key $uniqueFields');
          }
        }
      }

      recordsByEntity[entity] = validRecords;
      idsByEntity[entity] = ids;
    }

    for (final entry in recordsByEntity.entries) {
      final foreignKeys = _foreignKeys[entry.key] ?? const {};
      for (var index = 0; index < entry.value.length; index++) {
        final record = entry.value[index];
        for (final relation in foreignKeys.entries) {
          final targetId = record[relation.key];
          if (targetId == null) continue;
          if (targetId is! String) continue;

          final packageIds = idsByEntity[relation.value] ?? const <String>{};
          final persistedIds =
              existingIds[relation.value] ?? const <String>{};
          if (!packageIds.contains(targetId) &&
              !persistedIds.contains(targetId)) {
            errors.add(
              '${entry.key}.json[$index].${relation.key}: unresolved '
              '${relation.value} id "$targetId"',
            );
          }
        }
      }
    }

    if (errors.isNotEmpty) {
      throw DatasetPackageValidationException(errors);
    }

    return DatasetPackage(
      manifest: Map<String, dynamic>.unmodifiable(manifest),
      records: Map<String, List<Map<String, dynamic>>>.unmodifiable({
        for (final entry in recordsByEntity.entries)
          entry.key: List<Map<String, dynamic>>.unmodifiable(entry.value),
      }),
    );
  }
}
