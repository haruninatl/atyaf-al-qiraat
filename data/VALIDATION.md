# Dataset Validation CLI

The validator is a Python tool under \`tools/dataset_ingestion/\`. It is independent of Flutter and does not write to SQLite.

## Requirements

- Python 3.12 (the CI version; compatible Python 3 versions may also work)
- Dependencies in \`tools/dataset_ingestion/requirements.txt\`

Install from the repository root:

\`\`\`bash
python -m pip install -r tools/dataset_ingestion/requirements.txt
\`\`\`

## Validate a package

A package directory contains \`manifest.json\` and one JSON array file for each entity named in \`manifest.included_entities\`.

From the repository root:

\`\`\`bash
python -m tools.dataset_ingestion.atyaf_dataset.cli data/packages/<dataset-id>
\`\`\`

Alternatively, run the module from the package directory:

\`\`\`bash
cd tools/dataset_ingestion
python -m atyaf_dataset.cli ../../data/packages/<dataset-id> --schema-dir ../../data/schemas
\`\`\`

A successful result means only that the package passed the structural checks implemented by this tool. It is not a scholarly endorsement or authenticity determination.

## Incremental package validation

Relationships may refer to records already present in the target import state. Supply those identifiers using a JSON file whose keys are entity names and whose values are arrays of IDs:

\`\`\`json
{
  "ayahs": ["existing-ayah-id"],
  "variants": ["existing-variant-id"]
}
\`\`\`

Then pass the file to the CLI:

\`\`\`bash
python -m tools.dataset_ingestion.atyaf_dataset.cli data/packages/<dataset-id> --existing-state existing-ids.json
\`\`\`

This option only allows relationship resolution against explicitly supplied IDs. It does not read the application database, perform an import, or decide whether an existing record may be updated.

Dependencies declared in the manifest must also be made available explicitly:

\`\`\`bash
python -m tools.dataset_ingestion.atyaf_dataset.cli data/packages/<dataset-id> --available-dependency base-dataset
\`\`\`

Repeat \`--available-dependency\` for each dependency that is available to the importing environment.

## Checks performed

- Manifest JSON Schema validation.
- Entity record JSON Schema validation.
- Manifest record counts for included entities.
- Duplicate entity IDs within each package entity file.
- Duplicate composite keys for \`variant_rules\` and \`claim_references\`.
- Foreign-key relationship resolution within the package or supplied existing-state IDs.
- Manifest dependency availability.
- Exactly-one-subject validation for scholarly claims, as part of the entity schema.

The validator exits with status 0 on success, 1 when package validation fails, and 2 when the optional existing-state input cannot be read.

## Explicit non-goals

The validator does not:

- verify the authenticity of a Qirāʾah, Riwayah, Tariq, or reading attribution;
- evaluate the correctness of linguistic or tafsīr analysis;
- change or grant scholarly approval;
- extract or author scholarly content;
- write to or migrate the mobile SQLite database;
- perform a bulk or incremental import.

Those activities require separate, reviewed workflows. Synthetic fixtures in the unit tests are test data only and must never be treated as scholarly source material.
