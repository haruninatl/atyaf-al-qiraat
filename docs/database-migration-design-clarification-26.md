# أطياف القراءات
## Database Migration Design — Schema Clarification 26

**Status:** Proposed — for technical review  
**Target database version:** 6  
**Baseline:** Drift schema version 5  
**Depends on:** Formal Database Schema Clarification 26 and its approved migration-impact assessment

---

## 1. Purpose and boundary

This document defines the concrete migration design for adding the two approved scholarly-claim subjects, `ayah_id` and `qari_id`, and expanding the exactly-one-subject constraint from five to seven.

This is a migration design only. It does not authorize implementation, code generation, dataset-validator changes, or deployment.

The migration is limited to `scholarly_claims`. It does not change the identity or structure of `claim_references`, add tables, backfill scholarly claims, or alter the Variant-centered domain model.

## 2. Target schema

Increment `AppDatabase.schemaVersion` from 5 to 6.

Update the Drift `ScholarlyClaims` table definition to:

1. Add nullable `ayahId` mapped to SQL column `ayah_id`, referencing `Ayahs.id`.
2. Add nullable `qariId` mapped to SQL column `qari_id`, referencing `Qaris.id`.
3. Retain the five existing nullable subject foreign keys unchanged.
4. Expand the existing CHECK expression to require exactly one non-NULL value across all seven subject columns:
   - `variant_id`
   - `variant_reading_id`
   - `transmission_association_id`
   - `meaning_insight_id`
   - `rule_id`
   - `ayah_id`
   - `qari_id`
5. Retain the five existing subject indexes and add:
   - `idx_scholarly_claims_ayah_id`
   - `idx_scholarly_claims_qari_id`

The two new columns remain nullable so every existing v5 claim can be copied without inventing or changing its subject.

No new CHECK constraint for claim-category vocabulary is introduced by this table migration. The approved values `revelation_context`, `reciter_history`, and `tafsir_discussion` remain governed by the separately approved dataset/schema validation requirements; they do not require a new database table or column.

## 3. Migration mechanism

Use Drift's supported `Migrator.alterTable(TableMigration(...))` operation to rebuild the existing `scholarly_claims` table from the updated Dart table definition.

The v6 migration should declare the two added nullable columns explicitly through `TableMigration.newColumns`. No column transformer or backfill expression is required.

Conceptual migration call (illustrative; final identifiers must match the generated Drift API):

```dart
await migrator.alterTable(
  TableMigration(
    scholarlyClaims,
    newColumns: [
      scholarlyClaims.ayahId,
      scholarlyClaims.qariId,
    ],
  ),
);
```

Do not implement a hand-written temporary-table copy unless a verified limitation in the installed Drift version requires it. If that occurs, stop and document the limitation before changing migration strategy.

## 4. Foreign-key and transaction ordering

`claim_references.claim_id` references `scholarly_claims.id`. Rebuilding the parent table therefore requires deliberate foreign-key handling.

The v6 upgrade step must follow this order:

1. Before starting a transaction, execute `PRAGMA foreign_keys = OFF` on the migration connection.
2. Execute the table rebuild and its validation inside one Drift transaction.
3. Within that transaction, run `PRAGMA foreign_key_check` after the rebuild. If any rows are returned, fail the migration so the transaction rolls back.
4. In a `finally` path, restore `PRAGMA foreign_keys = ON`, including when the rebuild or validation throws.
5. Retain the existing `beforeOpen` hook that enables foreign-key enforcement for normal database use.

The implementation must not attempt to toggle `PRAGMA foreign_keys` after the transaction has started; SQLite ignores that change inside a transaction. The migration must be tested against the exact installed Drift version and Android SQLite runtime before acceptance.

This ordering follows Drift's documented guidance for complex table migrations and foreign-key handling:
- https://drift.simonbinder.eu/migrations/api/
- https://drift.simonbinder.eu/migrations/step_by_step/
- https://www.sqlite.org/foreignkeys.html

## 5. Existing data and dependent-table preservation

For every v5 row in `scholarly_claims`:

- Preserve `id`, `claim_type`, all five existing subject values, `claim_text_ar`, `claim_text_en`, `verification_status`, and `created_at`.
- Copy `ayah_id` as NULL.
- Copy `qari_id` as NULL.
- Preserve the existing exactly-one subject assignment without reclassification.

Preserve every `claim_references` row, including its composite key, reference ID, citation detail, and Arabic/English quotations. The migration must not drop, recreate, truncate, or rewrite this table's data.

No automatic subject backfill is permitted. In particular, do not infer an Ayah subject from a Variant's `ayah_id`, or infer a Qāriʾ subject from a transmission association.

## 6. Upgrade-path behavior

Keep all existing v1–v5 migration branches unchanged.

Add a single v6 branch guarded by `from < 6`. Because the existing upgrade callback applies historical steps in ascending order, a database upgrading from v4 must first receive the existing v5 import-tracking tables and then the v6 scholarly-claim rebuild.

Expected paths include:

- v5 → v6: perform only the new scholarly-claim migration.
- v4 → v6: perform the existing v5 migration, then the v6 migration.
- v1–v3 → v6: the historical upgrade steps create `scholarly_claims` from the current v6 table definition, so the v6 rebuild must be skipped for these source versions.
- Fresh database: `onCreate` creates the complete v6 schema through `createAll()`; it must not run the v6 upgrade rebuild.

Accordingly, run the table rebuild only when the source schema is v4 or v5 (`from >= 4 && from < 6`). Preserve the historical v1–v5 migration branches without rewriting or reordering them.

## 7. Required migration tests

Add migration tests using a persisted legacy database fixture created with the actual v5 schema. A fresh database created from the v6 Dart definitions is not a substitute.

### 7.1 v5 data-preservation fixture

Seed the v5 fixture with:
- One claim for each of the five existing subject types.
- Non-empty Arabic and English claim text where supported.
- Distinct verification statuses and timestamps.
- Multiple `claim_references` rows, including citation details and Arabic/English quotations.

After opening/upgrading to v6, assert exact preservation of all seeded values and relationships. Assert both new subject columns are NULL for every legacy claim.

### 7.2 Constraint and foreign-key tests

Verify:

- Each of the seven subject types can be inserted individually with its valid referenced record.
- A claim with no subject is rejected.
- A claim with two populated subjects is rejected, including Ayah/Qāriʾ combinations.
- A nonexistent Ayah or Qāriʾ ID is rejected.
- Existing five subject foreign keys remain enforced.
- All seven subject indexes exist.
- `claim_references` still references `scholarly_claims` and its existing rows remain intact.
- `PRAGMA foreign_key_check` returns no rows after migration.
- `PRAGMA foreign_keys` reports enforcement enabled after database opening completes.

### 7.3 Upgrade-chain and failure tests

Verify:

- v4 → v6 applies the existing v5 migration and then v6 successfully.
- A deliberately induced migration failure rolls back the v6 table rebuild without losing the original claims or claim-reference rows.
- After a failed attempt, reopening/retrying does not encounter a partially renamed or partially copied table.
- Fresh v6 database creation produces the same seven-subject schema and indexes without executing the upgrade path.

Use the repository's existing in-memory test conventions where suitable, but use a real file-backed fixture for upgrade and interruption/failure behavior where connection lifecycle and SQLite pragmas matter.

## 8. Implementation file scope

Once separately authorized, expected implementation changes are limited to:

- `mobile/lib/data/database/tables.dart`
  - Add the two nullable subject columns and indexes.
  - Expand the exactly-one CHECK expression to seven subjects.
- `mobile/lib/data/database/app_database.dart`
  - Increment schema version to 6.
  - Add the v6 migration branch and foreign-key/transaction handling.
- `mobile/lib/data/database/app_database.g.dart`
  - Regenerate through the repository's pinned Drift build tooling; do not hand-edit.
- `mobile/test/data/database/app_database_test.dart`
  - Add the v5 fixture, migration, preservation, constraint, upgrade-chain, and failure tests.
- Test fixture files required by those tests.

No dataset, JSON schema, Python validator, importer, UI, or domain-model changes are included in this migration implementation scope. Any separately required claim-category validator work must be tracked independently and must not be silently bundled into this database migration.

## 9. Acceptance criteria

The migration design is ready for implementation only when technical review confirms:

1. The installed Drift version supports the proposed `TableMigration` call and explicit `newColumns`.
2. The foreign-key/transaction sequence works on the Android SQLite runtime used by the app.
3. The dependent `claim_references` foreign key and all data survive the rebuild.
4. The v5 fixture and v4→v6 upgrade tests pass.
5. The seven-subject CHECK, both new foreign keys, and all seven indexes are verified.
6. Failure/rollback tests show no partial schema or data loss.

**Implementation status: NOT AUTHORIZED.** After this design is reviewed and accepted, migration implementation still requires the user's separate explicit authorization.

---

Variant  
↓  
Meaning  
↓  
Understanding
