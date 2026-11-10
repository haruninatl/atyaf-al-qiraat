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

Database Foundation v1.0 — Stage 5: Scholarly Structure — complete; Stage 6: Dataset Ingestion — contract established

- Stage 0 (Domain Verification): complete.
- Stage 1 (Repository & Dependency Verification): complete. Flutter/Android environment verification, dependency resolution, static analysis, and tests passed in [CI run 42743704150](https://github.com/haruninatl/atyaf-al-qiraat/actions/runs/42743704150). Android release signing is not configured, so APK publishing was skipped.
- Stage 2 (Database Initialization): complete. Drift code generation, Flutter analysis, and database initialization tests passed in [CI run 42746165645](https://github.com/haruninatl/atyaf-al-qiraat/actions/runs/42746165645). Android release signing is not configured, so APK publishing was skipped.
- Stage 3 (Core Tables): implementation and verification complete. Ayah, Variant, and VariantReading are implemented under the approved Database Schema Specification v1.0. Drift generation, Flutter analysis, and tests passed in [CI run 42749160038](https://github.com/haruninatl/atyaf-al-qiraat/actions/runs/42749160038).
- Stage 4 (Transmission Tables): implementation and verification complete. Qari, Riwayah, Tariq, and TransmissionAssociation are implemented; Drift generation, Flutter analysis, and tests passed in [CI run 42749721945](https://github.com/haruninatl/atyaf-al-qiraat/actions/runs/42749721945).
- Stage 5 (Scholarly Structure): implementation and verification complete. Rules, Variant–Rule relationships, References, MeaningInsights, ScholarlyClaims, and ClaimReferences are implemented. Drift generation, Flutter analysis, and the full Flutter test suite passed in [CI run 42751426167](https://github.com/haruninatl/atyaf-al-qiraat/actions/runs/42751426167). Android release signing is not configured, so APK build and publication were skipped.

The original Database Schema Specification v1.0 (Sections 1–17) is preserved in `docs/database-schema-v1.md`. Approved technical clarifications and amendments (Sections 18–25) are preserved in `docs/database-schema-v1-clarifications.md`. Read both documents together. The initial Flutter-independent dataset package contract and JSON Schemas are in `data/README.md` and `data/schemas/`.
