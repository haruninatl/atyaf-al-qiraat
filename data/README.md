# Dataset Ingestion

This directory contains the Flutter-independent contract for approved application datasets.

## Package layout

Each release is a directory containing a manifest and one JSON array per included entity:

```text
data/
  schemas/
    manifest.schema.json
    entities.schema.json
  packages/
    <dataset-id>/
      manifest.json
      ayahs.json
      variants.json
      variant_readings.json
      qaris.json
      riwayat.json
      turuq.json
      transmission_associations.json
      rules.json
      variant_rules.json
      references.json
      meaning_insights.json
      scholarly_claims.json
      claim_references.json
```

Only files named by the manifest's `included_entities` are part of a package. A package may contain a complete dataset or a modular/incremental update. Relationship identifiers must resolve against the combined import state (existing database plus the package), not against array positions or display names.

## Contract rules

- `manifest.schema.json` validates package metadata.
- `entities.schema.json` defines the record shape for every implemented scholarly entity.
- IDs are stable, non-empty strings. Dataset authors must preserve them across releases.
- JSON is UTF-8. Arabic source text, tashkīl, orthography, and quotations are preserved exactly.
- Optional database columns may be omitted or represented as JSON null. Required columns must be present and non-null.
- `scholarly_claims` must identify exactly one subject: Variant, VariantReading, TransmissionAssociation, MeaningInsight, or Rule.
- The transmission hierarchy remains VariantReading → TransmissionAssociation → Tariq → Riwayah → Qari. Riwayah and Qari are not duplicated on a transmission association.
- `variant_rules` records connect Variants and Rules using their stable IDs.
- A dataset checksum, when supplied, is package-level metadata. Per-record hashes are not required in v1.0.

## Validator usage

See [VALIDATION.md](VALIDATION.md) for installation, CLI commands, incremental relationship checks, and the validator's explicit limitations.

## Validation boundary

JSON Schema validation proves only that package metadata and records conform to the structural contract. Separate validation must check identifier uniqueness, foreign-key relationships, dependencies, duplicate records, and import safety.

Structural validity does **not** establish the authenticity of a reading, transmission attribution, scholarly claim, or interpretation. Scholarly verification and approval remain independent requirements. A package marked approved must be produced through the project's scholarly review process; the validator must not grant approval.

No scholarly dataset is included in this contract commit. Do not populate records with invented or unverified content.
