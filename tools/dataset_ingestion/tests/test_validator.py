import json
import tempfile
import unittest
from pathlib import Path

from atyaf_dataset.validator import validate_package

ROOT = Path(__file__).resolve().parents[3]
SCHEMAS = ROOT / "data" / "schemas"


def base_package(directory: Path) -> None:
    manifest = {
        "dataset_id": "synthetic-test-dataset",
        "version": "0.0.1",
        "schema_version": 1,
        "included_entities": ["ayahs", "variants", "scholarly_claims"],
        "record_counts": {"ayahs": 1, "variants": 1, "scholarly_claims": 1},
        "dependencies": [],
        "approval_status": "test-only",
        "created_at": "test-fixture",
    }
    records = {
        "ayahs": [{
            "id": "ayah-test-1",
            "surah_number": 1,
            "ayah_number": 1,
            "arabic_text": "نَصٌّ تَجْرِيبِيٌّ",
            "created_at": "test-fixture",
        }],
        "variants": [{
            "id": "variant-test-1",
            "ayah_id": "ayah-test-1",
            "variant_code": "TEST-001",
            "created_at": "test-fixture",
            "updated_at": "test-fixture",
        }],
        "scholarly_claims": [{
            "id": "claim-test-1",
            "claim_type": "test-only",
            "variant_id": "variant-test-1",
            "verification_status": "unverified-test-fixture",
            "created_at": "test-fixture",
        }],
    }
    (directory / "manifest.json").write_text(json.dumps(manifest), encoding="utf-8")
    for entity, rows in records.items():
        (directory / f"{entity}.json").write_text(json.dumps(rows, ensure_ascii=False), encoding="utf-8")


class DatasetValidatorTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.package = Path(self.temp.name)
        base_package(self.package)

    def tearDown(self):
        self.temp.cleanup()

    def errors(self, **kwargs):
        return validate_package(self.package, SCHEMAS, **kwargs)

    def test_valid_synthetic_package(self):
        self.assertEqual([], self.errors())

    def test_malformed_record_is_rejected(self):
        path = self.package / "ayahs.json"
        rows = json.loads(path.read_text(encoding="utf-8"))
        rows[0]["surah_number"] = 115
        path.write_text(json.dumps(rows), encoding="utf-8")
        self.assertTrue(any("surah_number" in error for error in self.errors()))

    def test_duplicate_ids_are_rejected(self):
        path = self.package / "ayahs.json"
        rows = json.loads(path.read_text(encoding="utf-8"))
        rows.append(dict(rows[0]))
        path.write_text(json.dumps(rows), encoding="utf-8")
        errors = self.errors()
        self.assertTrue(any("duplicate identifier" in error for error in errors))
        self.assertTrue(any("expected 1, found 2" in error for error in errors))

    def test_unresolved_relationship_is_rejected(self):
        path = self.package / "variants.json"
        rows = json.loads(path.read_text(encoding="utf-8"))
        rows[0]["ayah_id"] = "missing-ayah"
        path.write_text(json.dumps(rows), encoding="utf-8")
        self.assertTrue(any("unresolved ayahs id" in error for error in self.errors()))

    def test_incremental_relationship_can_resolve_existing_id(self):
        path = self.package / "ayahs.json"
        path.write_text("[]", encoding="utf-8")
        manifest_path = self.package / "manifest.json"
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
        manifest["record_counts"]["ayahs"] = 0
        manifest_path.write_text(json.dumps(manifest), encoding="utf-8")
        self.assertEqual(
            [],
            self.errors(existing_state={"ayahs": ["ayah-test-1"]}),
        )

    def test_claim_requires_exactly_one_subject(self):
        path = self.package / "scholarly_claims.json"
        rows = json.loads(path.read_text(encoding="utf-8"))
        rows[0]["rule_id"] = "rule-test-1"
        path.write_text(json.dumps(rows), encoding="utf-8")
        self.assertTrue(any("scholarly_claims.json[0]" in error for error in self.errors()))

    def test_missing_dependency_is_rejected(self):
        manifest_path = self.package / "manifest.json"
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
        manifest["dependencies"] = ["base-dataset"]
        manifest_path.write_text(json.dumps(manifest), encoding="utf-8")
        self.assertTrue(any("unsatisfied dependency" in error for error in self.errors()))

    def test_duplicate_composite_relationship_is_rejected(self):
        manifest_path = self.package / "manifest.json"
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
        manifest["included_entities"].append("variant_rules")
        manifest["record_counts"]["variant_rules"] = 2
        manifest_path.write_text(json.dumps(manifest), encoding="utf-8")
        rows = [
            {"variant_id": "variant-test-1", "rule_id": "rule-test-1"},
            {"variant_id": "variant-test-1", "rule_id": "rule-test-1"},
        ]
        (self.package / "variant_rules.json").write_text(json.dumps(rows), encoding="utf-8")
        (self.package / "rules.json").write_text(json.dumps([{
            "id": "rule-test-1", "name_ar": "قاعدة اختبارية", "created_at": "test-fixture"
        }]), encoding="utf-8")
        manifest["included_entities"].append("rules")
        manifest["record_counts"]["rules"] = 1
        manifest_path.write_text(json.dumps(manifest), encoding="utf-8")
        errors = self.errors()
        self.assertTrue(any("duplicate composite key" in error for error in errors))


    def test_duplicate_ayah_natural_key_is_rejected(self):
        path = self.package / "ayahs.json"
        rows = json.loads(path.read_text(encoding="utf-8"))
        duplicate = dict(rows[0])
        duplicate["id"] = "ayah-test-2"
        rows.append(duplicate)
        path.write_text(json.dumps(rows), encoding="utf-8")
        manifest_path = self.package / "manifest.json"
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
        manifest["record_counts"]["ayahs"] = 2
        manifest_path.write_text(json.dumps(manifest), encoding="utf-8")
        self.assertTrue(any("duplicate natural unique key" in error for error in self.errors()))

    def test_duplicate_variant_code_is_rejected(self):
        path = self.package / "variants.json"
        rows = json.loads(path.read_text(encoding="utf-8"))
        duplicate = dict(rows[0])
        duplicate["id"] = "variant-test-2"
        rows.append(duplicate)
        path.write_text(json.dumps(rows), encoding="utf-8")
        manifest_path = self.package / "manifest.json"
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
        manifest["record_counts"]["variants"] = 2
        manifest_path.write_text(json.dumps(manifest), encoding="utf-8")
        self.assertTrue(any("duplicate natural unique key" in error for error in self.errors()))

    def test_duplicate_qari_canonical_order_is_rejected(self):
        manifest_path = self.package / "manifest.json"
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
        manifest["included_entities"].append("qaris")
        manifest["record_counts"]["qaris"] = 2
        manifest_path.write_text(json.dumps(manifest), encoding="utf-8")
        qaris = [
            {"id": "qari-test-1", "name_ar": "قَارِئٌ أَوَّلُ", "canonical_order": 1, "created_at": "test-fixture"},
            {"id": "qari-test-2", "name_ar": "قَارِئٌ ثَانٍ", "canonical_order": 1, "created_at": "test-fixture"},
        ]
        (self.package / "qaris.json").write_text(json.dumps(qaris, ensure_ascii=False), encoding="utf-8")
        self.assertTrue(any("duplicate natural unique key" in error for error in self.errors()))


if __name__ == "__main__":
    unittest.main()
