أطياف القراءات

Domain Model v1


---

Purpose

أطياف القراءات is a Qirāʾāt Knowledge Graph designed to help students explore, understand, and research authentic Qur'anic recitational variants.

The platform is not primarily:

- A Qur'an reader
- A Reciter encyclopedia
- A Tajwīd trainer

The platform is a scholarly environment centered on the study of authentic Qirāʾāt variants and the linguistic, interpretive, rhetorical, historical, and recitational insights they provide.


---

Core Philosophy

Every authentic qirāʾah contributes an additional shade of meaning to the Qur'an.

The purpose of the platform is to help students discover and understand those shades.

Authentic readings should be presented as complementary manifestations of the same revelation rather than as competing alternatives.


---

Project Anchor

One Revelation. Many Authentic Readings. Countless Shades of Meaning.


---

Core Conceptual Hierarchy

Variant
↓
Meaning
↓
Understanding


---

Core Architectural Hierarchy

Variant
↓
VariantReading
↓
Transmission

Supporting Objects and Context Layers

- Ayah
- Ayah Context
- Bounded Qāriʾ Historical Context
- Rule
- Meaning Insight
- Scholarly Claim
- Reference
- Personal Note


---

Central Domain Entity

Variant

Definition

A Variant represents an authentic, documented difference between two or more attested forms of Qur'anic recitation occurring at a specific Qur'anic location.

The Variant is the central entity of the platform.

All major features ultimately connect to Variants.

Purpose

A Variant exists to represent the difference being studied.

A Variant exists independently of:

- Scholarly explanations
- Tafsīr discussions
- Linguistic analysis
- Educational summaries
- Personal notes

These may reference the Variant but do not define it.

Architectural Principle

A Variant exists independently of any explanatory framework.

Transmission facts, recitation rules, linguistic analysis, tafsīr implications, meaning insights, references, and personal notes all relate to the Variant but are not the Variant itself.

This separation must always be preserved.

Examples

مالك ↔ ملك

وأوصى ↔ ووصى

Required Attributes

- Variant ID
- Surah
- Ayah
- Location within Ayah
- Variant Type
- Status
- Canonical Classification

Optional Attributes

- Summary
- Educational Overview
- Tags
- Research Notes

Future Attributes

- Difficulty Level
- Curriculum Placement
- Study Recommendations


---

VariantReading

Definition

A VariantReading represents an individual attested reading form associated with a Variant.

A Variant may contain multiple VariantReadings.

Purpose

To model specific reading forms transmitted through particular recitational traditions.

Example

Variant:

مالك ↔ ملك

VariantReadings:

مالك

ملك

Required Attributes

- Reading ID
- Variant ID
- Arabic Form
- Orthographic Form
- Verification Status

Optional Attributes

- Pronunciation Notes
- Audio References
- Observations

Future Attributes

- Teaching Demonstrations
- Recitation Samples
- Waveform References

Relationships

A VariantReading may be associated with:

- Qirāʾah
- Riwāyah
- Ṭarīq
- Wajh

A VariantReading must not assume only a single transmission association.


---

Ayah

Definition

An Ayah provides Qur'anic context for one or more Variants.

The Ayah provides location.

The Variant remains the primary object of study.

Required Attributes

- Surah Number
- Ayah Number
- Uthmani Text

Relationship

One Ayah may contain many Variants.


---


Ayah Context

Definition

Ayah Context records sourced contextual material relevant to understanding an Ayah. It is a supporting context layer and does not displace the Variant as the primary object of study.

Categories

- Revelation Context, including Asbāb al-Nuzūl and reports related to revelation
- Historical Context
- Tafsīr Discussion

Requirements

- Ayah Context may be relevant to multiple Variants within the same Ayah.
- Ayah Context does not define a Variant and does not automatically establish a semantic implication for any Variant.
- A Tafsīr discussion about an Ayah must not be presented as explaining a specific reading difference unless a source explicitly establishes that connection.
- Variant-specific linguistic, rhetorical, and interpretive implications remain represented through Meaning Insights.
- Preserve source attribution, provenance, differences in report assessment, and differences in scholarly interpretation.
- Disputed or weak reports must not be presented as established historical facts.
- AI-generated explanations must be identified as AI-generated and must not be represented as established scholarly positions without verification.

Ayah remains the Qur'anic location and surrounding context. Variant remains the central object of investigation.


---

Rule

Definition

A recurring principle of Qirāʾāt which may explain one or more Variants.

Rules are distinct from Variants.

Not every Variant is a Rule.

Examples

- Idghām
- Imālah
- Naql
- Hamzah Treatment
- Madd

Relationship

Many Rules may relate to many Variants.


---

Reciter (Qāriʾ)

Definition

A canonical Imam of Qirāʾah transmission.

Examples

- Nāfiʿ
- Ibn Kathīr
- Abū ʿAmr
- ʿĀṣim

Relationship

One Reciter may have multiple Riwāyāt.


---


Bounded Qāriʾ Historical Context

Purpose

A Qāriʾ may have relevant historical and biographical context that helps students understand the history, transmission, and scholarly standing of the canonical Qirāʾah.

Permitted Context

- Historical period
- Geographical setting
- Teachers and scholarly influences
- Students and transmission relationships, where reliably documented
- Historical standing and scholarly reputation
- Other biographical information directly relevant to the transmission or historical understanding of the canonical Qirāʾah

Scope Boundaries

- This context is supporting material, not an independent biographical study domain or reciter encyclopedia.
- It must not create a generalized historical-person database or unrestricted teacher-student graph.
- Historical information about transmitters beyond the canonical Qurrāʾ is outside the current scope unless separately justified and approved.
- Preserve the distinction between Qirāʾah, Qāriʾ, Riwāyah, and Ṭarīq.
- The Qāriʾ is the historical Imam of a Qirāʾah. A Riwāyah is a transmission from a Qāriʾ; it is not a biographical subject.
- Historical-biographical claims must remain distinguishable from established transmission facts.

The existing transmission hierarchy is unchanged:

VariantReading → TransmissionAssociation → Ṭarīq → Riwāyah → Qāriʾ

This context must support understanding of Variants and their transmission, not compete with Variant exploration.


---

Riwayah

Definition

A transmission from a specific Qāriʾ.

Examples

- Warsh
- Qālūn
- Ḥafṣ
- Shuʿbah

Relationship

One Riwāyah may contain multiple Ṭuruq.


---

Tariq

Definition

A transmission route within a Riwāyah.

Scholarly Requirement

The distinctions between:

- Qirāʾah
- Riwāyah
- Ṭarīq
- Wajh

must always be preserved.

These terms must never be collapsed into generic categories.


---

Meaning Insight

Definition

A scholarly or educational observation connected to a Variant.

Meaning Insights do not define the Variant.

They describe possible implications or understandings associated with it.

Categories

- Linguistic
- Morphological
- Syntactic
- Rhetorical
- Tafsīr
- Educational

Requirements

Multiple Meaning Insights may coexist.

Multiple scholarly viewpoints must be supported simultaneously.

Where scholars differ, those differences should be preserved rather than merged into a single explanation.

Not every Variant produces a distinct semantic implication.

AI-generated insights must always be identified as AI-generated.

AI-generated insights must never be presented as established scholarly positions without verification.


---


Scholarly Claims: Verification and Report Grading

A scholarly claim is a documented assertion associated with a domain subject and supported by one or more references. Claim verification and the grading of a report cited by that claim are separate concepts.

Verification

Verification concerns the platform's scholarly record: whether a claim accurately represents its source, has appropriate attribution and documentation, and has been reviewed for inclusion.

Illustrative verification statuses include:

- Unreviewed
- Under Review
- Approved
- Rejected
- Superseded

An Approved claim means that the platform has reviewed the claim as a representation of its cited source. It does not, by itself, establish that a report cited by the claim is authentic or strong.

Report Grading

Report Grading concerns scholarly assessment of the report itself, such as its authenticity, reliability, or source-specific classification.

Where available, preserve:

- The grading or assessment
- The scholar or authority making the assessment
- The supporting source
- Differing scholarly assessments

Requirements

- Verification status must never be used as a substitute for report grading.
- A claim may be Approved because it accurately represents a source even when the report discussed by that source is weak or disputed.
- A claim may remain Under Review even when a source grades the report authentic.
- Different scholarly assessments of the same report must be preserved rather than collapsed into one platform status.
- The platform must distinguish the accuracy and review status of its own claim from the scholarly assessment of the report described by that claim.



Multi-Ayah Revelation Reports

One Claim per Ayah

When a single revelation-related report concerns multiple āyāt, represent the contextual assertion for each Ayah as a separate scholarly claim.

Each claim must:

- Identify the specific Ayah to which it applies
- Preserve the references supporting that Ayah-specific claim
- Retain the distinction between the Ayah context and any Variant-specific Meaning Insight

Separate Ayah claims may derive from the same underlying report. The technical representation of a shared underlying report identity is deferred to a future schema review and is not prescribed by this Domain Model clarification.


---

Reference

Definition

A source supporting a transmission fact, scholarly analysis, or explanation.

Examples

- Al-Shāṭibiyyah
- Al-Nashr
- Ṭayyibat al-Nashr
- Tafsīr al-Ṭabarī
- Tafsīr Ibn ʿĀshūr

Required Attributes

- Title
- Author
- Citation
- Source Location
- Verification Status

Optional Attributes

- Arabic Quotation
- Translation
- Commentary


---

Personal Note

Definition

User-created study material associated with Variants.

Personal Notes are never authoritative scholarly content.

Examples

- Personal reflections
- Study observations
- Balāghah notes
- Memory aids
- Research ideas


---

Entity Relationships

Ayah
│
└── Variant
│
├── VariantReading
├── Meaning Insight
├── Reference
├── Personal Note
└── Rule

VariantReading
│
├── Qirāʾah
├── Riwāyah
├── Ṭarīq
└── Wajh


---

Cardinalities

- Ayah → One to Many Variants
- Variant → One to Many VariantReadings
- Variant → One to Many Meaning Insights
- Variant → One to Many References
- Variant → One to Many Personal Notes
- Variant ↔ Many-to-Many Rules
- Qāriʾ → One to Many Riwāyāt
- Riwāyah → One to Many Ṭuruq
- VariantReading ↔ Many-to-Many Transmission Associations


---

Mermaid Entity Relationship Diagram

erDiagram  
  
    AYAH ||--o{ VARIANT : contains  
  
    VARIANT ||--o{ VARIANT_READING : has  
    VARIANT ||--o{ MEANING_INSIGHT : explains  
    VARIANT ||--o{ REFERENCE : supported_by  
    VARIANT ||--o{ PERSONAL_NOTE : annotated_by  
  
    VARIANT }o--o{ RULE : related_to  
  
    RECITER ||--o{ RIWAYAH : transmits  
    RIWAYAH ||--o{ TARIQ : contains  
  
    VARIANT_READING }o--o{ RIWAYAH : associated_with  
    VARIANT_READING }o--o{ TARIQ : associated_with


---

Architecture Stability

Domain entities must remain stable.

When introducing new functionality, prefer extending existing domain entities rather than replacing them.

Do not redesign the domain model merely to simplify implementation.

Scholarly accuracy takes precedence over implementation convenience.

Variant remains the central domain entity throughout project evolution.


---

Open Questions

- How should Wujūh be modeled?
- Should Meaning Insights support scholarly weighting?
- How should audio transmission chains be represented?
- Should Rules support hierarchical relationships?
- How should Variant Types be standardized?


---

Future Extensions

- Audio Library
- Transmission Trees
- Geographic Spread Maps
- Scholar Profiles
- Curriculum Paths
- Research Workspaces
- Advanced Search
- Variant Collections


---

Domain Anchor

Variant
↓
Meaning
↓
Understanding

One Revelation. Many Authentic Readings. Countless Shades of Meaning.