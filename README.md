# أطياف القراءات
(Aṭyāf al-Qirāʾāt)

One revelation. Many authentic readings. Countless shades of meaning.

## Mission

أطياف القراءات is a study and exploration platform dedicated to the science of the Qur'anic recitations.

The project focuses on authentic qirāʾah variants and the linguistic, historical, recitational, and interpretive insights they provide.

Rather than presenting the readings as competing alternatives, the project explores how each authentic recitation contributes additional layers of understanding to the Qur'an.

## Core Philosophy

The qirāʾāt are not disagreements.

They are complementary manifestations of the same revelation.

Every authentic variation contributes a unique perspective that enriches understanding of the Qur'an.

## Current Stage

The project has moved beyond the original database-foundation milestones. The current implementation includes the Variant-centered local study interface and the independent dataset-ingestion foundation. Scholarly research dossiers remain provisional until independently reviewed; no research dossier or development-preview fixture is automatically approved for production.

### Implemented foundations

- **Domain and database:** the approved Variant-centered domain model and Drift schema are implemented, including Qur'anic locations, VariantReadings, Qari/Riwayah/Tariq transmission relationships, Rules, References, MeaningInsights, and claim-level scholarly provenance. Schema v6 is active.
- **Dataset ingestion:** the Flutter-independent JSON package contract, schemas, structural validator, and staged import engine are implemented. Validation covers package structure, identifiers, relationships, dependencies, and database preflight. Import approval remains an external scholarly authorization requirement; structural validation is not scholarly approval.
- **Study interface:** the Home, Variant Explorer, search, filters, and Variant Detail experience are implemented. The detail view brings together Qur'anic context, reading forms, transmission information, Meaning Insights, claims, and references.
- **Verification:** CI run [#628](https://github.com/haruninatl/atyaf-al-qiraat/actions/runs/47504620111) passed for the current PR head on 2026-12-05. Flutter static analysis reported no issues and all 211 Flutter tests passed. APK build and publication steps were skipped; this run did not create a release.

### Current work

- Expand source-verified research dossiers while preserving the distinction between transmission evidence, linguistic analysis, tafsīr discussion, and educational synthesis.
- Obtain qualified scholarly review before promoting any candidate reading or meaning claim into an approved production dataset.
- Continue refining the Explorer and Detail experience without displacing the central Variant → Meaning → Understanding hierarchy.

### Important boundaries

- Research dossiers are not production datasets.
- Passing tests and structural validation establish technical consistency, not the authenticity of a reading attribution or scholarly approval.
- No detailed Riwayah or Ṭarīq attribution should be inferred where the locus-specific evidence does not establish it.
- The application is a Qirāʾāt knowledge and study platform, not a general Qur'an reader or Tajwīd application.

The original Database Schema Specification v1.0 (Sections 1–17) is preserved in `docs/database-schema-v1.md`. Approved technical clarifications and amendments (Sections 18–25) are preserved in `docs/database-schema-v1-clarifications.md`. Read both documents together. The Flutter-independent dataset package contract and JSON Schemas are in `data/README.md` and `data/schemas/`.
