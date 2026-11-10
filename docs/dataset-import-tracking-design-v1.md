# Dataset Import Tracking and Transaction Strategy v1.0

**Status:** Technical proposal — awaiting Copilot review  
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
| `description` | TEXT | Review required | Specification does not state whether optional |
| `created_at` | TEXT | NOT NULL | Release creation timestamp |
| `approved_at` | TEXT | Review required | May be absent before scholarly approval; confirm |
| `checksum` | TEXT | Review required | Optional in the approved clarification; package-level only |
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
| `records_processed` | INTEGER | Review required | Confirm initial value and counter semantics |
| `records_inserted` | INTEGER | Review required | Confirm initial value and counter semantics |
| `records_updated` | INTEGER | Review required | Confirm initial value and counter semantics |
| `records_rejected` | INTEGER | Review required | Confirm initial value and counter semantics |
| `error_count` | INTEGER | Review required | Confirm initial value and counter semantics |

Primary key: `id`. Foreign key: `dataset_release_id` → `dataset_releases.id`.

The five counters should normally begin at zero, but the approved specification does not explicitly state defaults or nullability. Confirm before encoding defaults or CHECK constraints.

### 2.3 `import_errors`

| Field | SQLite type | Proposed nullability | Notes |
|---|---|---|---|
| `id` | TEXT | NOT NULL, primary key | Stable error-row identifier |
| `import_id` | TEXT | NOT NULL, foreign key | References `dataset_imports.id` |
| `record_id` | TEXT | Review required | Some package-level errors may not identify a record |
| `entity_type` | TEXT | Review required | May be absent for package-level errors |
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

### 4.3 Process interruption

A process may terminate after the import row is created but before its terminal update. Such a row may remain in an in-progress state.

A recovery policy for identifying and reporting interrupted imports should be reviewed. Do not add a new status vocabulary or recovery table without approval.

## 5. Repeatability and stable identifiers

The approved requirements demand repeatable imports and stable identifiers, but do not define the exact conflict policy for an existing ID.

Conservative proposal for review:

- A record ID not present in the database may be inserted.
- An existing ID with identical persisted content may be treated as an idempotent no-op.
- An existing ID with different content must be treated as a conflict unless the release/update policy explicitly authorizes that update.
- A conflict must not silently overwrite an existing scholarly record.
- All changes in one package remain inside the same atomic transaction.

This avoids unintended duplication and silent scholarly-content replacement. Copilot should confirm whether this policy fits the intended release/update model.

No per-record hashes, entity checksums, extra tracking columns, staging tables, or new domain entities are proposed.

## 6. Approval boundary

Structural validation is not scholarly approval.

Before a package can modify production scholarly records, the import boundary must verify that the package/release has the required approved state according to the project's scholarly review process.

The validator must not grant approval, infer authenticity, or convert an arbitrary status string into approval. The exact mapping between manifest `approval_status` and database release `status` requires review.

## 7. Counter semantics requiring confirmation

Proposed meanings:

- `records_processed`: records examined during the import attempt.
- `records_inserted`: new records committed.
- `records_updated`: existing records changed and committed.
- `records_rejected`: records not accepted because of validation or import errors.
- `error_count`: diagnostic rows recorded for the import.

For a rolled-back transaction, inserted/updated production counts should represent committed changes, therefore remain zero after rollback. Processed/rejected/error counts may still describe the failed attempt.

Confirm whether package-level errors count toward `error_count` when they do not correspond to an individual record.

## 8. Copilot review questions

Please review only the technical details in this proposal; do not reopen the approved domain model, architecture, or schema structure.

1. Are the proposed nullability choices appropriate for release creation, active imports, and package-level errors?
2. Should the five import counters be NOT NULL with zero defaults?
3. Is package-level atomicity the correct interpretation of transactional import safety, with validation/error logging outside the production-data transaction?
4. Is the proposed stable-ID conflict policy safe for both full and incremental releases?
5. What is the appropriate release identity/version uniqueness rule, if any, without inventing a global uniqueness assumption?
6. How should manifest approval status map to the database release status while keeping scholarly approval external to structural validation?
7. Is a recovery policy for interrupted in-progress imports needed in v1.0, and can it be implemented without adding schema fields or statuses?

## 9. Implementation gate

Do not implement the three tables or importer until the review questions affecting schema constraints and import semantics are resolved.

Once approved, implementation should be limited to:

- Three Drift table definitions matching the approved schema.
- Registration and migration from the current database schema version.
- Foreign-key/index and migration tests.
- Import lifecycle/transaction tests using synthetic data only.

No scholarly dataset population is part of this work.
