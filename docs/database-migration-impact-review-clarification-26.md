# Database Migration Impact Review — Schema Clarification 26

**Status:** Approved migration-impact assessment  \
**Scope:** Migration impact assessment only  \
**Target schema:** Version 6 (proposed; not implemented)  \
**Baseline inspected:** `main`, current Drift database implementation

## 1. Purpose and review boundary

This review assesses the effect of the Copilot-approved Proposed Database Schema Clarification 26 on the existing Drift/SQLite database.

**This document analyzes migration implications only. Its approval does not constitute approval of the schema amendment, migration implementation, or deployment.** Those remain separate approval stages.

It does not authorize or perform:
- Changes to `app_database.dart` or `tables.dart`
- Drift code generation or generated-file changes
- Database migrations or schema-version changes
- Validator, importer, dataset, or application changes
- Changes to the approved schema specification beyond the separately reviewed clarification

The approved amendment adds two scholarly-claim subjects: `ayah_id` and `qari_id`. The existing five subjects remain. The exactly-one-subject constraint therefore becomes exactly one of seven.

## 2. Existing implementation inspected

### 2.1 Database version and migration history

File: `mobile/lib/data/database/app_database.dart`

The current `AppDatabase.schemaVersion` is **5**.

The migration history in the checked-in implementation is:

| Version boundary | Existing migration work |
|---|---|
| Initial / v1 | Database initialization; foreign-key enforcement is enabled in `beforeOpen` |
| Before v2 | Creates `ayahs`, `variants`, and `variant_readings` |
| Before v3 | Creates `qaris`, `riwayat`, `turuq`, and `transmission_associations` |
| Before v4 | Creates `rules`, `variant_rules`, `references`, `meaning_insights`, `scholarly_claims`, and `claim_references` |
| Before v5 | Creates `dataset_releases`, `dataset_imports`, and `import_errors` |

Fresh databases use `migrator.createAll()`. The existing historical migration branches must remain intact.

### 2.2 Existing scholarly-claim table

File: `mobile/lib/data/database/tables.dart`

The current `ScholarlyClaims` table has five nullable subject foreign keys:

1. `variant_id` → `variants.id`
2. `variant_reading_id` → `variant_readings.id`
3. `transmission_association_id` → `transmission_associations.id`
4. `meaning_insight_id` → `meaning_insights.id`
5. `rule_id` → `rules.id`

The table currently enforces exactly one populated subject through a SQLite `CHECK` expression attached to the `id` column. The expression sums the five `IS NOT NULL` tests and requires the result to equal 1.

The table also declares an index for each of those five subject columns.

### 2.3 Dependent records

`ClaimReferences.claimId` has a foreign key to `ScholarlyClaims.id`. It stores the many-to-many claim/reference association and optional citation detail and quotations.

The proposed amendment does not change the identity or primary key of a claim. It does not require a new report entity or a new claim/reference relationship.

### 2.4 Existing test coverage

File: `mobile/test/data/database/app_database_test.dart`

The current database tests open an in-memory database at the current schema version and test table presence, foreign-key enforcement, the existing five-subject constraint, and claim-reference insertion.

The inspected test file does **not** currently exercise an upgrade from a persisted v5 database to a later schema version. A dedicated legacy-schema migration fixture/test will therefore be required before implementation can be considered verified.

## 3. Direct schema impact

The proposed v6 target definition must:

- Add nullable `ayah_id` referencing `ayahs.id`.
- Add nullable `qari_id` referencing `qaris.id`.
- Expand the exactly-one-subject `CHECK` expression from five subject predicates to all seven.
- Preserve the five existing subject foreign keys and their semantics.
- Provide supporting indexes for the two new subject foreign keys, consistently with the existing subject-index pattern and the approved schema specification.
- Preserve the existing `claim_references` relationship and all existing claim fields.

The approved claim-category vocabulary (`revelation_context`, `reciter_history`, and `tafsir_discussion`) is documentation/domain vocabulary. It does not require new tables or columns under this clarification.

Verification status and scholarly report grading remain distinct concepts. This amendment does not add a report-grading field, report-assessment table, or shared report-identity entity.

## 4. Existing-data treatment

The two new columns must be nullable.

For every claim already stored in a v5 database:
- Preserve its claim ID and all existing values.
- Preserve its one existing subject association.
- Set the newly introduced `ayah_id` and `qari_id` values to `NULL`.
- Preserve all associated `claim_references` rows.

No automatic backfill is justified by this amendment. In particular:
- A Variant claim must not be assigned an additional Ayah subject merely because the Variant belongs to an Ayah; that would violate the exactly-one-subject rule.
- A transmission-related claim must not automatically be converted into a Qāriʾ claim. Such attribution requires an explicit scholarly decision and a new claim record if appropriate.
- Existing claim subjects must not be silently reclassified.

New Ayah- or Qāriʾ-subject claims can be created after the migration through the approved data workflow. One Claim per Ayah remains a content rule: a report concerning multiple āyāt is represented by separate Ayah-subject claims, with the relevant references attached to each claim. No shared report identity structure is introduced.

## 5. Migration mechanics and technical risk

### 5.1 The CHECK constraint requires a table-definition change

SQLite's ordinary `ALTER TABLE ... ADD COLUMN` operation can add nullable columns, but it does not replace the existing table-level/column-level `CHECK` expression with the required seven-subject expression.

Consequently, adding only the two columns would leave the old five-subject constraint in force. New Ayah and Qāriʾ claims would still fail the existing constraint.

The migration must therefore rebuild `scholarly_claims` (or use a Drift-supported table-alteration operation that performs the equivalent safe rebuild) so that the new columns, foreign keys, indexes, and seven-subject constraint are all present together.

### 5.2 Drift migration support

The installed dependency declaration is `drift: ^2.35.4`. Drift provides `Migrator.alterTable(TableMigration(...))` for complex table changes, including rebuilding a table and copying existing rows into the new definition. Its `TableMigration` API also supports declaring newly introduced columns.

A Drift-supported `TableMigration` is the preferred implementation candidate over hand-written table-copy SQL, subject to a migration test proving the generated operation preserves the dependent `claim_references` foreign key and its data.

Drift's migration guidance also warns that foreign-key pragmas cannot be changed inside a transaction and that table-rebuild operations need foreign-key handling to be planned correctly. The implementation must follow the documented ordering: disable foreign-key enforcement before any transaction that requires it, perform the rebuild atomically, run `PRAGMA foreign_key_check`, and restore foreign-key enforcement before normal database use. The existing `beforeOpen` hook already enables foreign keys for normal operation; it must remain effective.

References:
- [Drift migrator API — complex migrations and foreign-key handling](https://drift.simonbinder.eu/migrations/api/)
- [Drift TableMigration API](https://pub.dev/documentation/drift/latest/drift/TableMigration-class.html)
- [SQLite ALTER TABLE](https://www.sqlite.org/lang_altertable.html)

### 5.3 Proposed version boundary

The amendment should be introduced as **schema version 6**.

The v6 migration should run only for databases below v6 and must not rewrite the existing v1–v5 migration history. A database upgrading from v5 receives the new scholarly-claim table definition. Older databases should continue through the existing historical migration steps and then the v6 step.

No database version or migration code is changed by this review.

## 6. Required migration verification

Before implementation is approved, tests should cover at least:

1. **v5-to-v6 upgrade fixture:** Open a database created with the actual v5 schema, not merely a fresh in-memory database created from the current schema.
2. **Existing claim preservation:** Seed one claim for each of the five existing subject types and verify IDs, subject IDs, text, verification status, and timestamps survive.
3. **New columns:** Verify migrated legacy rows have `NULL` in both new columns.
4. **Claim-reference preservation:** Seed claim/reference links before migration and verify every link and citation field survives.
5. **All seven valid subjects:** Verify one claim can be inserted for each subject type individually.
6. **Exactly-one enforcement:** Verify a claim with no subject and a claim with two subjects are rejected, including combinations involving `ayah_id` and `qari_id`.
7. **New foreign keys:** Verify valid Ayah/Qāriʾ references succeed and nonexistent IDs fail.
8. **Indexes:** Verify the two new subject indexes exist and the five existing subject indexes remain.
9. **Foreign-key integrity:** Verify `PRAGMA foreign_key_check` returns no violations after migration and that foreign-key enforcement is enabled afterward.
10. **Upgrade-chain coverage:** Verify at least the v4-to-v6 path, which must apply the existing v5 import-tracking migration before the new v6 migration.
11. **Failure safety:** Verify a failed migration does not leave a partially rebuilt `scholarly_claims` table or lose claim/reference data, and that retry behavior is safe.

The migration tests should use representative legacy rows and actual historical schema definitions. Testing only a fresh v6 database is insufficient to validate this upgrade.

## 7. Scope and non-effects

This migration does not require:
- Changes to `claim_references` columns or primary key.
- A shared report identity, report assessment, or report entity.
- `riwayah_id` or `tariq_id` claim subjects.
- General person entities or a generalized teacher/student graph.
- Dedicated Qāriʾ or Riwayah year fields.
- Dataset format, validator, importer, or import-tracking changes.
- Changes to the transmission hierarchy.
- New navigation domains or changes to Variant's central role.

## 8. Review conclusion

**Migration impact: approved, bounded, but not a simple add-column migration.**

The implementation impact is localized to the scholarly-claim table and its migration/version tests. The key technical requirement is rebuilding the table so the seven-subject constraint and new nullable foreign keys are enforced without losing existing claims or claim-reference links.

The proposed approach is to introduce schema version 6 and use Drift's supported table-migration mechanism, with explicit foreign-key handling and migration tests against a real v5 fixture. This is a technical recommendation for the next review stage, not implementation authorization.

**Approval boundary:** This document analyzes migration implications only. Approval of this assessment does not approve the formal schema amendment, migration implementation, or deployment. Those remain separate approval stages.

**Implementation remains NOT AUTHORIZED.** The next step is to draft and review the concrete migration design after the formal schema clarification is approved. Implementation requires a separate explicit authorization after that design review.
