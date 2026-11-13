أطياف القراءات

Architecture v1.0


---

Purpose

This document defines the architectural principles and system organization of أطياف القراءات.

The architecture exists to serve the Domain Model.

The architecture must never redefine the Domain Model.

When implementation convenience conflicts with scholarly accuracy, scholarly accuracy takes precedence.


---

Architectural Philosophy

أطياف القراءات is a Qirāʾāt Knowledge Graph.

The application is not primarily:

- A Qur'an Reader
- A Reciter Encyclopedia
- A Tajwīd Trainer

The application is a scholarly exploration environment centered on authentic Qirāʾāt Variants and the linguistic, interpretive, rhetorical, historical, and recitational insights they provide.


---

Architecture Anchor

Variant
↓
Meaning
↓
Understanding

One Revelation.
Many Authentic Readings.
Countless Shades of Meaning.


---

Guiding Principles

Principle 1 — Domain First

The Domain Model governs all implementation decisions.

Implementation must adapt to the domain.

The domain must not be reshaped simply to simplify implementation.


---

Principle 2 — Variant-Centered Design

Variants remain the central object of study.

Students may begin exploration from many valid entry points:

- Qur'anic Locations
- Variants
- Rules
- Qurrāʾ
- Riwāyāt
- Ṭuruq
- Scholarly Sources
- Meaning Themes

However, all major exploration workflows should maintain a navigable connection to the Variant as the central scholarly object.


---

Principle 3 — Scholarly Layer Separation

The architecture must preserve distinctions between:

- Transmission Facts
- Linguistic Analysis
- Interpretive Analysis
- Educational Explanations
- Personal Notes

These layers may interact but must remain distinguishable.


---

Principle 4 — Source Traceability

Students must always be able to distinguish:

- Source Material
- Scholarly Interpretation
- Educational Summaries
- AI-Generated Content

Traceability should be preserved throughout the system.


---

Principle 5 — Progressive Discovery

Complexity should reveal itself gradually.

The beginner should not be overwhelmed.

The advanced student should not be constrained.


---

Architectural Layers

Layer 1 — Scholarly Sources

Purpose:

Represent original source material.

Examples:

- Al-Shāṭibiyyah
- Al-Nashr
- Ṭayyibat al-Nashr
- Tafsīr al-Ṭabarī
- Tafsīr Ibn ʿĀshūr
- Critical Editions
- Manuscripts

Characteristics:

- Authoritative
- Immutable
- Referenceable
- Verifiable

These are the sources from which knowledge is derived.


---

Layer 2 — Research Layer

Purpose:

Store research work derived from source material.

Examples:

- Citations
- Source Extractions
- Quotations
- Verification Notes
- Transcriptions
- Research Commentary

Characteristics:

- Supports scholarly investigation
- Preserves provenance
- Connects source material to structured records

Research records are not application records.


---

Layer 3 — Application Data Layer

Purpose:

Store structured domain entities used throughout the platform.

Examples:

- Variants
- VariantReadings
- Rules
- Meaning Insights
- Ayah Context
- Bounded Qāriʾ Historical Context
- Scholarly Claims and their References
- References
- Reciters
- Riwayat
- Turuq

Characteristics:

- Structured
- Curated
- Versioned
- Approved for application use

Application data is produced through research and verification.


---

Layer 4 — Knowledge Graph Layer

Purpose:

Maintain relationships between domain entities.

Examples:

Variant ↔ Rule

Variant ↔ Meaning Insight

Variant ↔ Reference

Variant ↔ Personal Note

VariantReading ↔ TransmissionAssociation

The Knowledge Graph is a logical architecture.

It does not imply the use of a dedicated graph database.

Version 1 may be implemented using a relational database with explicit relationships and junction tables.


---

Layer 5 — Application Layer

Purpose:

Provide study, exploration, and research workflows.

Examples:

- Variant Explorer
- Search
- Rule Explorer
- Reciter Explorer
- Research Tools


---

Layer 6 — Presentation Layer

Purpose:

Present information clearly and consistently.

Responsible for:

- User Interface
- Navigation
- Accessibility
- Visual Identity
- Search Experience

This layer must not contain scholarly logic.


---

Data Ownership

Authoritative Data

Examples:

- Canonical Readings
- Transmission Relationships
- References
- Scholarly Quotations

Requirements:

- Verifiable
- Versioned
- Traceable


---

Interpretive Data

Examples:

- Linguistic Analysis
- Meaning Insights
- Educational Explanations

Requirements:

- Attributed
- Reviewable
- Distinguishable from source material


---

User Data

Examples:

- Notes
- Collections
- Bookmarks
- Study Tags

Requirements:

- Separate from authoritative data
- User-owned
- Non-authoritative


---

Transmission Architecture

Transmission relationships must preserve scholarly integrity.

The application must not permit arbitrary transmission combinations.

To preserve context, VariantReadings connect through a TransmissionAssociation model.

Example:

Variant
│
└── VariantReading
│
└── TransmissionAssociation
├── Qirāʾah
├── Riwāyah
├── Ṭarīq
└── Wajh (future)

This ensures:

- Ṭuruq remain associated with the correct Riwāyāt.
- Riwāyāt remain associated with the correct Qirāʾāt.
- Invalid transmission paths cannot be created accidentally.

This preserves scholarly accuracy within implementation.


---

Scholarly Claims & Provenance

A single Variant may support multiple independent claims.

Examples:

- A transmission claim
- A linguistic observation
- A rhetorical observation
- A tafsīr implication
- An educational summary

These claims may require different sources.

The architecture must therefore support claim-level provenance.

Conceptually:

Reference
↓
Claim
↓
Domain Entity

Claims may connect to:

- Variant
- VariantReading
- Ayah
- Qāriʾ
- Rule
- Meaning Insight
- TransmissionAssociation

Claim verification and report grading are separate concerns.

Verification concerns the platform's review of whether a claim accurately represents its cited source, has appropriate attribution and documentation, and is suitable for inclusion.

Report grading concerns scholarly assessment of the report itself, including its authenticity, reliability, or source-specific classification. Where available, preserve the assessment, the scholar or authority responsible, its supporting source, and differing assessments.

An Approved claim does not establish that a report it describes is authentic or strong. Conversely, a source's grading of a report does not automatically mean the platform's claim has been reviewed and approved.

These two kinds of status must never be collapsed into one field or treated as interchangeable.

For a report concerning multiple āyāt, use One Claim per Ayah: each Ayah-specific contextual assertion is represented by its own claim and references. Claims may derive from the same underlying report. The technical representation of shared report identity is deferred to schema review.

This prevents references from becoming detached from the specific assertions they support and preserves the distinction between source assessment and platform verification.

---

Scholarly Claims & Provenance

A single Variant may support multiple independent claims.

Examples:

- A transmission claim
- A linguistic observation
- A rhetorical observation
- A tafsīr implication
- An educational summary

These claims may require different sources.

The architecture must therefore support claim-level provenance.

Conceptually:

Reference
↓
Claim
↓
Domain Entity

Claims may connect to:

- Variant
- VariantReading
- Rule
- Meaning Insight
- TransmissionAssociation

This prevents references from becoming detached from the specific assertions they support.


---

Initial Navigation Structure

Explore

Primary entry point.

Contains:

- Variant Explorer
- Search
- Featured Studies


---

Study

Focused learning environment.

Contains:

- Rules
- Categories
- Meaning Themes


---

Transmission

Historical and recitational context.

Contains:

- Qurrāʾ
- Bounded historical context relevant to canonical Qurrāʾ and their transmission
- Riwāyāt
- Ṭuruq
- Transmission Networks

Qāriʾ historical context is limited to information directly relevant to understanding the history, transmission, or scholarly standing of the canonical Qirāʾah. This does not establish a general biography encyclopedia or unrestricted historical-person graph.

Historical-biographical claims must remain distinguishable from established transmission facts.


---

Research

Advanced investigation.

Contains:

- References
- Sources
- Research Records
- Scholarly Commentary


---

Variant Explorer Architecture

The Variant Explorer is the core feature of the platform.

Every Variant page should provide:

Qur'anic Context

- Surah
- Ayah
- Location
- Relevant Ayah Context, including sourced revelation context, historical context, and tafsīr discussion

Ayah Context may inform the surrounding context of multiple Variants at the same Ayah. It does not by itself establish a meaning implication for a particular Variant. A connection between an Ayah-level tafsīr discussion and a specific reading difference must be supported by an explicit source; Variant-specific implications remain in Meaning Insights.

Variant Readings

- Reading Forms
- Transmission Context

Rules

- Relevant Qirāʾāt Principles

Meaning Insights

- Linguistic
- Morphological
- Syntactic
- Rhetorical
- Tafsīr
- Educational

References

- Citations
- Quotations
- Supporting Sources

Personal Layer

- Notes
- Reflections
- Tags


---

Search Architecture

Search should support:

- Ayah
- Variant
- VariantReading
- Rule
- Reciter
- Riwāyah
- Ṭarīq
- Reference

Future Search:

- Meaning Themes
- Morphology
- Balāghah
- Tafsīr Topics


---

Offline-First Architecture

Version 1 should operate locally.

The application must be capable of functioning without an internet connection for ordinary study, exploration, and search.

Requirements:

- Local structured storage
- Local relationship queries
- Local search indexing
- Local browsing of curated datasets

Online connectivity may enhance functionality but should not be required for core study workflows.

Dataset updates should be versioned and distributed independently from application updates where practical.


---

Scalability Strategy

Version 1:

- Local-first
- Curated dataset
- Manual scholarly review

Version 2:

- Larger datasets
- Expanded research workflows

Version 3:

- Advanced graph navigation
- Research workspaces
- Scholarly collaboration

Growth should occur through extension rather than redesign.


---

Architectural Stability Rules

Do not redesign the domain model merely to simplify implementation.

Do not collapse scholarly distinctions.

Do not merge:

- Variant
- VariantReading
- Rule
- Meaning Insight
- Reference
- TransmissionAssociation

into a generalized content model.

Explicit scholarly structure is preferred over implementation convenience.

Variant remains the central entity throughout the life of the platform.


---

Future Architecture Candidates

Not part of Version 1.

Potential additions:

- Audio Library
- Transmission Maps
- Isnād Visualization
- Curriculum Engine
- Source Comparison Tools
- Scholar Commentary Layer
- Research Workspaces


---

Final Principle

Every architectural decision should support the student's ability to explore authentic variants and understand the additional linguistic, interpretive, rhetorical, and conceptual insights they may contribute.

Variant
↓
Meaning
↓
Understanding

One Revelation.
Many Authentic Readings.
Countless Shades of Meaning.
