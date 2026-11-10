# أطياف القراءات

Database Schema Specification v1.0

Status: Proposed — Awaiting Technical Review
Governing Documents:

- Repository Structure v1.0
- Domain Model v1.0
- Architecture v1.0
- Implementation Plan v1.1

---

## 1. Purpose

This document defines the proposed database structure for أطياف القراءات.

It translates the approved Domain Model and Architecture into a relational database specification.

It defines:

- Database entities and tables.
- Primary keys and foreign keys.
- Relationships and cardinalities.
- Transmission associations.
- Scholarly references and provenance.
- Meaning Insight relationships.
- Dataset ingestion requirements.
- Validation and integrity requirements.
- Search and indexing.
- Database migration strategy.

This specification does not redefine the Domain Model.

The Domain Model remains authoritative.

Where implementation requires additional technical structures, those structures must support the approved domain rather than replace or redefine it.

## 2. Architectural Principles

The database must preserve the following hierarchy:

Variant
↓
Meaning
↓
Understanding

The database must also preserve the distinction between:

1. Transmission facts.
2. Linguistic observations.
3. Tafsīr implications.
4. Educational summaries.
5. AI-generated explanations.
6. Personal study notes.

These categories must not be conflated.

The database must support all Ten Canonical Readings from the beginning.

It must not assume that every Variant creates a distinct semantic implication.

## 3. Database Technology

### 3.1 Database Engine

SQLite.

### 3.2 Database Access

Drift for Flutter.

### 3.3 Database Requirements

- Relational integrity.
- Foreign-key enforcement.
- Indexed relationships.
- Versioned migrations.
- Transactional imports.
- Full-text search.
- Offline operation.
- Stable record identifiers.

### 3.4 Database Configuration

The application must enable:

- Foreign-key enforcement.
- Appropriate transaction isolation.
- WAL mode where appropriate.
- Explicit migration versioning.

Database initialization must verify that required configuration is active.

## 4. Entity and Table Organization

The proposed database is organized into six logical groups.

**Group A — Qur'anic Location**

- ayahs

**Group B — Core Variant**

- variants
- variant_readings

**Group C — Transmission**

- qaris
- riwayat
- turuq
- transmission_associations

**Group D — Scholarly Structure**

- rules
- references
- meaning_insights

**Group E — Personal Study**

- personal_notes

**Group F — Technical Infrastructure**

- scholarly_claims
- claim_references
- dataset_releases
- dataset_imports
- import_errors

Group F consists of technical support structures. It does not introduce replacements for the approved domain entities.

## 5. Table Specifications

### 5.1 ayahs

Purpose: Represent Qur'anic locations associated with Variants.

Proposed fields:

| Field | Type | Requirement |
|---|---|---|
| id | TEXT | Primary key |
| surah_number | INTEGER | Required |
| ayah_number | INTEGER | Required |
| arabic_text | TEXT | Required |
| created_at | TEXT | Required |

Constraints:

- Surah number must be between 1 and 114.
- Ayah number must be valid for its Surah.
- Surah number and Ayah number must form a unique combination.
- Original Arabic text must be preserved.

The database must not generate or modify Qur'anic text.

The authoritative text source and orthographic convention must be documented.

### 5.2 variants

Purpose: Central domain entity representing a Qirāʾāt difference at a Qur'anic location.

Proposed fields:

| Field | Type | Requirement |
|---|---|---|
| id | TEXT | Primary key |
| ayah_id | TEXT | Foreign key, required |
| variant_code | TEXT | Unique stable identifier |
| description_ar | TEXT | Optional |
| description_en | TEXT | Optional |
| created_at | TEXT | Required |
| updated_at | TEXT | Required |

Relationship:

Ayah 1 → Many Variants

Each Variant must reference its Qur'anic location.

A Variant must not be identified solely by its Arabic wording because different Variants may have similar or identical surface forms in different contexts.

The Variant identifier must remain stable across dataset releases.

### 5.3 variant_readings

Purpose: Store the attested reading forms associated with a Variant.

Proposed fields:

| Field | Type | Requirement |
|---|---|---|
| id | TEXT | Primary key |
| variant_id | TEXT | Foreign key, required |
| reading_text_ar | TEXT | Required |
| description | TEXT | Optional |
| created_at | TEXT | Required |

Relationship:

Variant 1 → Many VariantReadings

Important:

VariantReading represents the reading form itself.

It must not be confused with:

- Qirāʾah.
- Riwayah.
- Tariq.
- Wajh.

Transmission attribution belongs in the transmission relationship structure.

Multiple valid transmission associations must not require duplicating the underlying VariantReading.

### 5.4 qaris

Purpose: Represent the Ten Canonical Readers.

Proposed fields:

| Field | Type | Requirement |
|---|---|---|
| id | TEXT | Primary key |
| name_ar | TEXT | Required |
| name_en | TEXT | Optional |
| kunyah_or_title | TEXT | Optional |
| biography | TEXT | Optional |
| canonical_order | INTEGER | Required |
| created_at | TEXT | Required |

Constraints:

- Canonical order must be unique.
- The initial canonical dataset must represent all ten recognized Readers.
- A Qari must not be treated as interchangeable with an individual reciter.

The application should distinguish the canonical reader from the person physically reciting a recording.

### 5.5 riwayat

Purpose: Represent transmission narrations associated with a Qari.

Proposed fields:

| Field | Type | Requirement |
|---|---|---|
| id | TEXT | Primary key |
| qari_id | TEXT | Foreign key, required |
| name_ar | TEXT | Required |
| name_en | TEXT | Optional |
| created_at | TEXT | Required |

Relationship:

Qari 1 → Many Riwayat

Each Riwayah belongs to its appropriate Qari.

### 5.6 turuq

Purpose: Represent transmission routes associated with a Riwayah.

Proposed fields:

| Field | Type | Requirement |
|---|---|---|
| id | TEXT | Primary key |
| riwayah_id | TEXT | Foreign key, required |
| name_ar | TEXT | Required |
| name_en | TEXT | Optional |
| created_at | TEXT | Required |

Relationship:

Riwayah 1 → Many Turuq

The database must preserve the hierarchy:

Qari
↓
Riwayah
↓
Tariq

It must not flatten these into a single generic recitation label.

### 5.7 transmission_associations

Purpose: Associate VariantReadings with their established transmission context.

This is a particularly important table.

Proposed fields:

| Field | Type | Requirement |
|---|---|---|
| id | TEXT | Primary key |
| variant_reading_id | TEXT | Foreign key, required |
| tariq_id | TEXT | Foreign key, required |
| created_at | TEXT | Required |

The Tariq relationship provides the associated Riwayah and Qari through the established hierarchy.

This avoids storing redundant transmission identity in multiple places.

Relationship:

VariantReading ↔ TransmissionAssociations

A VariantReading may have multiple transmission associations.

A transmission route may be associated with multiple VariantReadings.

The database must not imply that every possible reading and route combination is valid.

Only verified associations may enter the approved dataset.

If future scholarly requirements demonstrate that an association needs additional transmission-level information, the table may be extended without changing the central Variant structure.

### 5.8 rules

Purpose: Represent established Qirāʾāt rules.

Proposed fields:

| Field | Type | Requirement |
|---|---|---|
| id | TEXT | Primary key |
| name_ar | TEXT | Required |
| name_en | TEXT | Optional |
| description_ar | TEXT | Optional |
| description_en | TEXT | Optional |
| created_at | TEXT | Required |

A separate junction table:

**variant_rules**

| Field | Type |
|---|---|
| variant_id | TEXT |
| rule_id | TEXT |

Primary key:

variant_id + rule_id

Relationship:

Variant ↔ Rule = Many-to-Many

A rule may relate to multiple Variants.

A Variant may relate to multiple rules.

Rule relationships must not replace the actual reading or transmission information.

### 5.9 references

Purpose: Store scholarly source information.

Proposed fields:

| Field | Type | Requirement |
|---|---|---|
| id | TEXT | Primary key |
| title_ar | TEXT | Optional |
| title_en | TEXT | Optional |
| author_ar | TEXT | Optional |
| author_en | TEXT | Optional |
| work_type | TEXT | Optional |
| edition | TEXT | Optional |
| publisher | TEXT | Optional |
| publication_year | TEXT | Optional |
| volume | TEXT | Optional |
| page | TEXT | Optional |
| source_locator | TEXT | Optional |
| source_notes | TEXT | Optional |
| created_at | TEXT | Required |

References should preserve sufficient bibliographic information to allow students to locate the original scholarly material.

The system must support Arabic source titles and quotations.

A reference record is not itself proof that every statement associated with it is correct.

### 5.10 meaning_insights

Purpose: Represent linguistic, interpretive, rhetorical, and conceptual insights associated with Variants.

Proposed fields:

| Field | Type | Requirement |
|---|---|---|
| id | TEXT | Primary key |
| variant_id | TEXT | Foreign key, required |
| insight_type | TEXT | Required |
| explanation_ar | TEXT | Optional |
| explanation_en | TEXT | Optional |
| interpretation_status | TEXT | Required |
| created_at | TEXT | Required |
| updated_at | TEXT | Required |

Proposed insight types:

- Linguistic observation.
- Morphological observation.
- Syntactic observation.
- Semantic implication.
- Tafsīr implication.
- Rhetorical observation.
- Educational summary.

These are classifications for organizing insights, not declarations that every Variant contains every category.

Interpretation status must distinguish established scholarly commentary from educational or provisional explanations.

Multiple scholarly explanations must be supported without forcing artificial agreement.

A Variant may have zero, one, or many MeaningInsights.

The absence of a MeaningInsight must not invalidate an otherwise authentic Variant.

### 5.11 personal_notes

Purpose: Store individual student study notes.

Proposed fields:

| Field | Type |
|---|---|
| id | TEXT |
| variant_id | TEXT |
| title | TEXT |
| body | TEXT |
| created_at | TEXT |
| updated_at | TEXT |

Relationship:

Variant 1 → Many PersonalNotes

PersonalNotes are personal and non-authoritative.

They must never be presented as scholarly evidence.

This table is not required for the initial MVP.

## 6. Scholarly Provenance Infrastructure

### 6.1 Purpose

A reference should be traceable to the particular scholarly claim it supports.

Attaching references only to Variants as a whole would be insufficient.

For example, a single Variant may contain:

- A verified reading attribution.
- A transmission association.
- A linguistic observation.
- Two different scholarly interpretations.

The supporting references may differ.

The database must preserve these distinctions.

### 6.2 scholarly_claims

This is a technical support table for claim-level provenance.

It is not intended to replace Variant, VariantReading, MeaningInsight, or Reference.

Proposed fields:

| Field | Type |
|---|---|
| id | TEXT |
| claim_type | TEXT |
| variant_reading_id | TEXT, nullable |
| transmission_association_id | TEXT, nullable |
| meaning_insight_id | TEXT, nullable |
| rule_id | TEXT, nullable |
| claim_text_ar | TEXT, optional |
| claim_text_en | TEXT, optional |
| verification_status | TEXT |
| created_at | TEXT |

A claim must identify its appropriate scholarly subject.

The implementation must enforce exactly one applicable subject relationship per claim.

This can be achieved through database constraints and foreign keys.

### 6.3 claim_references

Junction table:

| Field | Type |
|---|---|
| claim_id | TEXT |
| reference_id | TEXT |
| citation_detail | TEXT |
| quotation_ar | TEXT |
| quotation_en | TEXT |

Primary key:

claim_id + reference_id

Relationship:

Scholarly Claim ↔ Reference = Many-to-Many

One claim may have multiple supporting references.

One reference may support multiple claims.

Citation details must allow volume, page, chapter, section, or other appropriate source locations.

Original quotations must remain distinguishable from explanatory translations.

### 6.4 Verification Status

The database must distinguish at least:

- Unreviewed.
- Under scholarly review.
- Approved.
- Rejected.
- Superseded.

Only approved records may enter the production scholarly dataset.

A rejected or superseded record must not silently appear as current authoritative content.

## 7. Dataset Ingestion Infrastructure

The dataset pipeline must operate independently of Flutter.

It must support large-scale and incremental population.

### 7.1 dataset_releases

Purpose:

Identify versioned collections of approved application data.

Proposed fields:

| Field | Type |
|---|---|
| id | TEXT |
| version | TEXT |
| description | TEXT |
| created_at | TEXT |
| approved_at | TEXT |
| checksum | TEXT |
| schema_version | INTEGER |
| status | TEXT |

### 7.2 dataset_imports

Purpose:

Record import operations.

Proposed fields:

| Field | Type |
|---|---|
| id | TEXT |
| dataset_release_id | TEXT |
| started_at | TEXT |
| completed_at | TEXT |
| status | TEXT |
| records_processed | INTEGER |
| records_inserted | INTEGER |
| records_updated | INTEGER |
| records_rejected | INTEGER |
| error_count | INTEGER |

### 7.3 import_errors

Purpose:

Record invalid or rejected records.

Proposed fields:

| Field | Type |
|---|---|
| id | TEXT |
| import_id | TEXT |
| record_id | TEXT |
| entity_type | TEXT |
| error_code | TEXT |
| error_message | TEXT |
| created_at | TEXT |

### 7.4 Import Requirements

The ingestion system must support:

- Full dataset imports.
- Incremental dataset updates.
- Modular dataset packages.
- Stable record identifiers.
- Duplicate detection.
- Relationship validation.
- Schema validation.
- Provenance validation.
- Transactional imports.
- Error reporting.
- Repeatable imports.
- Safe updates.

A failed import must not leave the production database in a partially corrupted state.

Large datasets may be processed in manageable technical batches, but batch size must not dictate the scholarly population workflow.

The system must be able to ingest large approved collections without requiring manual creation and approval of each small import package.

## 8. JSON Dataset Structure

The JSON dataset must mirror the approved logical domain structure.

It must remain independent of Flutter implementation details.

Proposed package organization:

```text
data/
- schemas/
- manifests/
- seed/
- ayahs/
- variants/
- readings/
- transmission/
- rules/
- references/
- meaning-insights/
```

A dataset manifest should identify:

- Dataset identifier.
- Dataset version.
- Schema version.
- Included entities.
- Record counts.
- Dependencies.
- Checksums.
- Approval status.

Records must use stable identifiers.

Relationships must reference identifiers rather than rely on array position or display names.

A dataset must be independently validated before import.

## 9. Data Validation

Validation must occur before approved records enter production.

**Structural validation**

- Required fields.
- Correct data types.
- Valid identifiers.
- Valid Arabic text encoding.
- Valid enumerated values.

**Relationship validation**

- Every Variant references an existing Ayah.
- Every VariantReading references an existing Variant.
- Every Riwayah references an existing Qari.
- Every Tariq references an existing Riwayah.
- Every TransmissionAssociation references an existing VariantReading and Tariq.
- Every MeaningInsight references an existing Variant.
- Every Reference relationship resolves correctly.

**Scholarly validation**

- Reading attributions must be verified.
- Transmission associations must be verified.
- Scholarly claims must have appropriate provenance.
- Unverified interpretations must remain clearly identified.
- Original source quotations must not be silently modified.

Structural validity does not automatically establish scholarly authenticity.

## 10. Arabic Text and Search

Original scholarly Arabic must be preserved.

Requirements:

- UTF-8 text storage.
- Full tashkīl preservation.
- Original orthography preservation.
- Arabic quotation preservation.
- Separate normalized search representation where necessary.

Search normalization must never replace the original text.

The initial search implementation should investigate SQLite FTS5 compatibility with the target Flutter Android environment.

Search should eventually support:

- Arabic words.
- Partial text matching.
- Tashkīl-insensitive matching.
- Appropriate orthographic normalization.
- Variant descriptions.
- Reading forms.
- Meaning Insights.

## 11. Indexing and Performance

The following fields require indexing:

- variants.ayah_id
- variant_readings.variant_id
- transmission_associations.variant_reading_id
- transmission_associations.tariq_id
- riwayat.qari_id
- turuq.riwayah_id
- meaning_insights.variant_id
- scholarly_claims subject foreign keys
- claim_references.reference_id
- personal_notes.variant_id

Unique indexes must protect stable identifiers and natural uniqueness constraints.

The database must support expansion without requiring architectural changes solely because the dataset grows.

## 12. Database Migrations

Drift migrations must be version-controlled.

Requirements:

- Every schema change receives a migration.
- Existing user notes must be preserved.
- Existing approved scholarly records must not be silently lost.
- Migrations must be tested against representative databases.
- Destructive migrations require explicit justification.
- Dataset updates and database migrations must remain separate processes.

## 13. Testing Requirements

Before MVP acceptance, test:

1. Database creation.
2. Foreign-key enforcement.
3. All defined relationship cardinalities.
4. Multiple readings per Variant.
5. Multiple transmission associations per reading.
6. Multiple references supporting individual claims.
7. Multiple MeaningInsights per Variant.
8. Arabic text preservation.
9. Search functionality.
10. Full dataset import.
11. Incremental dataset import.
12. Duplicate detection.
13. Failed import rollback.
14. Database migration.
15. Offline application functionality.

## 14. Explicit Non-Goals

The initial database implementation does not require:

- Cloud synchronization.
- Remote database services.
- User accounts.
- Community contributions.
- Audio storage.
- Audio playback.
- Isnad graph visualization.
- AI-generated scholarly assertions.
- Curriculum management.

These must not complicate the initial implementation without a demonstrated requirement.

## 15. Architectural Safeguards

The following principles are mandatory:

1. Variant remains the central domain entity.
2. VariantReading remains distinct from transmission attribution.
3. Qari, Riwayah, and Tariq remain distinct.
4. TransmissionAssociation preserves valid transmission relationships.
5. MeaningInsight remains separate from transmission facts.
6. References must support claim-level provenance.
7. PersonalNotes remain non-authoritative.
8. The system must support all Ten Canonical Readings.
9. Dataset ingestion must be independent of Flutter.
10. Scholarly verification must never be replaced by automated structural validation.

## 16. Review Requirements

Before implementation approval, the following require review:

- Exact field mapping against Domain Model v1.0.
- Relationship cardinalities.
- TransmissionAssociation design.
- Scholarly claim and reference relationships.
- Whether the technical provenance tables adequately preserve claim-level traceability.
- JSON package and manifest design.
- Incremental import and update strategy.
- Arabic search implementation.
- SQLite and Drift compatibility.

Any proposed deviation from the approved Domain Model or Architecture must identify a concrete scholarly or technical requirement.

## 17. Approval Status

Document: Database Schema Specification v1.0

Status: Proposed — Awaiting Copilot and User Review.

No database implementation is authorized by this document alone.

Following approval, the next implementation stage will be:

Database Foundation v1.0

This will include:

- Flutter database integration.
- Drift table definitions.
- Initial migration.
- Foreign-key configuration.
- Database initialization.
- Database tests.

The initial implementation must validate the proposed schema before the larger dataset ingestion pipeline is developed.

---

## Foundational Principle

Variant
↓
Meaning
↓
Understanding

The database exists to preserve the scholarly relationships that make this exploration possible.

One Revelation.
Many Authentic Readings.
Countless Shades of Meaning.
