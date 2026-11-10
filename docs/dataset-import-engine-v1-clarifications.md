# Dataset Import Engine v1 — Approved Clarifications

**Status:** Approved implementation clarifications  
**Source:** Copilot Technical Review — Dataset Import Engine Design v1.0  
**Review verdict:** APPROVED WITH REQUIRED CLARIFICATIONS

These decisions govern Version 1 implementation. They do not alter the approved Domain Model, Architecture, Database Schema Specification, or import-tracking schema.

## 1. Release identity and metadata conflicts

Release identity is the deterministic pair:

- `dataset_id`
- `version`

The importer derives the existing `dataset_releases.id` from that pair using an unambiguous deterministic encoding.

If an incoming package has the same identity but differing release metadata, reject it as a release conflict. Never silently overwrite existing release metadata.

## 2. External scholarly authorization

The importer requires an explicit authorization signal supplied by a trusted external scholarly authorization process.

The authorization signal is separate from the manifest and must be bound to the exact `dataset_id` and `version`.

The importer may verify that the signal exists and matches the package release identity. It must not create authorization, infer authorization, or determine scholarly validity.

None of the following is authorization:

- manifest `approval_status`;
- manifest `approved_at`;
- structural validation success;
- import success;
- `dataset_releases.status`;
- a prior successful import.

## 3. Version 1 record conflict policy

For records with stable IDs:

- Same ID + same persisted content = no-op.
- Same ID + different persisted content = reject.

For composite-key records:

- Same composite key + same persisted content = no-op.
- Same composite key + different persisted content = reject.

Version 1 has no update authorization and no update workflow. A future update policy requires a separate design and review.

## 4. Approved dependency order

The following order is approved:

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

Only entity types included in the package are processed.

## 5. Atomicity and durable audit

The production dataset transaction is all-or-nothing.

Import tracking and error records must be written outside the production transaction or after its rollback so that failure history survives.

If audit persistence itself fails, surface that separately; do not claim the failure was durably recorded.

## 6. Lifecycle and recovery

Use the existing lifecycle states:

- `active`
- `succeeded`
- `failed`
- `interrupted`

At startup, detect active imports without completion timestamps and mark them interrupted. Do not resume them. A retry is a new import attempt after package revalidation.

## 7. Python / Flutter contract parity

Python validation and Flutter package validation remain independent implementations of the same package contract.

Flutter must not execute Python or require Python at runtime. Add parity tests using shared synthetic fixtures or equivalent contract cases.

## 8. Checksum boundary

Checksums are package-integrity validation only. They do not establish scholarly approval and must not be treated as authorization.

File-level checksums must not be copied into the database's scalar release checksum field.

## 9. Schema and architecture boundary

Copilot identified no blocking schema deficiencies.

No domain-model redesign, architecture redesign, database migration, additional entity, table, column, or status enum is authorized by this review.

Implementation must preserve Variant as the central domain entity and the governing hierarchy:

**Variant → Meaning → Understanding**
