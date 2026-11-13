# Proposed Targeted Amendment 26 — Revelation Context and Reciter History

**Status: PROPOSED — NOT APPROVED. No implementation is authorized by this document.**

Date drafted: 2026-11-12
Form: Targeted amendment in the pattern of Clarification Section 25. If approved, it becomes Section 26 of `database-schema-v1-clarifications.md`.

Governing documents:

- Domain Model v1.0 (authoritative)
- Architecture v1.0
- Database Schema Specification v1.0, Sections 5.1, 5.4, 5.5, 6.2–6.4, 12, 14
- Clarifications Sections 19, 24, 25

---

## 1. Purpose

The foundational principle is Variant → Meaning → Understanding. Two kinds of context that aid understanding currently have no structured home in the schema:

1. **Context of revelation** for an āyah (أَسْبَابُ النُّزُولِ, *asbāb al-nuzūl*, and related revelation-setting material).
2. **History of the Qurrāʾ and rāwīs**, as it bears on how the readings were transmitted.

Current state, verified against the repository:

- `scholarly_claims` can target a Variant, VariantReading, TransmissionAssociation, MeaningInsight, or Rule. It cannot target an Ayah, Qari, or Riwayah.
- `qaris` has one optional free-text `biography` field with no source attached. `riwayat` and `turuq` have no biographical fields.
- No document mentions asbāb al-nuzūl. "Historical" insights appear in the mission statements only.

## 2. Guardrails (alignment with the Domain Model)

- The **Variant remains the primary object of study.** The Domain Model states the Ayah provides location. Context attaches around Variants; it does not compete with them.
- The Domain Model states the platform is not *primarily* a Reciter encyclopedia. Reciter history here is bounded to what helps a student understand transmission. It is not a full biographical database.
- Architecture v1.0 already lists "Historical and recitational context" under Transmission, which supports reciter history as in scope.
- The document hierarchy is Domain Model → Architecture → Implementation. **A Domain Model clarification must be approved before this schema amendment.** It would state that an Ayah may carry revelation context and that a Reciter may carry bounded historical context.
- Provenance rules are unchanged: every statement is a ScholarlyClaim with at least one reference and a verification status (Section 6.4). Only Approved records enter the production dataset. No AI-generated content.
- Asbāb reports and biographical statements vary in reliability. Claims must record their source and, where the source gives one, its grading. All such content requires scholarly review before it can be Approved.

## 3. Proposed changes

### 3.1 Extend scholarly_claims subjects

Add three nullable foreign keys: `ayah_id`, `qari_id`, `riwayah_id`.

The exactly-one invariant from Section 25 extends from five subjects to eight. The CHECK constraint sums eight `IS NOT NULL` predicates and requires the result to equal 1.

SQLite cannot alter a CHECK constraint in place, so the migration must rebuild the `scholarly_claims` table and preserve all existing rows.

### 3.2 Claim type vocabulary

`claim_type` is free text in the dataset contract, so new types need no structural change. Proposed documented values:

- `revelation_context`: a claim about an āyah's context of revelation.
- `reciter_history`: a claim about a Qari or Riwayah (era, place, teachers, students, standing).
- `tafsir_discussion`: a tafsīr discussion about an āyah as a whole rather than one variant. Enabled by 3.1. A full tafsīr browsing layer is **not** part of this amendment.

### 3.3 Optional year fields

Add nullable `birth_year_ah` and `death_year_ah` (INTEGER) to `qaris` and `riwayat`, for display and ordering.

Rule: a populated year field must be backed by at least one claim on the same record that cites its source. Disputed dates are stated in the claim text, not resolved by the column.

The existing `biography` field is retained as a short display summary. Sourced statements belong in claims.

## 4. Deliberately not changed

- The transmission hierarchy (Section 18) and the claim-reference model.
- No new persons table. Teachers and students outside the ten canonical Qurrāʾ have no home in the schema, and a teacher-to-student graph would require one. That belongs with the deferred isnād visualization (Schema Section 14 non-goal; Roadmap Version 3).
- No `surahs` table and no audio.

## 5. Impact if approved

- Domain Model clarification (prerequisite).
- Drift tables, `schemaVersion` 5 → 6, and a tested migration. Per Schema Section 12, existing approved records must not be lost.
- `data/schemas/entities.schema.json` and its copy under `mobile/assets/dataset_schemas/`. The `scholarly_claim` definition is a `oneOf` with one branch per subject, so three branches are added, and the existing branches gain null entries for the new subjects.
- Python validator and tests; Dart preflight, mapping, and writer code and tests.
- `data/README.md`: the "exactly one subject" rule and subject list.
- UI MVP Specification: optional display of context on Variant detail. Not needed for the first working slice.

Test requirements: the exactly-one constraint across all eight subjects, rejection of zero or multiple subjects, a v5 → v6 migration preserving existing claims, and validator coverage of the new branches.

## 6. Open decisions for reviewers

| # | Decision | Recommendation |
|---|---|---|
| D1 | Which new subjects? | Ayah, Qari, Riwayah now. Add Tariq later only if a need appears. |
| D2 | A report covering several āyāt | One claim per āyah, sharing the same references. Defer ranges. |
| D3 | Sūrah-level context (e.g. Makkī/Madanī) | Defer. No `surahs` table yet. |
| D4 | Year fields (3.3) | Include now, since the table is already being migrated, with the backing-claim rule. |
| D5 | Migration or pre-release edit | Add a v6 migration. `schemaVersion` is already 5 and Section 12 requires migrations. |

## 7. Approval status

| Item | Status |
|---|---|
| Domain Model clarification | Pending |
| Architectural review | Pending |
| User and scholarly review | Pending |
| Implementation | Not authorized |

Foundational Principle

Variant
↓
Meaning
↓
Understanding
