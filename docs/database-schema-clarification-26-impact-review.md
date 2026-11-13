# أطياف القراءات
## Database Schema Impact Review — Domain Model Clarification 26

**Status:** PROPOSED FOR TECHNICAL REVIEW — NOT APPROVED FOR IMPLEMENTATION  
**Dependency:** Architecture Clarification 26 (approved; represented in the base branch)  
**Scope:** Schema implications only. This document does not modify Database Schema Specification v1.0, authorize migrations, or authorize implementation.

---

## 1. Purpose and governing constraints

Assess the database implications of the approved Domain Model Clarification 26 and its approved Architecture amendment.

The governing hierarchy remains:

Variant  
↓  
Meaning  
↓  
Understanding

The Variant remains the central study entity. Ayah Context and bounded Qāriʾ historical context are supporting context layers.

Preserve the existing transmission hierarchy:

VariantReading → TransmissionAssociation → Ṭarīq → Riwāyah → Qāriʾ

Do not introduce a general biography/person model, a full Tafsīr subsystem, or a generalized report/hadith database.

The existing Database Schema Specification v1.0 and its approved Clarifications 18–25 remain the baseline. This review identifies only the additional implications of Clarification 26.

## 2. Existing schema baseline

The approved schema already provides:

- `ayahs` and `qaris` as domain tables.
- `scholarly_claims` as the claim-level provenance structure.
- `claim_references` as the many-to-many link between claims and references.
- A platform `verification_status` on scholarly claims.
- Exactly one populated subject relationship per scholarly claim.

Approved Clarification 25 defines five nullable subject foreign keys:

- `variant_id`
- `variant_reading_id`
- `transmission_association_id`
- `meaning_insight_id`
- `rule_id`

Exactly one of these five must be populated.

Clarification 26 adds two new claim subjects: Ayah and Qāriʾ. It also requires report grading to remain separate from claim verification and requires One Claim per Ayah for multi-Ayah reports.

## 3. Ayah Context

### 3.1 Proposed representation

**Recommendation:** Represent each sourced Ayah Context assertion as an Ayah-subject scholarly claim, rather than introducing a separate `ayah_contexts` table at this stage.

Add a nullable `ayah_id` foreign key to `scholarly_claims`, referencing `ayahs.id`.

Use the existing claim-level text, verification status, and `claim_references` provenance structure. The claim type/category must distinguish the approved context categories:

- Revelation Context (including Asbāb al-Nuzūl and revelation-related reports)
- Historical Context
- Tafsīr Discussion

The category is a classification of the contextual assertion, not a claim that the report is authentic or that the context explains a particular Variant.

### 3.2 Required safeguards

- An Ayah Context claim must identify its Ayah through `ayah_id`.
- One Ayah may have multiple independent context claims.
- The same Ayah Context may be relevant to multiple Variants at that Ayah; it must not be duplicated merely to attach it to each Variant.
- Ayah-level context must not automatically create a Variant-specific Meaning Insight.
- A link from an Ayah Context claim to a specific Variant requires a separately documented, source-supported assertion. The existing one-subject-per-claim rule should not be weakened by adding multiple subject FKs to one claim.
- Claim verification and any grading of a report mentioned by the claim remain distinct.

No dedicated Ayah Context table is recommended unless later requirements demonstrate that Ayah Context has attributes or lifecycle needs that cannot be represented by Ayah-subject claims and references.

## 4. Bounded Qāriʾ Historical Context

### 4.1 Proposed representation

**Recommendation:** Represent each sourced historical/biographical assertion as a Qāriʾ-subject scholarly claim, rather than introducing a biography table or general person entity.

Add a nullable `qari_id` foreign key to `scholarly_claims`, referencing `qaris.id`.

Use a bounded claim category such as `qari_historical_context`, with the actual assertion held in the existing claim text fields and its sources in `claim_references`.

### 4.2 Required safeguards

- Claims are limited to the canonical Qurrāʾ already represented by `qaris`.
- Historical period, geography, scholarly influences, teachers, students, and standing may be recorded only where relevant to understanding the canonical Qirāʾah or its transmission and supported by sources.
- Do not create a general persons table, unrestricted teacher-student graph, or biography subsystem.
- Historical-biographical claims must remain distinguishable from transmission facts.
- The existing Qāriʾ → Riwāyah → Ṭarīq hierarchy is unchanged.

No dedicated Qāriʾ biography table is recommended.

## 5. Scholarly claim subject constraint

### 5.1 Proposed amendment

Extend the existing subject set from five to seven nullable foreign keys by adding:

- `ayah_id`
- `qari_id`

The database must enforce exactly one populated subject among all seven:

1. `variant_id`
2. `variant_reading_id`
3. `transmission_association_id`
4. `meaning_insight_id`
5. `rule_id`
6. `ayah_id`
7. `qari_id`

The existing one-subject-per-claim invariant remains mandatory. The CHECK constraint must be updated accordingly, and all subject foreign keys must retain referential integrity.

This is an extension of the existing provenance model, not a generalized polymorphic subject table.

### 5.2 Claim categories

The existing `claim_type` classification should be extended only as needed to distinguish the three Ayah Context categories and bounded Qāriʾ historical context. The exact enum/value governance should be reviewed alongside the dataset schema; do not silently introduce uncontrolled values.

## 6. Verification versus Report Grading

### 6.1 Platform verification remains on scholarly_claims

The existing `scholarly_claims.verification_status` continues to represent the platform's review of the claim:

- Unreviewed
- Under Review
- Approved
- Rejected
- Superseded

It must not represent the authenticity or strength of a report.

### 6.2 Report grading requires separate records

**Recommendation for technical review:** Introduce a minimal underlying report identity record and a separate report-assessment record structure, distinct from `scholarly_claims`.

A provisional relational shape is:

- `source_reports`: stable technical identity for an underlying revelation-related report.
- `claim_reports`: many-to-many association between Ayah-specific scholarly claims and the underlying report identity.
- `report_assessments`: one or more scholarly assessments of a report, preserving each assessment independently.

A report may be associated with multiple Ayah-specific claims. A claim may reference more than one underlying report where appropriate. Multiple authorities may assess the same report differently.

The assessment record should preserve, at minimum:

- The report identity being assessed.
- The assessment/grading as expressed by the source, preserving its original terminology where available.
- The scholar or authority responsible for the assessment.
- A supporting `reference_id` and precise source locator/citation details.
- Optional explanatory notes and original Arabic text where needed.

Use the existing `references` table for the supporting scholarly source. Do not create a separate authority/person entity for assessors in this bounded scope.

Do not reduce differing scholarly gradings to a single boolean or universal authenticity enum. Preserve distinct assessments and their provenance.

### 6.3 Open design questions for reviewer

The proposed report identity structure requires technical review before approval:

- What minimum stable identifier and metadata are sufficient to distinguish one underlying report from another?
- Should `claim_reports` be many-to-many, or does the actual domain evidence require a narrower cardinality?
- Should assessment source location reuse the existing Reference/citation model directly, or retain a report-assessment-specific locator in addition to `reference_id`?
- How should identity be assigned when the same report appears with textual or source-specific differences?

Do not infer report identity automatically from similar wording. Any identity assignment must be explicit and traceable. This is not authorization to build an isnād database or grade reports automatically.

## 7. One Claim per Ayah

For a report concerning multiple āyāt:

- Create one Ayah-subject scholarly claim for each Ayah-specific contextual assertion.
- Each claim has exactly one subject: its `ayah_id`.
- Each claim retains its own supporting claim references.
- Each claim may link through `claim_reports` to the same underlying `source_reports` record.
- Report assessments attach to the underlying report identity, not to the platform verification status of an individual Ayah claim.

This preserves one claim per Ayah while avoiding repeated or contradictory copies of the same report grading.

A report's grading does not automatically approve or reject any of the Ayah-specific claims derived from it.

## 8. Claim references

The existing `claim_references` table remains in place.

It continues to record sources supporting the claim itself. Report assessment records separately reference the sources that support each grading.

Do not assume that a source supporting the existence or wording of a contextual claim is necessarily the same source that grades the underlying report.

No replacement of claim-level provenance is proposed.

## 9. Indexing and validation implications

If this proposal is approved, subsequent schema work must consider:

- Indexes on `scholarly_claims.ayah_id` and `scholarly_claims.qari_id`.
- Indexes and uniqueness rules for stable `source_reports` identity.
- Foreign-key indexes for `claim_reports` and `report_assessments`.
- Referential validation across claim, Ayah, Qāriʾ, report, and Reference records.
- Exactly-one-of-seven subject validation in SQLite and in the independent dataset validator.
- Validation that report assessments have a report identity and supporting authority/source data.
- Preservation of multiple conflicting assessments without overwriting one another.
- Dataset JSON schemas, package dependencies, import ordering, and parity tests.

These are identified implications only. No validator, importer, dataset, or application change is authorized here.

## 10. Migration implications — deferred

The current database foundation has already implemented the existing five-subject scholarly claim constraint.

Adding `ayah_id` and `qari_id` changes that constraint. In SQLite, replacing an existing CHECK constraint may require rebuilding `scholarly_claims` rather than a simple column addition. This must be confirmed against the actual Drift schema and migration implementation.

The proposed report identity and assessment structures would also require new tables and foreign keys if approved.

Before any migration is designed, the following must be reviewed:

- Existing table definition and generated Drift schema.
- Existing scholarly claim records and their subject distributions.
- Foreign-key behavior and indexes.
- Migration preservation and rollback behavior.
- Dataset schema and validator compatibility.
- Tests against representative existing databases.

No migration number, SQL, Drift code, generated code, or database change is prescribed by this impact review.

## 11. Explicit non-goals

This review does not authorize:

- Database migrations or table creation.
- Dataset JSON schema changes or dataset population.
- Importer or validator modifications.
- Application UI or navigation changes.
- A full Tafsīr or Asbāb al-Nuzūl platform.
- A general biography or historical-person database.
- A general hadith database or isnād graph.
- Automatic report grading or authenticity decisions.
- Automatic creation or approval of scholarly claims.

## 12. Decisions requested from technical review

Please review and respond separately to:

1. Is Ayah Context correctly represented as Ayah-subject scholarly claims, without a dedicated `ayah_contexts` table?
2. Is bounded Qāriʾ historical context correctly represented as Qāriʾ-subject scholarly claims, without a biography table?
3. Is extending the one-subject CHECK constraint from five to seven subjects correct?
4. Is the proposed `source_reports` + `claim_reports` + `report_assessments` structure the smallest sound way to preserve shared report identity and multiple independent gradings?
5. Are the proposed claim/reference/report relationships consistent with the approved Domain Model, Architecture, and Clarifications 18–25?
6. What migration risks or data-preservation concerns must be resolved before a migration review?
7. Are there any concrete reasons to amend existing tables differently or add another structure?

A response must distinguish required changes from optional recommendations. Do not redesign the approved core model for implementation convenience.

## 13. Approval boundary

This document is a schema impact proposal only.

Approval of this review would permit preparation of a formal targeted Schema Clarification 26 and a separate migration review. It would not itself authorize migration implementation.

The sequence remains:

1. Domain Model Clarification 26 — Approved and incorporated on its review branch.
2. Architecture implications — Approved; synchronized PR #4.
3. Schema impact review — Submitted for technical review here.
4. Formal schema amendment — Only after review approval.
5. Migration strategy review — Separate approval.
6. Implementation — Only after explicit authorization.

Variant  
↓  
Meaning  
↓  
Understanding
