# Dataset Import Tracking and Transaction Strategy v1.0

**Status:** Copilot reviewed — approved with required clarifications incorporated  
**Scope:** Implementation details for the approved `dataset_releases`, `dataset_imports`, and `import_errors` tables in Database Schema Specification v1.0, Section 7.  
**Authority:** The approved Domain Model, Architecture v1.0, Database Schema Specification v1.0, and its approved clarifications remain unchanged.

This proposal does not authorize database implementation. It identifies a conservative mapping of the approved fields and the transaction behavior needed to satisfy the approved import requirements.

---

## 1. Scope and invariants

The implementation must:

- Preserve all three tables and their approved purposes.
- Add no domain entities and no scholarly-data fields.
- Keep the dataset validator independent of Flutter.
- Keep structural validation distinct from scholarly approval.
- Support full, incremental, and modular package imports.
- Prevent a failed import from leaving partially applied production records.
- Preserve an import's failure report even when its data transaction is rolled back.
- Support repeatable imports without unintended duplication.

The import-tracking tables are technical infrastructure. They do not replace or redefine Variant or any other domain entity.

## 2. Approved field mapping

The following field names and types are taken from Database Schema Specification v1.0, Section 7. No additional columns are proposed.

### 2.1 `dataset_releases`

| Field | SQLite type | Proposed nullability | Notes |
|---|---|---|---|
| `id` | TEXT | NOT NULL, primary key | Stable release identifier |
| `version` | TEXT | NOT NULL | Release version as supplied by the dataset |
| `description` | TEXT | NULL allowed | Optional release description |
| `created_at` | TEXT | NOT NULL | Release creation timestamp |
| `approved_at` | TEXT | NULL allowed | Remains NULL until scholarly approval is recorded |
| `checksum` | TEXT | NULL allowed | Optional package-level checksum; no per-record hashes required |
| `schema_version` | INTEGER | NOT NULL | Dataset schema compatibility version |
| `status` | TEXT | NOT NULL | Preserve as text; do not invent a closed enum |

Primary key: `id`.

No uniqueness constraint on `version` is proposed because the specification does not define its scope (global, per dataset, or per source).

### 2.2 `dataset_imports`

| Field | SQLite type | Proposed nullability | Notes |
|---|---|---|---|
| `id` | TEXT | NOT NULL, primary key | Stable import-operation identifier |
| `dataset_release_id` | TEXT | NOT NULL, foreign key | References `dataset_releases.id` |
| `started_at` | TEXT | NOT NULL | Set when the operation is recorded |
| `completed_at` | TEXT | NULL until terminal state | An active import has not completed |
| `status` | TEXT | NOT NULL | Preserve as text; do not invent a closed enum |
| `records_processed` | INTEGER | NOT NULL DEFAULT 0 | Number of records examined during this attempt |
| `records_inserted` | INTEGER | NOT NULL DEFAULT 0 | Number of new records committed |
| `records_updated` | INTEGER | NOT NULL DEFAULT 0 | Number of existing records changed and committed |
| `records_rejected` | INTEGER | NOT NULL DEFAULT 0 | Number of records not accepted |
| `error_count` | INTEGER | NOT NULL DEFAULT 0 | Number of diagnostics recorded, including package-level errors |

Primary key: `id`. Foreign key: `dataset_release_id` → `dataset_releases.id`.

The five counters should normally begin at zero, but the approved specification does not explicitly state defaults or nullability. Confirm before encoding defaults or CHECK constraints.

### 2.3 `import_errors`

| Field | SQLite type | Proposed nullability | Notes |
|---|---|---|---|
| `id` | TEXT | NOT NULL, primary key | Stable error-row identifier |
| `import_id` | TEXT | NOT NULL, foreign key | References `dataset_imports.id` |
| `record_id` | TEXT | NULL allowed | Package-level errors do not identify an individual record |
| `entity_type` | TEXT | NULL allowed | May be absent when an error is package-level rather than entity-specific |
| `error_code` | TEXT | NOT NULL | Machine-readable validation/import category |
| `error_message` | TEXT | NOT NULL | Human-readable diagnostic |
| `created_at` | TEXT | NOT NULL | Error-record timestamp |

Primary key: `id`. Foreign key: `import_id` → `dataset_imports.id`.

No uniqueness constraint on error rows is proposed; separate occurrences may require separate diagnostics.

## 3. Relationship and index proposal

Required relationships:

- One DatasetRelease may be associated with many DatasetImports.
- One DatasetImport may be associated with many ImportErrors.
- Every DatasetImport must reference an existing DatasetRelease.
- Every ImportError must reference an existing DatasetImport.

Add non-unique indexes on:

- `dataset_imports.dataset_release_id`
- `import_errors.import_id`

Do not add cascade deletion behavior without explicit review. Import history and its diagnostics should not disappear through an incidental parent deletion.

## 4. Transaction strategy

### 4.1 Operation lifecycle

1. Receive a package and its release metadata.
2. Create or resolve the `dataset_releases` row according to the approved release-identity policy.
3. Insert a `dataset_imports` row with a start timestamp and an in-progress status.
4. Validate the package structure, record identifiers, dependencies, and relationships before production writes.
5. If validation fails, do not begin production writes. Persist the validation diagnostics in `import_errors`, update the import counters/status/completion timestamp, and finish the operation as failed.
6. If validation succeeds, begin one database transaction for the production dataset changes.
7. Apply all package changes inside that transaction.
8. Commit only after all required records and relationships have been applied successfully.
9. After commit, update the import record with terminal status, completion timestamp, and final counters.

### 4.2 Failure during production writes

If any production write or integrity check fails:

1. Roll back the entire production-data transaction.
2. After rollback, persist the collected diagnostics in `import_errors`.
3. Update the existing `dataset_imports` row with failure status, completion timestamp, and final counters.
4. Do not leave a subset of the package committed as production data.

The import log is created before the production transaction. Failure metadata is written after rollback, so the rollback does not erase the audit record.

This proposal intentionally chooses package-level atomicity. Technical processing may be chunked in memory or during validation, but chunks must not be independently committed if doing so could leave a partially applied release.

### 4.3 Process interruption and recovery

A process may terminate after the import row is created but before its terminal update. Such a row may remain in the existing in-progress status. At application startup, the import coordinator should detect imports still marked active/incomplete and mark them as interrupted using the existing status model; it must not introduce a new status value or schema field. The interrupted operation is not resumed in place. It must be re-executed as a new import attempt after package validation. The previous attempt remains in the audit history.

## 5. Repeatability and stable identifiers

The import process distinguishes three record-level outcomes:

- **Insert:** an ID absent from the database is inserted.
- **Update:** an existing ID is updated only when the incoming package is an explicitly authorized update under the dataset release/update policy.
- **Reject:** duplicate IDs within a package are rejected by structural validation; an existing ID with differing content is rejected as a conflict unless an authorized update explicitly applies.

An existing ID with identical persisted content is an idempotent no-op and must not create a duplicate or be counted as an insert/update. The importer must never silently overwrite differing scholarly content. All permitted changes in one package remain inside the same atomic transaction.

No per-record hashes, entity checksums, extra tracking columns, staging tables, or new domain entities are proposed.

## 6. Approval boundary and status distinction

Structural validation is not scholarly approval. The manifest `approval_status` and `dataset_releases.status` represent separate concerns and must never be treated as synonyms or automatically mapped to one another.

- Manifest `approval_status` answers: **Has this dataset been scholarly reviewed and approved?** It is publisher-supplied scholarly workflow metadata. The JSON Schema requires a non-empty string but deliberately does not define a closed enum; validation must preserve it and must never infer, grant, or change approval.
- `dataset_releases.status` answers: **What is the operational state of this release in the local import system?** It is a required text field and must not be derived automatically from manifest approval metadata.

The import coordinator must receive an explicit, trusted approval decision from the project's scholarly review process before permitting production scholarly records to be imported. A structurally valid package, or an operationally registered release, is not thereby scholarly approved. The exact vocabulary for publisher approval metadata remains governed by the dataset review workflow, not invented by the database layer.

## 7. Counter and error semantics

All five counters are `NOT NULL DEFAULT 0` because zero is a meaningful initial value and NULL would introduce ambiguity:

- `records_processed`: records examined during the import attempt.
- `records_inserted`: new records committed.
- `records_updated`: existing records changed and committed.
- `records_rejected`: records not accepted because of validation or import errors.
- `error_count`: all diagnostic error rows recorded for the import.

For a rolled-back production transaction, `records_inserted` and `records_updated` represent committed changes and therefore remain zero. `records_processed`, `records_rejected`, and `error_count` may still describe the failed attempt.

Package-level errors (for example, invalid manifest, missing dependency package, incompatible schema version, or corrupt package structure) increment `error_count` even when they do not identify an individual record. Their `import_errors.record_id` is NULL; `entity_type` may also be NULL when no entity can be identified. Each persisted diagnostic contributes one to `error_count`.

## 8. Copilot review outcome

Copilot reviewed this design and returned **APPROVED WITH REQUIRED CLARIFICATIONS**. The mandatory clarifications have been incorporated:

1. All five import counters are NOT NULL with DEFAULT 0.
2. Package-level errors increment error_count and may have NULL record_id (and NULL entity_type when no entity can be identified).
3. Manifest scholarly approval status and database release operational status are separate concerns and are not automatically mapped.

The following recommended behaviors are also documented:

- Interrupted active imports are detected at startup and marked using the existing status model; they are re-executed as a new attempt.
- Stable-ID handling distinguishes insert, authorized update, idempotent no-op, and reject/conflict.

Copilot confirmed package-level atomicity, separation of production-data transactions from durable import logging, and pre-commit relationship validation. No new tables, fields, enums, or architectural changes were authorized.

## 9. Implementation gate

Do not implement the three tables or importer until the review questions affecting schema constraints and import semantics are resolved.

Following Copilot's approval and incorporation of the mandatory clarifications, implementation is authorized and should be limited to:

- Three Drift table definitions matching the approved schema.
- Registration and migration from the current database schema version.
- Foreign-key/index and migration tests.
- Import lifecycle/transaction tests using synthetic data only.

No scholarly dataset population is part of this work.
