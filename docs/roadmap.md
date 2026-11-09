أطياف القراءات

Implementation Plan v1.1

Revised for Technical and Architectural Review

---

1. Purpose

This document translates:

- Repository Structure v1.0
- Domain Model v1.0
- Architecture v1.0

into a practical implementation roadmap.

This document does not redefine architecture.

This document implements architecture.

When conflicts arise:

Domain Model
↓
Architecture
↓
Implementation

Implementation must always adapt to the layers above it.

---

2. MVP Objective

Build the smallest possible application that successfully demonstrates the central philosophy:

Variant
↓
Meaning
↓
Understanding

The first version is not intended to represent the complete science of Qirāʾāt.

It exists to validate the domain model, data architecture, scholarly presentation, and technical implementation approach.

The MVP must demonstrate that the platform can accommodate authentic reading differences, their transmission relationships, associated scholarly evidence, and meaningful linguistic or interpretive insights.

---

3. Version 1 Goals

Version 1 must allow a student to:

- Browse Variants.
- View Variant Readings.
- View Transmission Information.
- View Meaning Insights.
- View References.
- Search the dataset.

All functionality must operate locally.

No additional functionality is required for the initial MVP.

---

4. Technology Stack

Frontend

Flutter

Reason:

- Android-first development.
- Cross-platform capability.
- Mature ecosystem.
- Strong local application support.

Local Database

SQLite

Accessed through:

Drift

Reason:

- Strong typing.
- Database migrations.
- Relationship support.
- Offline-first operation.

State Management

Riverpod

Reason:

- Predictable state management.
- Testability.
- Separation of concerns.
- Scalability.

Search

Local Full-Text Search.

Version 1:

SQLite search capabilities, with FTS5 subject to platform compatibility verification.

Future:

Dedicated search indexing if required.

Arabic search must accommodate appropriate normalization of tashkīl and orthographic variations without modifying original scholarly text.

Data Format

JSON

Purpose:

- Seed data.
- Structured datasets.
- Bulk imports.
- Incremental updates.
- Dataset versioning.
- Data exchange between research and application systems.

JSON datasets must remain independent of Flutter UI components.

---

5. Local-First Requirement

Version 1 must function without internet access.

Students must be able to:

- Browse Variants.
- Search Variants.
- Read Meaning Insights.
- Explore References.
- View Transmission Information.

without network connectivity.

Internet access is an enhancement, not a requirement.

All essential scholarly content must be available locally.

---

6. Initial Domain Implementation Order

The implementation order must follow the established Domain Model.

Phase 1 — Core Variant Structure

Entities:

- Ayah
- Variant
- VariantReading

Purpose:

Establish the central Variant Explorer.

Phase 2 — Transmission Structure

Entities:

- Qari
- Riwayah
- Tariq
- TransmissionAssociation

Purpose:

Represent the transmission relationships associated with Variant Readings.

The database must support appropriate multiple transmission associations without unnecessarily duplicating underlying VariantReading records.

Relationship cardinalities must be verified against Domain Model v1.0.

Phase 3 — Scholarly References

Entity:

- Reference

Purpose:

Support scholarly provenance and traceability.

References must be capable of supporting individual scholarly claims, including reading attributions, transmission facts, linguistic observations, and Meaning Insights.

Phase 4 — Meaning Layer

Entity:

- MeaningInsight

Purpose:

Present the linguistic, interpretive, rhetorical, and conceptual insights associated with Variants.

The implementation must distinguish:

- Transmission facts.
- Linguistic observations.
- Tafsīr implications.
- Educational summaries.
- AI-generated explanations.

These categories must not be conflated.

Phase 5 — Rules

Entity:

- Rule

Purpose:

Support relationships between established Qirāʾāt rules and relevant Variants.

Rule functionality is not mandatory for initial MVP acceptance.

Phase 6 — Personal Study Features

Entity:

- PersonalNote

Purpose:

Allow students to maintain personal study notes.

PersonalNote is deferred beyond the initial MVP.

---

7. MVP Dataset

Initial validation dataset:

10–25 carefully curated Variants.

This is a development and validation sample only.

It does NOT establish the long-term data population strategy.

Requirements:

- Multiple VariantReadings.
- Multiple TransmissionAssociations.
- At least one Meaning Insight.
- At least one Reference.
- Verifiable scholarly provenance.
- Structurally valid relationships.

The objective is to validate the domain model, database relationships, scholarly presentation, and import pipeline.

The initial dataset must not become a limitation on future expansion.

---

8. Long-Term Dataset Population Strategy

This is a foundational technical requirement.

The platform is intended to support all Ten Canonical Readings and their associated transmission relationships.

Populating the complete dataset through indefinite manual entry and repeated small imports is not a feasible long-term strategy.

The system must therefore support scalable dataset ingestion from the beginning.

Dataset Ingestion Pipeline

Scholarly Sources
↓
Source Extraction and Processing
↓
Structured Research Records
↓
Automated Structural Validation
↓
Scholarly Review and Approval
↓
Approved Structured Datasets
↓
Bulk or Incremental Import
↓
SQLite Database
↓
Flutter Application

Required Capabilities

The ingestion system must support:

1. Bulk dataset imports.
2. Incremental dataset updates.
3. Modular datasets organized by appropriate scholarly or structural groupings.
4. Stable identifiers across datasets and database records.
5. Duplicate detection.
6. Relationship validation.
7. JSON schema validation.
8. Provenance tracking.
9. Version control.
10. Safe updates to existing records.
11. Import error reporting.
12. Rejection or quarantine of invalid and unapproved records.
13. Repeatable imports without unintended duplication.

Separation of Responsibilities

Dataset ingestion must operate independently of the Flutter application.

Research, extraction, validation, approval, and dataset preparation should be possible without running the Android application.

The mobile application should consume approved structured datasets rather than function as a data-entry or research-processing environment.

Scholarly Verification Requirement

Automation may assist with:

- Source extraction.
- Text processing.
- Record structuring.
- Duplicate detection.
- Relationship checking.
- Data validation.
- Import preparation.

Automation must not independently establish the authenticity of a Qirāʾāt attribution or present unverified interpretations as established scholarly positions.

Scholarly review and approval remain separate requirements.

---

9. MVP Screens

Screen 1 — Home

Purpose:

Application entry point.

Functions:

- Search.
- Explore Variants.
- Continue Studying.

Screen 2 — Variant Explorer

Purpose:

Browse Variants.

Functions:

- List Variants.
- Filter Variants.
- Open Variant Details.

Screen 3 — Variant Detail

Purpose:

Primary scholarly study screen.

Sections:

- Qur'anic Context.
- Variant Readings.
- Transmission Information.
- Meaning Insights.
- References.

Rules may be presented when available, but are not required for MVP acceptance.

Personal Notes are deferred.

---

10. Data Flow and Repository Responsibilities

Data Flow

Scholarly Source
↓
Research Record
↓
Scholarly Verification
↓
Approved Application Record
↓
JSON Dataset
↓
Schema and Relationship Validation
↓
SQLite Database
↓
Flutter UI

Data must never bypass validation and enter the approved application dataset directly.

research/

Stores:

- Source extraction.
- Citation work.
- Verification notes.
- Research commentary.
- Scholarly review records.

Research material is not automatically application data.

data/

Stores:

- Structured entities.
- Seed datasets.
- JSON schemas.
- Curated records.
- Dataset manifests.
- Validation specifications.
- Versioned dataset releases.

Used by the application import pipeline.

mobile/

Contains:

- Flutter implementation.
- Database integration.
- Repository and data-access layers.
- Search.
- State management.
- UI.

No scholarly source material should originate in mobile application components.

---

11. Initial Database Candidates

Version 1 database candidates:

- ayahs
- variants
- variant_readings
- qaris
- riwayat
- turuq
- transmission_associations
- references
- meaning_insights

Future candidates:

- rules
- personal_notes

Terminology and entity relationships must remain consistent with Domain Model v1.0.

Final schema design occurs after technical specification and architectural review.

---

12. Database and Data Integrity Requirements

The implementation must support:

- Stable record identifiers.
- Foreign-key integrity.
- Appropriate relationship cardinalities.
- Versioned database migrations.
- Structured import validation.
- Duplicate detection.
- Provenance preservation.
- Arabic text preservation.
- Safe dataset updates.

Original Arabic text, tashkīl, orthography, and source quotations must remain intact.

Search normalization must never overwrite the original scholarly record.

---

13. Acceptance Criteria

Version 1 is successful when a user can:

1. Open the application.
2. Browse a curated set of authentic Variants.
3. View multiple VariantReadings.
4. View transmission context.
5. View Meaning Insights.
6. View supporting References.
7. Search the dataset.

All functionality must operate locally.

Additionally, the underlying implementation must demonstrate:

- Valid database relationships.
- Successful JSON dataset import.
- Structural and relationship validation.
- Stable record identity.
- Repeatable imports without unintended duplication.
- Preservation of scholarly provenance.

The initial ingestion process must demonstrate a foundation that can be expanded beyond the MVP dataset.

---

14. Explicit Non-Goals

Version 1 does NOT require:

- Audio playback.
- Cloud accounts.
- User synchronization.
- Community features.
- Isnad visualization.
- Maps.
- Curriculum systems.
- AI-generated scholarship.
- Complete Qur'an coverage.
- Personal study notes.

These remain future candidates.

---

15. Future Milestones

Version 2 — Dataset Expansion

- Expanded datasets.
- More references.
- More Variants.
- Improved search.
- Scalable dataset ingestion.
- Additional validation and research workflows.

Version 3 — Advanced Transmission Exploration

- Audio layer.
- Transmission visualization.
- Maps.
- Research workspaces.

Version 4 — Advanced Scholarly Environment

- Cross-reference exploration.
- Deep knowledge graph navigation.
- Expanded scholarly research capabilities.

These milestones remain subordinate to the central purpose of the platform.

---

16. Implementation Anchor

Every implementation decision must support:

Variant
↓
Meaning
↓
Understanding

One Revelation.
Many Authentic Readings.
Countless Shades of Meaning.

---

17. Review and Approval Status

Document: Implementation Plan v1.1

Status: Proposed revision — awaiting Copilot architectural review and user approval.

This document does not authorize database implementation or supersede Domain Model v1.0 or Architecture v1.0.

The next technical deliverable, following approval:

Database Schema Specification v1.0

This specification must include both the production database design and the requirements necessary to support scalable dataset ingestion.

All technical decisions must preserve the central role of the Variant and the scholarly integrity of the platform.