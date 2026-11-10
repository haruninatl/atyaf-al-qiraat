import 'dart:math';

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'dataset_database_preflight.dart';
import 'dataset_package_reader.dart';

/// One tracked attempt for a package release.
///
/// The attempt row is created before preflight and is never reused for retries.
class DatasetImportSession {
  const DatasetImportSession({
    required this.importId,
    required this.releaseId,
    required this.manifest,
    this.package,
  });

  final String importId;
  final String releaseId;
  final Map<String, dynamic> manifest;
  final DatasetPackage? package;
}

class DatasetImportPreparation {
  const DatasetImportPreparation({
    required this.session,
    required this.preflight,
  });

  final DatasetImportSession session;
  final DatasetPreflightResult preflight;

  bool get canProceed => preflight.canImport;
}

/// Coordinates release identity, attempt tracking, authorization, and
/// durable diagnostics. Production record writes belong to the transactional
/// writer and are deliberately not implemented here.
class DatasetImportCoordinator {
  DatasetImportCoordinator({
    required this.database,
    required this.preflight,
    DateTime Function()? clock,
    String Function()? idGenerator,
  })  : _clock = clock ?? DateTime.now,
        _idGenerator = idGenerator ?? _newId;

  final AppDatabase database;
  final DatasetDatabasePreflight preflight;
  final DateTime Function() _clock;
  final String Function() _idGenerator;

  static String _newId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }

  /// Creates/resolves the immutable release identity and starts a new attempt.
  ///
  /// Existing release metadata is never overwritten. A retry always receives
  /// a new import-attempt ID.
  Future<DatasetImportSession> startAttempt(DatasetPackage package) =>
      _startAttempt(manifest: package.manifest, package: package);

  /// Starts tracking after the manifest is readable but before entity
  /// structural validation. This lets validation failures be audited.
  Future<DatasetImportSession> startAttemptFromManifest(
    Map<String, dynamic> manifest,
  ) =>
      _startAttempt(manifest: manifest);

  Future<DatasetImportSession> _startAttempt({
    required Map<String, dynamic> manifest,
    DatasetPackage? package,
  }) async {
    final datasetId = manifest['dataset_id'];
    final version = manifest['version'];
    final schemaVersion = manifest['schema_version'];
    final createdAt = manifest['created_at'];
    if (datasetId is! String ||
        datasetId.isEmpty ||
        version is! String ||
        version.isEmpty ||
        schemaVersion is! int ||
        createdAt is! String ||
        createdAt.isEmpty) {
      throw ArgumentError(
        'A readable manifest with dataset_id, version, schema_version, '
        'and created_at is required to create an import attempt.',
      );
    }

    final now = _clock().toUtc().toIso8601String();
    final releaseId = DatasetDatabasePreflight.releaseIdFor(
      datasetId,
      version,
    );

    await database.customStatement(
      'INSERT OR IGNORE INTO dataset_releases '
      '(id, version, description, created_at, schema_version, status) '
      'VALUES (?, ?, ?, ?, ?, ?)',
      [
        releaseId,
        version,
        manifest['description'] is String ? manifest['description'] : null,
        createdAt,
        schemaVersion,
        'active',
      ],
    );
    await database.customStatement(
      "UPDATE dataset_releases SET status = 'active' "
      "WHERE id = ? AND status != 'succeeded'",
      [releaseId],
    );

    final importId = _idGenerator();
    await database.customStatement(
      'INSERT INTO dataset_imports '
      '(id, dataset_release_id, started_at, status, records_processed, '
      'records_inserted, records_updated, records_rejected, error_count) '
      'VALUES (?, ?, ?, ?, 0, 0, 0, 0, 0)',
      [importId, releaseId, now, 'active'],
    );

    return DatasetImportSession(
      importId: importId,
      releaseId: releaseId,
      manifest: Map<String, dynamic>.unmodifiable(manifest),
      package: package,
    );
  }

  /// Applies the explicit authorization gate and read-only database preflight.
  ///
  /// Any blocking diagnostics are durably recorded and the attempt is marked
  /// failed. A successful result remains active for the transactional writer.
  Future<DatasetImportPreparation> prepare({
    required DatasetImportSession session,
    DatasetPackage? package,
    ScholarlyAuthorizationAssertion? authorization,
  }) async {
    final validatedPackage = session.package ?? package;
    if (validatedPackage == null) {
      throw ArgumentError(
        'A structurally validated DatasetPackage is required for preflight.',
      );
    }
    if (validatedPackage.datasetId != session.manifest['dataset_id'] ||
        validatedPackage.version != session.manifest['version']) {
      throw ArgumentError(
        'The validated package identity does not match the tracked manifest.',
      );
    }
    final dependencies = await preflight.loadAvailableDependencyReferences();
    final result = await preflight.analyze(
      validatedPackage,
      authorization: authorization,
      availableDependencyReferences: dependencies,
    );

    final processed = result.records.length;
    final rejected = result.records
        .where((record) => record.disposition == ExistingRecordDisposition.conflict)
        .length;

    if (!result.canImport) {
      await _persistDiagnostics(
        session: session,
        messages: result.errors,
        processed: processed,
        rejected: rejected,
      );
      await _finishAttempt(
        session.importId,
        status: 'failed',
        completedAt: _clock().toUtc().toIso8601String(),
      );
    } else {
      await database.customStatement(
        'UPDATE dataset_imports SET records_processed = ?, '
        'records_rejected = ? WHERE id = ? AND status = ?',
        [processed, rejected, session.importId, 'active'],
      );
    }

    return DatasetImportPreparation(session: session, preflight: result);
  }

  /// Records success only after the transactional writer has committed all
  /// production records. The writer must call this method after its transaction
  /// completes successfully; never call it from inside that transaction.
  ///
  /// Audit completion is deliberately a separate transaction. If it fails,
  /// the caller must surface the audit failure: production data may already
  /// have committed, but the attempt must not be reported as successfully
  /// audited.
  Future<void> recordCommittedImport({
    required DatasetImportPreparation preparation,
    required int recordsInserted,
    required int recordsUpdated,
  }) async {
    if (!preparation.canProceed) {
      throw StateError('A blocked import preparation cannot be completed.');
    }
    if (recordsInserted < 0 ||
        recordsUpdated < 0 ||
        recordsInserted + recordsUpdated > preparation.preflight.records.length) {
      throw ArgumentError('Committed counters are inconsistent with preflight.');
    }

    final session = preparation.session;
    final completedAt = _clock().toUtc().toIso8601String();
    await database.transaction(() async {
      await database.customStatement(
        "UPDATE dataset_imports SET status = 'succeeded', completed_at = ?, "
        'records_processed = ?, records_inserted = ?, records_updated = ?, '
        'records_rejected = 0 WHERE id = ? AND status = ?',
        [
          completedAt,
          preparation.preflight.records.length,
          recordsInserted,
          recordsUpdated,
          session.importId,
          'active',
        ],
      );
      final changedRows = await database.customSelect(
        'SELECT changes() AS changed',
      ).getSingle();
      if (changedRows.read<int>('changed') != 1) {
        throw StateError(
          'Import attempt is not active; success cannot be recorded.',
        );
      }

      await database.customStatement(
        "UPDATE dataset_releases SET status = 'succeeded' "
        "WHERE id = ? AND status != 'succeeded'",
        [session.releaseId],
      );
      final releaseChangedRows = await database.customSelect(
        'SELECT changes() AS changed',
      ).getSingle();
      if (releaseChangedRows.read<int>('changed') != 1) {
        final rows = await database.customSelect(
          'SELECT status FROM dataset_releases WHERE id = ?',
          variables: [Variable.withString(session.releaseId)],
        ).get();
        if (rows.isEmpty || rows.single.read<String>('status') != 'succeeded') {
          throw StateError('Dataset release success status could not be recorded.');
        }
      }
    });
  }

  /// Persists an operational failure outside any production-data transaction.
  /// Package-level diagnostics intentionally have NULL record/entity fields.
  Future<void> recordFailure({
    required DatasetImportSession session,
    required String errorCode,
    required String errorMessage,
    String? recordId,
    String? entityType,
    int recordsProcessed = 0,
    int recordsRejected = 0,
  }) async {
    await _persistDiagnostics(
      session: session,
      messages: ['$errorCode: $errorMessage'],
      processed: recordsProcessed,
      rejected: recordsRejected,
      recordId: recordId,
      entityType: entityType,
      errorCode: errorCode,
    );
    await _finishAttempt(
      session.importId,
      status: 'failed',
      completedAt: _clock().toUtc().toIso8601String(),
    );
  }

  /// Marks abandoned active attempts interrupted. It never resumes an attempt.
  Future<int> recoverInterruptedImports() async {
    final now = _clock().toUtc().toIso8601String();
    final active = await database.customSelect(
      "SELECT id, dataset_release_id FROM dataset_imports "
      "WHERE status = 'active' AND completed_at IS NULL",
    ).get();

    if (active.isEmpty) return 0;

    await database.transaction(() async {
      await database.customStatement(
        "UPDATE dataset_imports SET status = 'interrupted', completed_at = ? "
        "WHERE status = 'active' AND completed_at IS NULL",
        [now],
      );
      for (final row in active) {
        await database.customStatement(
          "UPDATE dataset_releases SET status = 'interrupted' "
          "WHERE id = ? AND status = 'active'",
          [row.read<String>('dataset_release_id')],
        );
      }
    });

    return active.length;
  }

  Future<void> _persistDiagnostics({
    required DatasetImportSession session,
    required List<String> messages,
    required int processed,
    required int rejected,
    String? recordId,
    String? entityType,
    String? errorCode,
  }) async {
    final now = _clock().toUtc().toIso8601String();
    var persisted = 0;
    for (final message in messages) {
      final code = errorCode ?? _codeFromMessage(message);
      final location = recordId == null && entityType == null
          ? _locationFromPreflightMessage(message)
          : null;
      await database.customStatement(
        'INSERT INTO import_errors '
        '(id, import_id, record_id, entity_type, error_code, error_message, created_at) '
        'VALUES (?, ?, ?, ?, ?, ?, ?)',
        [
          _idGenerator(),
          session.importId,
          recordId ?? location?.recordId,
          entityType ?? location?.entityType,
          code,
          message,
          now,
        ],
      );
      persisted++;
    }

    await database.customStatement(
      'UPDATE dataset_imports SET records_processed = ?, records_rejected = ?, '
      'error_count = error_count + ? WHERE id = ?',
      [processed, rejected, persisted, session.importId],
    );
  }

  Future<void> _finishAttempt(
    String importId, {
    required String status,
    required String completedAt,
  }) async {
    await database.customStatement(
      'UPDATE dataset_imports SET status = ?, completed_at = ? WHERE id = ?',
      [status, completedAt, importId],
    );
    final rows = await database.customSelect(
      'SELECT dataset_release_id FROM dataset_imports WHERE id = ?',
      variables: [Variable.withString(importId)],
    ).get();
    if (rows.isNotEmpty) {
      await database.customStatement(
        'UPDATE dataset_releases SET status = ? '
        'WHERE id = ? AND status != ?',
        [status, rows.single.read<String>('dataset_release_id'), 'succeeded'],
      );
    }
  }

  ({String? recordId, String? entityType}) _locationFromPreflightMessage(
    String message,
  ) {
    const prefix = 'RECORD_CONTENT_CONFLICT: ';
    if (!message.startsWith(prefix)) {
      return (recordId: null, entityType: null);
    }

    final details = message.substring(prefix.length).split(' ');
    if (details.length < 2 || details[0].isEmpty) {
      return (recordId: null, entityType: null);
    }

    final entity = details[0];
    final key = details[1];
    if (key.startsWith('id=') && key.length > 3) {
      return (recordId: key.substring(3), entityType: entity);
    }
    return (recordId: null, entityType: entity);
  }

  String _codeFromMessage(String message) {
    final separator = message.indexOf(':');
    return separator > 0 ? message.substring(0, separator) : 'IMPORT_ERROR';
  }
}
