# أطياف القراءات
## Proposed Database Schema Clarification 26
### Ayah and Qāriʾ Scholarly Claim Subjects; Verification and Report Grading

**Status:** PROPOSED — FOR COPILOT TECHNICAL REVIEW  
**Governing baseline:** Database Schema Specification v1.0 and approved Clarifications 18–25  
**Domain dependency:** Domain Model Clarification 26 — Approved  
**Architecture dependency:** Architecture implications of Domain Model Clarification 26 — Approved  
**Impact review:** Copilot Approved With Targeted Revisions; revisions incorporated in the schema impact review

---

## 1. Purpose

This clarification proposes a narrowly scoped amendment to Database Schema Specification v1.0 to support the approved Ayah Context and bounded Qāriʾ Historical Context layers.

It preserves the existing claim-level provenance model and adds only two scholarly-claim subject relationships:

- Ayah
- Qāriʾ

It also formalizes the distinction between platform claim verification and scholarly report grading, and the One Claim per Ayah rule.

This proposal does not authorize migration or implementation.

## 2. Governing principles

The governing hierarchy remains:

Variant  
↓  
Meaning  
↓  
Understanding

Variant remains the central domain entity. Ayah Context and bounded Qāriʾ Historical Context are supporting context layers only. They must not become independent navigation domains or study areas competing with Variant exploration.

The transmission hierarchy remains unchanged:

VariantReading → TransmissionAssociation → Ṭarīq → Riwāyah → Qāriʾ

No generalized person, biography, Tafsīr, hadith, or isnād subsystem is introduced.

## 3. Amendments to scholarly_claims

### 3.1 Add two nullable subject foreign keys

Add the following columns to the existing `scholarly_claims` table:

| Field | Type | Requirement |
|---|---|---|
| ayah_id | TEXT | Nullable foreign key referencing ayahs.id |
| qari_id | TEXT | Nullable foreign key referencing qaris.id |

These fields represent the subject of an individual scholarly claim. They do not replace the existing Ayah or Qāriʾ entities or alter their domain definitions.

### 3.2 Final subject set

The scholarly claim subject relationships are exactly these seven:

1. `variant_id`
2. `variant_reading_id`
3. `transmission_association_id`
4. `meaning_insight_id`
5. `rule_id`
6. `ayah_id`
7. `qari_id`

The database must enforce that exactly one of these seven nullable subject foreign keys is populated for each scholarly claim.

The existing exactly-one-subject invariant is retained. The SQLite CHECK constraint must be updated from five subject predicates to seven. Conceptually:

```sql
CHECK (
  (variant_id IS NOT NULL) +
  (variant_reading_id IS NOT NULL) +
  (transmission_association_id IS NOT NULL) +
  (meaning_insight_id IS NOT NULL) +
  (rule_id IS NOT NULL) +
  (ayah_id IS NOT NULL) +
  (qari_id IS NOT NULL)
  = 1
)
```

The final implementation must use the exact column names and SQLite expression supported by the existing Drift schema. Foreign-key constraints remain independently required.

### 3.3 Riwayah subject explicitly excluded

Do not add `riwayah_id` or `tariq_id` as scholarly claim subjects in this amendment. Do not introduce general person entities.

The approval of Ayah and Qāriʾ subjects does not imply approval of any additional subject relationship. A future proposal for Riwayah or Tariq subjects, or for general person entities, requires independent review and concrete scholarly use cases. The subject count remains seven and must not be increased speculatively.

## 4. Ayah Context claims

Represent each sourced Ayah Context assertion as a scholarly claim whose sole subject is the relevant Ayah through `ayah_id`.

The supported context categories are:

- Revelation Context, including Asbāb al-Nuzūl and revelation-related reports
- Historical Context
- Tafsīr Discussion

The claim category must distinguish these contexts in a controlled, validated manner. Use the following approved claim-category vocabulary:

- `revelation_context`
- `tafsir_discussion`

These are classifications of the claim, not domain entities. They do not establish report authenticity or a connection to a specific Variant.

Requirements:

- One Ayah may have multiple independent context claims.
- An Ayah Context claim has one subject: its `ayah_id`.
- Ayah Context may be relevant to multiple Variants at that Ayah; it must not be duplicated solely to attach it to each Variant.
- Ayah-level context does not automatically create a Variant-specific Meaning Insight.
- A connection to a particular reading difference must be explicitly supported by a source and represented through the appropriate Variant-specific claim or Meaning Insight.
- Preserve attribution, source provenance, differences in report assessment, and differences in scholarly interpretation.

No separate `ayah_contexts` table is introduced.

## 5. Bounded Qāriʾ Historical Context claims

Represent each sourced historical assertion within the approved bounded scope as a scholarly claim whose sole subject is the relevant canonical Qāriʾ through `qari_id`.

Use the following approved claim-category vocabulary:

- `reciter_history`

The permitted scope remains limited to historical information directly relevant to understanding the canonical Qirāʾah, its transmission, or the Qāriʾ's scholarly standing. Examples include historical period, geographical setting, scholarly influences, teachers, students, and relevant standing where reliably documented.

Requirements:

- Claims are limited to the canonical Qurrāʾ already represented in `qaris`.
- Historical-biographical assertions remain distinguishable from established transmission facts.
- No general persons table, biography table, unrestricted teacher-student graph, or reciter encyclopedia is introduced.
- The existing Qāriʾ → Riwāyah → Ṭarīq hierarchy remains unchanged.

No dedicated Qāriʾ biography table is introduced.

## 6. Claim category governance

The existing `claim_type` field must support the bounded categories required by this clarification without becoming an uncontrolled free-form classification.

The proposed new stable values are:

- `revelation_context`
- `reciter_history`
- `tafsir_discussion`

These values are documentation vocabulary for classifying scholarly claims. They do not create domain entities or additional schema structures. Their allowed-value definition and independent dataset validation must remain aligned.

Do not add a separate `report_grading` table, report entity, or report-subject FK.

## 7. Verification and Report Grading

### 7.1 Platform claim verification

Retain `scholarly_claims.verification_status` for the platform's review of its own scholarly record.

The existing statuses remain:

- Unreviewed
- Under Review
- Approved
- Rejected
- Superseded

This status answers whether the platform has reviewed the claim's accuracy as a representation of its cited source, attribution, documentation, and suitability for inclusion.

It does not grade a report.

### 7.2 Scholarly report grading

Report grading is a scholarly assessment of a report's authenticity, reliability, or source-specific classification.

For this amendment, preserve report grading as an attributed, source-supported scholarly assertion within the existing claim text and claim-reference provenance structure where relevant to an Ayah Context claim.

Requirements:

- Preserve the scholar or authority responsible for the assessment.
- Preserve the source that records the assessment and its citation location.
- Preserve the original grading terminology where available.
- Preserve differing assessments rather than collapsing them into one universal status.
- Do not store report grading in `verification_status`.
- Do not infer that an Approved platform claim means the report is authentic or strong.
- Do not infer that a source grading a report authentic automatically approves the platform's claim.

The existing `claim_references` structure remains the provenance mechanism. Multiple Ayah-specific claims may cite the same Reference and source material.

No report identity table, report-assessment table, or claim-to-report junction is introduced. Such structures remain deferred unless a demonstrated scholarly need is established and separately approved.

## 8. One Claim per Ayah

When one revelation-related report concerns multiple āyāt:

- Represent each Ayah-specific contextual assertion as a separate scholarly claim.
- Each claim's sole subject is its own `ayah_id`.
- Each claim retains its own supporting `claim_references).
- Separate claims may cite the same Reference and source material.
- Do not introduce a shared report identity or claim-to-report relationship in this amendment.

A report grading included in an Ayah Context claim must remain an attributed scholarly assertion and must not be confused with that claim's platform verification status.

This rule does not require a report entity or report-level database structure.

## 9. Dedicated year fields deferred

Do not add dedicated birth-year or death-year columns for Qāriʾ or Riwāyah in this amendment.

Date-related historical assertions should be represented through the existing scholarly claim and reference system, preserving attribution and provenance. Use an already-approved subject relationship only when it genuinely identifies the subject of the assertion. Do not force a Riwāyah-specific assertion onto a different subject merely to fit the current schema; if no valid subject exists, defer that assertion pending separate review.

Dedicated date fields may be reconsidered only if a demonstrated application requirement emerges, such as historical timelines, chronological sorting, or temporal visualization.

## 10. Indexing and validation

If approved, the implementation specification must include:

- An index on `scholarly_claims.ayah_id`.
- An index on `scholarly_claims.qari_id`.
- Foreign-key integrity for both new subject relationships.
- The exactly-one-of-seven CHECK constraint.
- Validation of the approved claim category values.
- Matching changes to independent dataset JSON schemas and validators.
- Parity tests between database constraints and independent validation.
- Preservation of existing claim records and their current subject assignments.

Structural validation must not be treated as scholarly verification or report grading.

## 11. Existing structures retained

The following existing structures remain unchanged in purpose and relationship:

- `ayahs`
- `qaris`
- `scholarly_claims`
- `claim_references`
- `references`
- Existing transmission entities and associations
- Existing claim verification statuses

No new table is proposed by this clarification.

## 12. Explicit exclusions

This clarification does not introduce:

- `riwayah_id` or `tariq_id` as claim subjects.
- General person entities.
- Shared report identity structures.
- Report assessment tables.
- Claim-to-report junction tables.
- Dedicated Qāriʾ or Riwāyah year columns.
- Generalized biography/person entities.
- A general hadith database or isnād graph.
- Automatic report grading.
- Automatic scholarly approval.
- Dataset population or application UI changes.

## 13. Approval and implementation boundary

This document is a proposed schema clarification for technical review.

If approved, it may be incorporated into Database Schema Specification v1.0 and its clarification record. A separate migration impact review must then assess the existing SQLite/Drift implementation, especially replacement of the current five-subject CHECK constraint.

This clarification does not authorize:

- A database migration.
- Drift table or DAO changes.
- Generated code changes.
- Dataset schema or validator implementation.
- Importer changes.
- Application code changes.

Implementation requires separate migration approval and explicit authorization.

Variant  
↓  
Meaning  
↓  
Understanding
