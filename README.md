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

Database Foundation v1.0 — Stage 3: Core Tables

- Stage 0 (Domain Verification): complete.
- Stage 1 (Repository & Dependency Verification): complete. Flutter/Android environment verification, dependency resolution, static analysis, and tests passed in [CI run 42743704150](https://github.com/haruninatl/atyaf-al-qiraat/actions/runs/42743704150). Android release signing is not configured, so APK publishing was skipped.
- Stage 2 (Database Initialization): complete. Drift code generation, Flutter analysis, and database initialization tests passed in [CI run 42746165645](https://github.com/haruninatl/atyaf-al-qiraat/actions/runs/42746165645). Android release signing is not configured, so APK publishing was skipped.
- Stage 3 (Core Tables): underway. Implementation is limited to Ayah, Variant, and VariantReading, following the approved Database Schema Specification v1.0.

The database schema's approved Variant-level scholarly claim subject amendment is recorded in `docs/database-schema-v1-clarifications.md`.
