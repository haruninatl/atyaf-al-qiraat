# Dataset Import Engine Design v1.0

**Status:** Approved for implementation after Copilot review and required clarifications  
**Scope:** A Flutter-side import coordinator that applies structurally validated dataset packages to the local Drift/SQLite database and records each attempt using the approved import-tracking tables.  
**Authority:** Domain Model v1.0, Architecture v1.0, Database Schema Specification v1.0, approved clarifications 18–25, and Dataset Import Tracking and Transaction Strategy v1.0 remain governing documents.

This proposal does not authorize implementation until review is complete. It introduces no domain entities, database tables, columns, enums, or changes to the approved scholarly model.

---

## 1. Purpose

The Dataset Import Engine connects three existing capabilities:

1. The Flutter-independent JSON package contract and Python structural validator.
2. The approved local Drift/SQLite domain schema.
3. The approved `dataset_releases`, `dataset_imports`, and `import_errors` audit tables.

It must provide a controlled, repeatable way to import approved application datasets while preserving package-level atomicity, stable identifiers, relationship integrity, and durable failure records.

The engine is infrastructure only. It does not research, extract, author, authenticate, or interpret Qirāʾāt material.

## 2. Non-goals

The engine must not:

- determine whether a reading, attribution, ṭarīq, claim, or interpretation is authentic;
- infer scholarly approval from structural validity, manifest metadata, or successful import;
- create or modify scholarly content;
- generate IDs for scholarly records;
- silently overwrite existing records;
- perform research extraction or dataset authoring;
- change the Variant-centered domain model;
- add tables, columns, enums, staging tables, or per-record hashes;
- make the mobile application dependent on network access;
- import arbitrary files outside the defined package contract.

## 3. Proposed component boundary

Keep the existing Python validator independent of Flutter and SQLite. The mobile import engine should be implemented in the data layer and depend on:

- the existing `AppDatabase` Drift database;
- the package contract and equivalent structural validation guarantees;
- a package reader that reads a selected local package directory;
- an import coordinator that manages validation, authorization, tracking, transaction, and reporting.

The import engine must not place scholarly mapping or validation logic in UI widgets.

Proposed conceptual flow:

```text
Local Package
    |
    v
Package Reader
    |
    v
Structural + Relationship Validation
    |
    v
Explicit Scholarly Import Authorization
    |
    v
Release / Import Tracking
    |
    v
Preflight Conflict Analysis
    |
    v
Single SQLite Production Transaction
    |
    +---- success ----> Final Counters / Completed Import
    |
    +---- failure ----> Rollback, then Durable Error Logging
```

The Python CLI remains useful for independent package validation and CI. The mobile importer must not shell out to Python or require Python to be installed on Android.

## 4. Package input and validation

The engine accepts a local package directory containing:

- `manifest.json`;
- one JSON array file for every entity listed in `included_entities`;
- no requirement that unlisted entity files be present or imported.

The package reader must:

1. Read UTF-8 JSON without altering Arabic text, tashkīl, or orthography.
2. Reject unreadable files, malformed JSON, non-array entity files, and missing required package files.
3. Apply the same manifest and entity structural contract as the existing JSON Schema definitions.
4. Check manifest record counts.
5. Check duplicate stable IDs and composite keys.
6. Resolve relationships against the package plus the current database state.
7. Check declared dependencies against releases available in the local database.
8. Complete all validation and preflight analysis before production writes begin.

The Flutter implementation must have tests demonstrating parity with the Python validator for the contract rules it implements. Prefer sharing generated or declarative contract definitions if practical, but do not introduce a runtime dependency on Python or an unreviewed cross-platform schema framework.

A package that fails validation must not begin a production-data transaction.

## 5. Scholarly authorization boundary

Structural validity is not scholarly approval.

The import coordinator must require an explicit authorization signal supplied by a trusted external scholarly authorization process before it imports scholarly application records. Version 1 does not wait for an in-app scholarly-review workflow. The importer only verifies that the external authorization signal is present and matches the package release identity; it does not create authorization or judge scholarly validity. The signal must be supplied separately from the package manifest and must not be inferred from:

- `approval_status`;
- `approved_at`;
- a successful validator result;
- `dataset_releases.status`;
- a previous successful import.

The current repository does not define the external authorization provider. Version 1 therefore exposes a narrow input boundary for an externally issued authorization assertion, bound to the exact `dataset_id` and `version`. The importing application does not treat a manifest field, successful validation, or previous import as that assertion.

The operational status of a release remains separate from its scholarly approval status. No automatic mapping is permitted.

## 6. Release identity and manifest mapping

The current manifest contains `dataset_id` and `version`, but no dedicated release ID. The approved database has a stable `dataset_releases.id` and a separate `version` field.

**Approved release identity:** derive a deterministic release key from the exact pair `dataset_id` + `version`, using an unambiguous encoding. This allows repeat imports to resolve the same release row without adding a schema field. If the same identity is presented with differing release metadata, reject it as a release conflict; never silently overwrite metadata.

Proposed mapping:

| Database field | Source / rule |
|---|---|
| `dataset_releases.id` | Deterministic release key derived from manifest `dataset_id` and `version`, subject to review |
| `version` | Manifest `version` |
| `description` | Manifest `description`, if present |
| `created_at` | Manifest `created_at` |
| `approved_at` | Populate only from a trusted scholarly authorization decision, not merely from manifest text |
| `checksum` | Leave NULL unless a separately defined package-level checksum is supplied and verified |
| `schema_version` | Manifest `schema_version` |
| `status` | Local operational status only; never copy `approval_status` |

The manifest's optional `checksums` object describes package-file hashes. It must not be copied into the scalar database `checksum` field or treated as a package-level checksum. File-checksum verification is a separate package-integrity check and must be implemented only according to the existing contract.

The release row should be inserted once and resolved on later attempts. Existing release metadata must not be silently overwritten by a package reusing the same release identity with differing metadata. Version 1 always treats this as a release conflict.

## 7. Entity dependency order

The importer must use an explicit dependency order rather than trusting the order of `included_entities` or the order of JSON arrays.

Proposed insertion order:

1. `ayahs`
2. `qaris`
3. `rules`
4. `references`
5. `variants`
6. `variant_readings`
7. `riwayat`
8. `turuq`
9. `transmission_associations`
10. `variant_rules`
11. `meaning_insights`
12. `scholarly_claims`
13. `claim_references`

Only included entity types are processed. This order follows the existing foreign-key graph:

- Variant → Ayah
- VariantReading → Variant
- Riwayah → Qari
- Tariq → Riwayah
- TransmissionAssociation → VariantReading + Tariq
- VariantRule → Variant + Rule
- MeaningInsight → Variant
- ScholarlyClaim → exactly one approved subject entity
- ClaimReference → ScholarlyClaim + Reference

Copilot should verify the order against the approved schema and current Drift foreign keys.

## 8. Stable-ID and conflict policy

For every record with a stable `id`:

- **Insert:** ID is absent; insert the record.
- **No-op:** ID exists and every persisted field is identical; do not write or count as inserted/updated.
- **Conflict/reject:** ID exists with differing content; reject the package. Version 1 has no update authorization or update workflow.

For composite-key records without an `id`:

- `variant_rules`: compare by (`variant_id`, `rule_id`).
- `claim_references`: compare by (`claim_id`, `reference_id`).
- Existing identical rows are no-ops.
- Differing citation detail or quotation content for an existing composite key is a conflict. Version 1 has no update authorization or update workflow.

No upsert that overwrites differing content by default is permitted.

Equality must compare normalized database field values, not JSON object key order. Missing nullable JSON fields and explicit JSON null must resolve consistently to SQL NULL. Required fields must be present. Do not normalize or rewrite Arabic source text.

Version 1 never updates differing existing content. A future update policy requires a separate design and review.

## 9. SQLite field mapping

The importer must use explicit, reviewed entity-to-Drift mappings. JSON snake_case fields map to their corresponding Drift columns; no reflection-based guesswork or generic content table is allowed.

Examples:

- `ayahs.arabic_text` → `Ayahs.arabicText`
- `variants.ayah_id` → `Variants.ayahId`
- `variant_readings.reading_text_ar` → `VariantReadings.readingTextAr`
- `transmission_associations.variant_reading_id` → `TransmissionAssociations.variantReadingId`
- `scholarly_claims.variant_id` and the other four subject columns map individually; preserve the exactly-one-subject database constraint.
- `references` maps to the Drift `References` table whose SQL table name is `references`.

The mapping must preserve all approved columns, optional NULL values, composite primary keys, and original Arabic content. It must not add derived search text or normalization in this import phase unless that field is already explicitly part of the approved package/database contract.

## 10. Transaction and audit lifecycle

The import attempt must be recorded before production writes:

1. Resolve or create the release row.
2. Insert a new `dataset_imports` row with a new attempt ID, start timestamp, active status, and zero-default counters.
3. Validate and preflight the package.
4. On validation failure, write diagnostics to `import_errors`, set terminal failure status and completion time, and update counters. No production transaction is started.
5. On success, start one SQLite transaction for all production records in the package.
6. Apply records in dependency order, checking every insert/update/no-op decision.
7. Recheck required relationships and constraints within the transaction.
8. Commit the complete package or roll back the entire package.
9. After successful commit, update the import row with terminal success status, completion timestamp, and final counters.
10. On transaction failure, roll back first, then persist errors and terminal failure metadata outside the rolled-back production transaction.

Import history must survive production rollback. A failure to persist audit metadata must be surfaced distinctly; it must not be reported as a cleanly recorded failure.

Package-level atomicity is mandatory. Do not commit entity-by-entity or chunk-by-chunk.

## 11. Counter semantics

Use the approved definitions:

- `records_processed`: records examined in the attempt.
- `records_inserted`: new records committed.
- `records_updated`: existing records changed and committed.
- `records_rejected`: records rejected by validation or conflict checks.
- `error_count`: number of persisted diagnostic rows, including package-level diagnostics.

A no-op is processed but is neither inserted nor updated.

If the production transaction rolls back, inserted and updated counts must be zero because no changes were committed. Processed/rejected/error counts may still describe the failed attempt.

Each persisted diagnostic increments `error_count` exactly once. Package-level errors may have NULL `record_id` and NULL `entity_type`.

## 12. Interrupted-import recovery

At application startup, detect imports still in the active/in-progress status with no completion timestamp. Mark those attempts interrupted using an existing status string; do not add a schema field or status enum.

Do not resume the previous transaction or attempt. The user or import coordinator must initiate a new attempt after the package is revalidated. Preserve the interrupted attempt and its history.

The exact operational status strings and recovery timing should be consistent with the import tracking design and reviewed before implementation.

## 13. Dependency and modular package handling

A package may refer to records in previously imported releases.

The engine must:

- resolve dependency IDs against locally registered and successfully imported releases;
- validate foreign-key references against both the incoming package and the current database;
- reject unresolved dependencies before production writes;
- never infer that a dependency is available merely because its release row exists if the release has not completed successfully;
- avoid importing a dependency package implicitly unless a separate reviewed workflow explicitly supports it.

A modular package may include only a subset of entity types. Its relationships must still resolve against the combined package and database state.

## 14. Test strategy

Use synthetic test fixtures only. No authentic or unverified scholarly dataset is to be created for tests.

Required test groups:

### Package and contract tests
- valid full and modular packages;
- malformed/missing manifest and entity files;
- invalid JSON and invalid record shapes;
- manifest count mismatch;
- duplicate stable IDs and composite keys;
- relationship resolution against package and existing database;
- dependency resolution and unavailable/failed dependencies;
- Arabic text and tashkīl preservation.

### Conflict/idempotency tests
- new record insert;
- identical existing record no-op;
- differing existing ID rejected by default;
- authorized update only when a reviewed authorization path is provided;
- composite-key no-op and conflict behavior;
- package records independent of manifest entity ordering.

### Transaction/audit tests
- successful package commit and counters;
- failure after one or more tentative inserts rolls back every production record;
- error rows and failed import status survive rollback;
- package-level error with NULL record/entity;
- all counters reflect committed outcomes;
- interrupted import detection and marking;
- a repeated identical package creates no duplicate production rows.

### Scholarly boundary tests
- structural validity alone cannot authorize import;
- manifest `approval_status` and `approved_at` do not grant authorization;
- operational release status is not mapped from manifest approval status;
- no importer path changes verification or interpretation statuses.

## 15. Implementation sequence after review

Subject to Copilot approval:

1. **Contract parity and package reader:** establish Flutter-side package parsing and validation without database writes.
2. **Database preflight:** build existing-state/dependency/conflict analysis and explicit entity mappings.
3. **Import coordinator:** implement release resolution, import-attempt tracking, authorization gate, and error persistence.
4. **Transactional writer:** implement dependency-ordered writes with package-level atomicity.
5. **Recovery and counters:** implement interrupted-import detection and exact counter semantics.
6. **Integration tests:** synthetic full, modular, incremental, repeat, conflict, and rollback scenarios.
7. **CI:** extend Flutter CI to run all importer tests; retain the independent Python Dataset Validation workflow.

Each step must be independently tested. No scholarly package is to be imported as part of engine implementation.

## 16. Open decisions requiring Copilot review

Copilot resolved the implementation-blocking decisions as follows:

1. Release identity is deterministic from `dataset_id` + `version`; differing metadata for the same identity is a release conflict.
2. Scholarly authorization is an explicit external signal, separate from the manifest. The importer verifies its presence and release binding; it does not issue or judge authorization.
3. Release operational states are `active`, `succeeded`, `failed`, and `interrupted` as applicable to the existing lifecycle; import attempt states are `active`, `succeeded`, `failed`, and `interrupted`.
4. Version 1 has no update workflow. Same ID + same content is a no-op; same ID + different content is rejected. The same rule applies to composite-key records.
5. Checksums are package-integrity data only and never scholarly authorization.
6. Python and Flutter remain independent implementations of the same package contract, with parity tests and no runtime Python dependency.
7. The proposed dependency order is approved.
8. The current schema is sufficient; no schema or domain-model changes are authorized.

Interrupted imports are detected and marked `interrupted`; attempts are not resumed. Audit records must be persisted outside the production transaction so they survive rollback.

---

## 17. Approval gate

**Current status: Approved for implementation.**

Copilot review should identify:

- domain-model or scholarly-integrity conflicts;
- missing transaction or recovery cases;
- incorrect entity dependencies or Drift mappings;
- release identity, authorization, update-policy, or checksum ambiguities;
- any proposed schema changes, which must be separately justified and approved.

Implementation is authorized under the clarifications above. The approved Domain Model, Architecture, Database Schema Specification, and import-tracking design remain authoritative.
