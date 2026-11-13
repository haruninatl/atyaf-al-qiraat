# أطياف القراءات
## Database Schema Impact Review — Domain Model Clarification 26

**Status:** COPILOT REVIEWED — APPROVED WITH TARGETED REVISIONS INCORPORATED; FORMAL SCHEMA AMENDMENT TO FOLLOW  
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

Clarification 26 adds two new claim subjects: Ayah and Qāriʾ. Copilot approved those additions and the seven-subject constraint. It also requires report grading to remain separate from claim verification and requires One Claim per Ayah for multi-Ayah reports. Copilot deferred Riwayah-subject claims, shared report identity structures, and dedicated year fields.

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

### 5.1 Approved subject additions

Copilot approved adding exactly two subject foreign keys to the existing five:

- `ayah_id`
- `qari_id`

The final subject set for this amendment is seven:

1. `variant_id`
2. `variant_reading_id`
3. `transmission_association_id`
4. `meaning_insight_id`
5. `rule_id`
6. `ayah_id`
7. `qari_id`

The database must enforce exactly one populated subject among these seven. The existing one-subject-per-claim invariant remains mandatory. The CHECK constraint must be updated accordingly, and all subject foreign keys must retain referential integrity.

### 5.2 Riwayah-subject claims deferred

Do not add `riwayah_id` in this amendment.

A future proposal must provide concrete scholarly claim examples that are genuinely about a Riwayah itself and cannot be more appropriately attached to Qāriʾ, Ṭarīq, or TransmissionAssociation. The existence of a transmission hierarchy alone is not sufficient justification for another claim subject.

If Riwayah-subject claims are approved in a future review, the subject count and CHECK constraint must be revisited then. They are not part of this seven-subject amendment.

### 5.3 Claim categories

The existing `claim_type` classification should be extended only as needed to distinguish the three Ayah Context categories and bounded Qāriʾ historical context. The exact values and validation governance must be specified in the formal schema amendment and aligned with dataset validation. Do not silently introduce uncontrolled values.

No separate report entity or report-subject FK is introduced by this amendment.

## 6. Verification versus Report Grading

### 6.1 Platform verification remains on scholarly_claims

The existing `scholarly_claims.verification_status` continues to represent the platform's review of whether a claim accurately represents its cited source, has appropriate attribution and documentation, and has been reviewed for inclusion.

Statuses remain:

- Unreviewed
- Under Review
- Approved
- Rejected
- Superseded

It must not represent the authenticity, reliability, or strength of a report.

### 6.2 Report grading remains separately represented as sourced scholarly assertions

Copilot approved preserving the distinction but deferred a separate report identity object and report-assessment tables.

For this amendment:

- Do not introduce `source_reports`, `claim_reports`, or `report_assessments`.
- Preserve a report grading or assessment as an attributed scholarly assertion in the existing claim-and-reference system, where it is relevant to an Ayah Context claim.
- The assertion must identify the scholar or authority and cite the source that records the assessment.
- Preserve original grading terminology and differing scholarly assessments rather than collapsing them into one universal authenticity value.
- The platform's verification of the claim remains independent of the report grading it describes.

An Ayah Context claim may be Approved because it accurately represents what a cited source says even if that source describes the underlying report as weak or disputed. Conversely, a source's grading of a report does not automatically approve the platform's claim.

This is a bounded representation of sourced scholarly statements, not a report database, hadith grading engine, or isnād system.

### 6.3 Deferred future requirement

A separate report identity and assessment model may be reconsidered only if a demonstrated scholarly workflow cannot be represented accurately through Ayah-subject claims and their references. Any such proposal requires concrete use cases and separate domain/schema approval.

## 7. One Claim per Ayah

For a report concerning multiple āyāt:

- Create one Ayah-subject scholarly claim for each Ayah-specific contextual assertion.
- Each claim has exactly one subject: its `ayah_id`.
- Each claim retains its own supporting claim references.
- Multiple Ayah-specific claims may cite the same reference and source material.
- Do not introduce a shared report identity record or claim-to-report junction in this amendment.
- Any report grading mentioned in a claim must remain an attributed, source-supported scholarly assertion, distinct from the claim's platform verification status.

This preserves One Claim per Ayah without introducing a new report entity. A report's grading does not automatically approve or reject any Ayah-specific claim.

## 8. Claim references

The existing `claim_references` table remains unchanged.

It continues to record sources supporting individual claims. Multiple Ayah-specific claims may cite the same Reference record and source material.

Where a claim records a scholarly report assessment, its attribution and supporting source location must be preserved in the claim text and citation details available through the existing provenance structure. Do not assume that a source supporting the contextual assertion necessarily grades the underlying report.

No report identity table, report-assessment table, or claim-to-report relationship is introduced.

## 9. Indexing and validation implications

If this proposal is approved, subsequent schema work must consider:

- Indexes on `scholarly_claims.ayah_id` and `scholarly_claims.qari_id`.
- Exactly-one-of-seven subject validation in SQLite and in the independent dataset validator.
- Referential validation across scholarly claims, Ayahs, and Qurrāʾ.
- Validation of the approved claim categories for Ayah Context and bounded Qāriʾ historical context.
- Preservation of multiple claims and differing scholarly assessments without overwriting one another.
- Dataset JSON schemas, package dependencies, import ordering, and parity tests.

No `riwayah_id` claim subject, report identity tables, report assessment tables, or report junctions are included.

These are identified implications only. No validator, importer, dataset, or application change is authorized here.

## 10. Migration implications — deferred

The current database foundation has already implemented the existing five-subject scholarly claim constraint.

Adding `ayah_id` and `qari_id` changes that constraint. In SQLite, replacing an existing CHECK constraint may require rebuilding `scholarly_claims` rather than a simple column addition. This must be confirmed against the actual Drift schema and migration implementation.

Before any migration is designed, the following must be reviewed:

- Existing table definition and generated Drift schema.
- Existing scholarly claim records and their subject distributions.
- Foreign-key behavior and indexes.
- Migration preservation and rollback behavior.
- Dataset schema and validator compatibility.
- Tests against representative existing databases.

### 10.1 Dedicated year fields deferred

Do not add dedicated birth/death year fields for Qāriʾ or Riwāyah in this amendment.

Date-related historical assertions should be represented through the existing scholarly claim and reference system, with attribution and provenance. This avoids divergence between dedicated entity columns and the scholarly claims describing those dates.

Dedicated date fields may be reconsidered only if a demonstrated application requirement emerges, such as historical timelines, chronological sorting, or temporal visualization. Any such change requires a separate justification and review.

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

## 12. Copilot review outcome and incorporated decisions

Copilot review status: **APPROVED WITH TARGETED REVISIONS**.

| Area | Decision |
|---|---|
| Ayah-subject claims | Approved |
| Qāriʾ-subject claims | Approved, within bounded scope |
| Exactly-one subject constraint | Approved with seven subjects |
| Verification vs Report Grading | Approved; mandatory distinction |
| One Claim per Ayah | Approved |
| Riwayah-subject claims | Deferred pending concrete scholarly examples |
| Shared report identity and separate report tables | Deferred; not part of this amendment |
| Dedicated Qāriʾ/Riwāyah year fields | Deferred; dates remain sourced claims |

### 12.1 Remaining formal schema decisions

The formal schema amendment must specify:

1. The nullable `ayah_id` and `qari_id` columns and their foreign keys.
2. The exactly-one-of-seven CHECK constraint.
3. The bounded claim categories for Ayah Context and Qāriʾ historical context.
4. How report grading is represented as an attributed, sourced scholarly assertion without conflating it with platform verification.
5. One Claim per Ayah and the reuse of existing References without a report identity object.
6. Required indexes and dataset validation changes.

The formal amendment must not add a Riwayah subject, report identity tables, report-assessment tables, or dedicated year fields.

A response to this review is not authorization for migration implementation.

## 13. Approval boundary

This revised impact review incorporates Copilot's targeted revisions. It does not itself modify Database Schema Specification v1.0 or authorize migrations.

The next document is a formal, narrowly scoped Schema Clarification 26 for technical review. It must include only the approved seven-subject expansion and associated safeguards.

The sequence remains:

1. Domain Model Clarification 26 — Approved and incorporated on its review branch.
2. Architecture implications — Approved; synchronized PR #4.
3. Schema impact review — Copilot approved with targeted revisions; revisions incorporated here.
4. Formal Schema Clarification 26 — To be drafted for review.
5. Migration strategy review — Separate approval.
6. Implementation — Only after explicit authorization.

Variant  

Variant  
↓  
Meaning  
↓  
Understanding
