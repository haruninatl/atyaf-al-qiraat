أطياف القراءات

Database Schema Specification v1.0

Approved Technical Clarifications and Final Closure

Status: APPROVED — CLOSED
Version: 1.0
Architectural Review: Copilot — Approved with Minor Recommendations
Governing Documents:

- Repository Structure v1.0
- Domain Model v1.0
- Architecture v1.0
- Implementation Plan v1.1

These clarifications are part of Database Schema Specification v1.0 and must be read together with its original sections.

18. Transmission Association Clarification

The approved transmission relationship is:

VariantReading
↓
TransmissionAssociation
↓
Tariq
↓
Riwayah
↓
Qari

Tariq is the authoritative transmission identity for a TransmissionAssociation.

Riwayah and Qari must be derived through the established hierarchy rather than stored redundantly in TransmissionAssociation.

The database must not store redundant "qari_id" and "riwayah_id" fields in TransmissionAssociation.

Only verified transmission associations may enter the approved dataset.

No structural redesign is required.

19. Scholarly Claims and Provenance Clarification

The approved provenance model is:

Reference
↓
ScholarlyClaim
↓
Domain Entity

The "scholarly_claims" and "claim_references" structures must be retained.

References must support individual scholarly claims rather than being attached only to Variants as a whole.

The system must support different references for:

- Reading attribution
- Transmission discussions
- Linguistic observations
- Tafsīr discussions
- Other scholarly claims

The database must preserve distinctions between transmission facts, linguistic observations, interpretive commentary, educational summaries, and AI-generated explanations.

Claims must retain their verification status and traceable references wherever available.

Only appropriately approved scholarly content may enter the production scholarly dataset.

20. Dataset Ingestion Independence

The dataset ingestion pipeline must operate independently of the Flutter application.

It must support:

- Source extraction and processing
- Structuring research records
- Structural and relationship validation
- Preparation for scholarly review
- Approved structured dataset production
- Bulk and incremental imports

The mobile application consumes approved scholarly datasets.

It must not perform:

- Source extraction
- Scholarly review
- Dataset construction
- Bulk ingestion processing

The ingestion system must be independently testable and capable of preparing complete approved datasets before the mobile application receives them.

21. Arabic Text and Search Normalization

Original Arabic text is authoritative and must never be overwritten by search normalization.

Example:

Original stored text: "مَالِكِ"

Derived search representation: "مالك"

Search normalization must be treated as a separate derived search layer.

It must never replace or overwrite the original approved scholarly record.

Original Arabic text, tashkīl, orthography, quotations, and source material must remain preserved.

SQLite FTS5 compatibility and Arabic search behavior must be tested against representative datasets during implementation.

22. SQLite and Logical Domain Independence

SQLite is the selected local persistence layer for the initial application.

The logical scholarly data model remains independent of SQLite-specific implementation conveniences and limitations.

Future storage changes must not require redesigning the scholarly model.

23. Dataset Scalability and Repeatable Imports

The ingestion infrastructure must support datasets significantly larger than the initial 10–25 Variant validation sample.

The initial implementation must demonstrate that expansion beyond this validation dataset will not require redesigning the import architecture.

The MVP sample validates the architecture; it is not the long-term population strategy.

The import system must support:

- Bulk dataset imports
- Incremental dataset updates
- Modular dataset packages
- Stable record identifiers
- Duplicate detection
- Relationship validation
- Transactional import safety
- Error reporting
- Repeatable imports without unintended duplication

Large datasets may be processed in manageable technical batches. However, batch size must not dictate the scholarly population workflow or require indefinite manual preparation of small packages.

Record hashes and entity checksums may be considered in the future if demonstrated to be necessary. They are not required in v1.0.

24. Final Approval and Closure

Copilot reviewed Database Schema Specification v1.0 and issued:

APPROVED WITH MINOR RECOMMENDATIONS

All recommendations have been evaluated and incorporated into this specification.

Final document status:

DATABASE SCHEMA SPECIFICATION v1.0 — APPROVED AND CLOSED

No major redesign is required.

The Domain Model remains authoritative. The schema implements the approved scholarly model and does not redefine it.

The following documents remain approved:

Document| Status
Repository Structure v1.0| Approved
Domain Model v1.0| Approved
Architecture v1.0| Approved
Implementation Plan v1.1| Approved
Database Schema Specification v1.0| Approved and Closed

Next phase: Database Foundation v1.0 implementation.

The implementation must conform to this specification and the approved Domain Model.

Foundational Principle

Variant
↓
Meaning
↓
Understanding

One Revelation.
Many Authentic Readings.
Countless Shades of Meaning.

25. Approved Targeted Amendment — Variant-Level Scholarly Claims

Review Status: COPILOT APPROVED

This amendment is limited to adding direct Variant-level subject support to the scholarly_claims structure. It does not reopen or modify any other approved architecture, domain, transmission, provenance, or schema decision.

Direct Variant-level scholarly claims are conceptually valid and technically justified. Examples include claims concerning:

- Identification or classification of a Variant.
- Relationships between multiple attested VariantReadings.
- Linguistic observations concerning a Variant as a whole.
- Scholarly discussions whose subject is the Variant rather than a specific VariantReading, TransmissionAssociation, MeaningInsight, or Rule.

The scholarly_claims subject relationships are therefore:

- variant_id (nullable)
- variant_reading_id (nullable)
- transmission_association_id (nullable)
- meaning_insight_id (nullable)
- rule_id (nullable)

Exactly one subject relationship must be populated for each scholarly_claim record. A claim must not reference multiple subjects simultaneously.

The database implementation must enforce this invariant through database integrity constraints and validation. In SQLite, the exactly-one condition can be expressed as a CHECK constraint that sums the five IS NOT NULL predicates and requires the result to equal 1.

This is a targeted schema amendment only. It does not require changes to the approved Domain Model, Architecture, claim-reference model, transmission hierarchy, or other schema relationships.

All previously approved decisions remain unchanged.

The amendment is part of Database Schema Specification v1.0 and must be applied when implementing the scholarly_claims table.
