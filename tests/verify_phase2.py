#!/usr/bin/env python3
"""Verify Build Phase 2 source integrity and generated output controls."""

from __future__ import annotations

import csv
import hashlib
import json
from pathlib import Path


REPOSITORY_ROOT = Path(__file__).resolve().parents[1]

EXPECTED_HASHES = {
    "data/raw/rwanda.csv": "4a056c8b7d34a4e27c54e809bfa566d3f4e2f14aaa66e8fba2a87c91479dfa56",
    "data/raw/reference/geoBoundaries-RWA-ADM1_simplified.geojson": "426c73767ed4bed8b2d92890eaeb2ce8906d5f07e9367dba3330077abcdcc383",
    "data/raw/reference/geoBoundaries-RWA-ADM2_simplified.geojson": "56b0995c7a7735847659b766e00c5cfa29b1b3a197f231dc396f399948c46c09",
}


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as source:
        for block in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def require(condition: bool, message: str) -> None:
    if not condition:
        raise AssertionError(message)


def main() -> int:
    for relative_path, expected_hash in EXPECTED_HASHES.items():
        actual_hash = sha256_file(REPOSITORY_ROOT / relative_path)
        require(actual_hash == expected_hash, f"Checksum mismatch: {relative_path}")

    profile_path = REPOSITORY_ROOT / "docs/02_dataset/profile_summary.json"
    profile = json.loads(profile_path.read_text(encoding="utf-8"))
    require(profile["record_count"] == 1359, "Unexpected source record count")
    require(profile["column_count"] == 35, "Unexpected source column count")
    require(profile["duplicates"]["uuid"]["duplicate_groups"] == 0, "Duplicate UUID")
    require(profile["duplicates"]["osm_key"]["duplicate_groups"] == 0, "Duplicate OSM key")
    require(
        profile["location_enrichment"]["rows_assigned_province_and_district"] == 1254,
        "Unexpected spatially assigned record count",
    )
    require(
        profile["location_enrichment"]["coordinate_rows_outside_reference_boundaries"]
        == 0,
        "A coordinate fell outside the reference boundaries",
    )
    require(profile["location_enrichment"]["unique_provinces"] == 5, "Province count")
    require(profile["location_enrichment"]["unique_districts"] == 30, "District count")

    prepared_path = REPOSITORY_ROOT / "data/processed/rwanda_healthsites_prepared.csv"
    with prepared_path.open("r", encoding="utf-8", newline="") as prepared_file:
        rows = list(csv.DictReader(prepared_file))
    require(len(rows) == 1359, "Prepared row count does not match source")
    require(len(rows[0]) == 42, "Unexpected prepared column count")
    require(rows[0]["source_row_number"] == "2", "First source row number is wrong")
    require(rows[-1]["source_row_number"] == "1360", "Last source row number is wrong")
    require(
        sum(row["location_method"] == "COORDINATE_SPATIAL_JOIN" for row in rows)
        == 1254,
        "Prepared location-method count does not match profile",
    )

    print("Phase 2 verification passed: source hashes, profile and prepared data match.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
