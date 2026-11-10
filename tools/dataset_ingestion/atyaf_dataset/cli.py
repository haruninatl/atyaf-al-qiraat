from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from .validator import validate_package


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Validate an Atyaf dataset package structurally; this does not verify scholarly authenticity."
    )
    parser.add_argument("package", type=Path, help="Directory containing manifest.json and entity arrays")
    parser.add_argument(
        "--schema-dir",
        type=Path,
        default=Path(__file__).resolve().parents[3] / "data" / "schemas",
        help="Directory containing manifest.schema.json and entities.schema.json",
    )
    parser.add_argument(
        "--existing-state",
        type=Path,
        help="Optional JSON object mapping entity names to arrays of existing IDs for incremental validation",
    )
    parser.add_argument(
        "--available-dependency",
        action="append",
        default=[],
        help="Dataset dependency ID already available; may be supplied more than once",
    )
    args = parser.parse_args()

    existing_state = {}
    if args.existing_state:
        try:
            existing_state = json.loads(args.existing_state.read_text(encoding="utf-8"))
            if not isinstance(existing_state, dict):
                raise ValueError("expected an object mapping entity names to ID arrays")
        except (OSError, json.JSONDecodeError, ValueError) as exc:
            print(f"ERROR: existing-state file: {exc}", file=sys.stderr)
            return 2

    errors = validate_package(
        args.package,
        args.schema_dir,
        existing_state=existing_state,
        available_dependencies=args.available_dependency,
    )
    if errors:
        for error in errors:
            print(f"ERROR: {error}", file=sys.stderr)
        print(f"Validation failed with {len(errors)} error(s).", file=sys.stderr)
        return 1

    print("Dataset package is structurally valid.")
    print("This result does not establish scholarly authenticity, correctness, or approval.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
