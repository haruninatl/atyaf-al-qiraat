from __future__ import annotations

import json
from pathlib import Path
from typing import Any, Iterable

from jsonschema import Draft202012Validator

ENTITY_FILES = {
    "ayahs": "ayah",
    "variants": "variant",
    "variant_readings": "variant_reading",
    "qaris": "qari",
    "riwayat": "riwayah",
    "turuq": "tariq",
    "transmission_associations": "transmission_association",
    "rules": "rule",
    "variant_rules": "variant_rule",
    "references": "reference",
    "meaning_insights": "meaning_insight",
    "scholarly_claims": "scholarly_claim",
    "claim_references": "claim_reference",
}

FOREIGN_KEYS = {
    "variants": {"ayah_id": "ayahs"},
    "variant_readings": {"variant_id": "variants"},
    "riwayat": {"qari_id": "qaris"},
    "turuq": {"riwayah_id": "riwayat"},
    "transmission_associations": {
        "variant_reading_id": "variant_readings",
        "tariq_id": "turuq",
    },
    "variant_rules": {"variant_id": "variants", "rule_id": "rules"},
    "meaning_insights": {"variant_id": "variants"},
    "scholarly_claims": {
        "variant_id": "variants",
        "variant_reading_id": "variant_readings",
        "transmission_association_id": "transmission_associations",
        "meaning_insight_id": "meaning_insights",
        "rule_id": "rules",
    },
    "claim_references": {
        "claim_id": "scholarly_claims",
        "reference_id": "references",
    },
}

COMPOSITE_KEYS = {
    "variant_rules": ("variant_id", "rule_id"),
    "claim_references": ("claim_id", "reference_id"),
}

NATURAL_UNIQUE_KEYS = {
    "ayahs": ("surah_number", "ayah_number"),
    "variants": ("variant_code",),
    "qaris": ("canonical_order",),
}


def _load_json(path: Path) -> Any:
    with path.open("r", encoding="utf-8") as stream:
        return json.load(stream)


def _schema_errors(instance: Any, schema: dict[str, Any], label: str) -> list[str]:
    Draft202012Validator.check_schema(schema)
    validator = Draft202012Validator(schema)
    errors = sorted(validator.iter_errors(instance), key=lambda error: list(map(str, error.absolute_path)))
    return [
        f"{label}{''.join(f'[{part}]' if isinstance(part, int) else f'.{part}' for part in error.absolute_path)}: {error.message}"
        for error in errors
    ]


def validate_package(
    package_dir: str | Path,
    schema_dir: str | Path,
    *,
    existing_state: dict[str, Iterable[str]] | None = None,
    available_dependencies: Iterable[str] = (),
) -> list[str]:
    """Return structural/package errors. Never evaluates scholarly authenticity or approval."""
    package = Path(package_dir)
    schemas = Path(schema_dir)
    errors: list[str] = []

    try:
        manifest = _load_json(package / "manifest.json")
    except (OSError, json.JSONDecodeError) as exc:
        return [f"manifest.json: unable to read valid JSON ({exc})"]

    try:
        manifest_schema = _load_json(schemas / "manifest.schema.json")
        entity_schema = _load_json(schemas / "entities.schema.json")
    except (OSError, json.JSONDecodeError) as exc:
        return [f"schema files: unable to read valid JSON ({exc})"]

    errors.extend(_schema_errors(manifest, manifest_schema, "manifest"))
    if errors:
        return errors

    available = set(available_dependencies)
    for dependency in manifest["dependencies"]:
        if dependency not in available:
            errors.append(f"manifest.dependencies: unsatisfied dependency {dependency!r}")

    existing = {
        entity: set(ids)
        for entity, ids in (existing_state or {}).items()
    }
    records_by_entity: dict[str, list[dict[str, Any]]] = {}
    ids_by_entity: dict[str, set[str]] = {}

    for entity in manifest["included_entities"]:
        filename = f"{entity}.json"
        try:
            records = _load_json(package / filename)
        except (OSError, json.JSONDecodeError) as exc:
            errors.append(f"{filename}: unable to read valid JSON ({exc})")
            continue

        if not isinstance(records, list):
            errors.append(f"{filename}: expected a JSON array")
            continue

        records_by_entity[entity] = records
        expected_count = manifest["record_counts"].get(entity)
        if expected_count is None:
            errors.append(f"manifest.record_counts: missing count for included entity {entity!r}")
        elif expected_count != len(records):
            errors.append(
                f"manifest.record_counts.{entity}: expected {expected_count}, found {len(records)}"
            )

        definition = entity_schema.get("$defs", {}).get(ENTITY_FILES[entity])
        if definition is None:
            errors.append(f"entities.schema.json: missing definition for {entity!r}")
            continue

        ids: set[str] = set()
        seen_composites: set[tuple[Any, ...]] = set()
        seen_natural_keys: set[tuple[Any, ...]] = set()
        for index, record in enumerate(records):
            label = f"{filename}[{index}]"
            errors.extend(_schema_errors(record, definition, label))
            if not isinstance(record, dict):
                continue

            record_id = record.get("id")
            if record_id is not None:
                if record_id in ids:
                    errors.append(f"{label}.id: duplicate identifier {record_id!r}")
                ids.add(record_id)

            composite_fields = COMPOSITE_KEYS.get(entity)
            if composite_fields:
                key = tuple(record.get(field) for field in composite_fields)
                if key in seen_composites:
                    errors.append(f"{label}: duplicate composite key {composite_fields}={key!r}")
                seen_composites.add(key)

            unique_fields = NATURAL_UNIQUE_KEYS.get(entity)
            if unique_fields:
                key = tuple(record.get(field) for field in unique_fields)
                if key in seen_natural_keys:
                    errors.append(f"{label}: duplicate natural unique key {unique_fields}={key!r}")
                seen_natural_keys.add(key)

        ids_by_entity[entity] = ids

    # Resolve package relationships against this package plus explicitly supplied existing state.
    for entity, records in records_by_entity.items():
        foreign_keys = FOREIGN_KEYS.get(entity, {})
        for index, record in enumerate(records):
            if not isinstance(record, dict):
                continue
            for field, target_entity in foreign_keys.items():
                target_id = record.get(field)
                if target_id is None:
                    continue
                package_ids = ids_by_entity.get(target_entity, set())
                existing_ids = existing.get(target_entity, set())
                if target_id not in package_ids and target_id not in existing_ids:
                    errors.append(
                        f"{entity}.json[{index}].{field}: unresolved {target_entity} id {target_id!r}"
                    )

    return errors


def validate_package_or_raise(*args: Any, **kwargs: Any) -> None:
    errors = validate_package(*args, **kwargs)
    if errors:
        raise ValueError("\n".join(errors))
