#!/usr/bin/env python3
"""Verify Build Phase 3 design artifacts against the real source data."""

from __future__ import annotations

import csv
import re
from collections import Counter
from pathlib import Path


REPOSITORY_ROOT = Path(__file__).resolve().parents[1]
DESIGN_DIR = REPOSITORY_ROOT / "docs/03_design"

REQUIRED_FILES = [
    "README.md",
    "requirements_specification.md",
    "business_rules.md",
    "review_workflow.md",
    "normalization.md",
    "data_dictionary.md",
    "source_to_target_mapping.md",
    "dashboard_specification.md",
    "erd.md",
    "erd.mmd",
]

EXPECTED_ENTITIES = {
    "PROVINCE",
    "DISTRICT",
    "FACILITY_TYPE",
    "FACILITY",
    "REVIEW_REASON",
    "LISTING_REVIEW",
    "HOLIDAY",
    "AUDIT_LOG",
}

EXPECTED_TYPE_COUNTS = Counter(
    {
        "HOSPITAL": 330,
        "PHARMACY": 220,
        "CLINIC": 42,
        "DOCTOR": 5,
        "DENTIST": 1,
        "LABORATORY": 2,
    }
)

EXPECTED_EMPTY_TYPE_CODES = {"ALTERNATIVE_CARE", "PHYSIOTHERAPY"}


def require(condition: bool, message: str) -> None:
    if not condition:
        raise AssertionError(message)


def map_facility_type(row: dict[str, str]) -> str:
    amenity = row["amenity"].strip().casefold()
    healthcare = row["healthcare"].strip().casefold()
    if amenity == "hospital" or (not amenity and healthcare == "hospital"):
        return "HOSPITAL"
    if amenity in {"pharmacy", "drugstore"} or (
        not amenity and healthcare == "pharmacy"
    ):
        return "PHARMACY"
    if amenity == "clinic" or (
        not amenity and healthcare in {"clinic", "centre"}
    ):
        return "CLINIC"
    if amenity == "doctors" or (not amenity and healthcare == "doctor"):
        return "DOCTOR"
    if amenity == "dentist" or (not amenity and healthcare == "dentist"):
        return "DENTIST"
    if not amenity and healthcare == "laboratory":
        return "LABORATORY"
    if not amenity and healthcare == "alternative":
        return "ALTERNATIVE_CARE"
    if not amenity and healthcare == "physiotherapist":
        return "PHYSIOTHERAPY"
    return "OTHER"


def main() -> int:
    for filename in REQUIRED_FILES:
        path = DESIGN_DIR / filename
        require(path.is_file() and path.stat().st_size > 0, f"Missing design file: {filename}")

    mermaid = (DESIGN_DIR / "erd.mmd").read_text(encoding="utf-8")
    require(mermaid.startswith("erDiagram\n"), "ERD must start with erDiagram")
    require("\\n" not in mermaid, "ERD contains an escaped newline")
    entities = set(re.findall(r"^    ([A-Z][A-Z_]*) \{$", mermaid, re.MULTILINE))
    require(entities == EXPECTED_ENTITIES, f"Unexpected ERD entities: {entities}")
    require(mermaid.count(" : ") == 5, "Unexpected ERD relationship count")

    erd_document = (DESIGN_DIR / "erd.md").read_text(encoding="utf-8")
    embedded_match = re.search(r"```mermaid\n(.*?)```", erd_document, re.DOTALL)
    require(embedded_match is not None, "ERD document has no Mermaid block")
    require(
        embedded_match.group(1).strip() == mermaid.strip(),
        "Standalone and embedded ERD sources differ",
    )

    dictionary = (DESIGN_DIR / "data_dictionary.md").read_text(encoding="utf-8")
    for entity in EXPECTED_ENTITIES:
        require(f"## {entity}\n" in dictionary, f"Missing dictionary section: {entity}")

    raw_path = REPOSITORY_ROOT / "data/raw/rwanda.csv"
    with raw_path.open("r", encoding="utf-8-sig", newline="") as source:
        source_rows = list(csv.DictReader(source))
    require(len(source_rows) == 600, "Unexpected source row count")
    actual_type_counts = Counter(map_facility_type(row) for row in source_rows)
    require(actual_type_counts == EXPECTED_TYPE_COUNTS, "Type mapping does not match source")
    require(actual_type_counts["OTHER"] == 0, "Current source contains an unmapped type")

    prepared_path = REPOSITORY_ROOT / "data/processed/rwanda_healthsites_prepared.csv"
    with prepared_path.open("r", encoding="utf-8", newline="") as source:
        prepared_rows = list(csv.DictReader(source))
    assigned = sum(bool(row["district_name"]) for row in prepared_rows)
    unassigned = sum(not row["district_name"] for row in prepared_rows)
    require(assigned == 554, "Unexpected district-assigned count")
    require(unassigned == 46, "Unexpected unassigned-district count")

    mapping = (DESIGN_DIR / "source_to_target_mapping.md").read_text(encoding="utf-8")
    for type_code, count in EXPECTED_TYPE_COUNTS.items():
        require(f"`{type_code}`" in mapping, f"Missing type mapping: {type_code}")
        require(f"| {count} |" in mapping, f"Missing type count: {type_code}")
    for type_code in EXPECTED_EMPTY_TYPE_CODES:
        require(f"`{type_code}`" in mapping, f"Missing empty type mapping: {type_code}")
    require(mapping.count("| 0 |") >= 2, "Missing zero-count type evidence")

    print(
        "Phase 3 verification passed: design files, ERD, type mapping and location counts match."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
