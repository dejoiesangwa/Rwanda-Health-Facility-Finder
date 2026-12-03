#!/usr/bin/env python3
"""Statically verify the Build Phase 5 schema and data-load artifacts."""

from __future__ import annotations

import csv
import re
from collections import Counter
from pathlib import Path


REPOSITORY_ROOT = Path(__file__).resolve().parents[1]

REQUIRED_FILES = [
    "sql/install_phase5_structure.sql",
    "sql/run_phase5_load.sql",
    "sql/99_cleanup_phase5.sql",
    "sql/01_schema/01_create_tables.sql",
    "sql/01_schema/02_create_sequences.sql",
    "sql/01_schema/03_create_indexes.sql",
    "sql/01_schema/04_verify_schema.sql",
    "sql/01_schema/install_schema.sql",
    "sql/02_staging/01_create_staging.sql",
    "sql/02_staging/02_verify_staging.sql",
    "sql/02_staging/install_staging.sql",
    "sql/03_load/01_seed_lookup_data.sql",
    "sql/03_load/02_validate_staging.sql",
    "sql/03_load/03_load_locations.sql",
    "sql/03_load/04_load_facilities.sql",
    "sql/03_load/05_create_review_candidates.sql",
    "sql/03_load/06_reconcile_load.sql",
    "sql/03_load/07_gather_statistics.sql",
    "sql/06_views/01_create_base_views.sql",
    "sql/06_views/02_verify_base_views.sql",
    "sql/06_views/install_base_views.sql",
    "sql/07_tests/01_test_constraints.sql",
    "sql/07_tests/02_test_app_view_access.sql",
    "sql/07_tests/03_test_load_counts.sql",
    "python/load_oracle.py",
    "python/requirements-oracle.txt",
    "docs/05_schema_load/README.md",
    "docs/05_schema_load/load_runbook.md",
    "docs/05_schema_load/execution_record_template.md",
]

EXPECTED_TABLES = {
    "PROVINCE",
    "DISTRICT",
    "FACILITY_TYPE",
    "FACILITY",
    "REVIEW_REASON",
    "LISTING_REVIEW",
    "HOLIDAY",
    "AUDIT_LOG",
}

EXPECTED_SEQUENCES = {
    "SEQ_PROVINCE",
    "SEQ_DISTRICT",
    "SEQ_FACILITY_TYPE",
    "SEQ_FACILITY",
    "SEQ_REVIEW_REASON",
    "SEQ_LISTING_REVIEW",
    "SEQ_HOLIDAY",
    "SEQ_AUDIT_LOG",
    "SEQ_STG_FACILITY_IMPORT",
}

EXPECTED_VIEWS = {
    "VW_FACILITY_DIRECTORY",
    "VW_REVIEW_QUEUE",
    "VW_FACILITY_TYPE_SUMMARY",
    "VW_LOAD_RECONCILIATION",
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


def require(condition: bool, message: str) -> None:
    if not condition:
        raise AssertionError(message)


def read(relative_path: str) -> str:
    return (REPOSITORY_ROOT / relative_path).read_text(encoding="utf-8")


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
    for relative_path in REQUIRED_FILES:
        path = REPOSITORY_ROOT / relative_path
        require(path.is_file() and path.stat().st_size > 0, f"Missing file: {relative_path}")

    phase_sql_paths = [
        path
        for directory in ("01_schema", "02_staging", "03_load", "06_views", "07_tests")
        for path in (REPOSITORY_ROOT / "sql" / directory).glob("*.sql")
    ] + [
        REPOSITORY_ROOT / "sql/install_phase5_structure.sql",
        REPOSITORY_ROOT / "sql/run_phase5_load.sql",
        REPOSITORY_ROOT / "sql/99_cleanup_phase5.sql",
    ]
    all_phase_sql = "\n".join(path.read_text(encoding="utf-8") for path in phase_sql_paths)
    for path in phase_sql_paths:
        sql_upper = path.read_text(encoding="utf-8").upper()
        require(
            "WHENEVER SQLERROR EXIT SQL.SQLCODE" in sql_upper,
            f"SQL script does not stop on errors: {path.relative_to(REPOSITORY_ROOT)}",
        )
        require(
            "SET VERIFY OFF" in sql_upper,
            f"SQL script may echo substitutions: {path.relative_to(REPOSITORY_ROOT)}",
        )
    require(
        not re.search(r"(?i)\bconnect\s+[^\s]+/[^\s]+", all_phase_sql),
        "A connection password appears in Phase 5 SQL",
    )

    phase_directories = [
        "sql/01_schema",
        "sql/02_staging",
        "sql/03_load",
        "sql/06_views",
        "sql/07_tests",
    ]
    for directory in phase_directories:
        require(
            not (REPOSITORY_ROOT / directory / ".gitkeep").exists(),
            f"Placeholder remains in {directory}",
        )

    tables_sql = read("sql/01_schema/01_create_tables.sql")
    table_names = {
        name.upper()
        for name in re.findall(
            r"(?im)^CREATE TABLE\s+([A-Z][A-Z_]*)\s*\(", tables_sql
        )
    }
    require(table_names == EXPECTED_TABLES, f"Unexpected core tables: {table_names}")
    constraint_names = re.findall(r"(?i)\bCONSTRAINT\s+([A-Z][A-Z0-9_]*)", tables_sql)
    require(len(constraint_names) == len(set(name.upper() for name in constraint_names)), "Duplicate constraint names")
    require("ON DELETE SET NULL" in tables_sql.upper(), "District delete-set-null rule missing")
    require("ON DELETE CASCADE" in tables_sql.upper(), "Review delete-cascade rule missing")
    require("CHECK (OUTCOME IN ('ALLOWED', 'DENIED'))" in tables_sql.upper(), "Audit outcome check missing")

    staging_sql = read("sql/02_staging/01_create_staging.sql")
    require("CREATE TABLE STG_FACILITY_IMPORT" in staging_sql.upper(), "Staging table missing")
    for field in ("LOCATION_METHOD", "LOAD_STATUS", "VALIDATION_MESSAGE", "PROCESSED_AT"):
        require(field in staging_sql.upper(), f"Staging field missing: {field}")

    sequence_sql = read("sql/01_schema/02_create_sequences.sql") + staging_sql
    sequence_names = {
        name.upper()
        for name in re.findall(
            r"(?im)^CREATE SEQUENCE\s+([A-Z][A-Z_]*)", sequence_sql
        )
    }
    require(sequence_names == EXPECTED_SEQUENCES, f"Unexpected sequences: {sequence_names}")

    indexes_sql = read("sql/01_schema/03_create_indexes.sql")
    require("CREATE UNIQUE INDEX UQ_LISTING_REVIEW_OPEN" in indexes_sql.upper(), "Open-review uniqueness index missing")
    require(indexes_sql.upper().count("CASE WHEN REVIEW_STATUS = 'OPEN'") == 2, "Open-review index is not conditional")

    views_sql = read("sql/06_views/01_create_base_views.sql")
    view_names = {
        name.upper()
        for name in re.findall(
            r"(?im)^CREATE OR REPLACE VIEW\s+([A-Z][A-Z_]*)", views_sql
        )
    }
    require(view_names == EXPECTED_VIEWS, f"Unexpected base views: {view_names}")
    for view_name in EXPECTED_VIEWS:
        require(
            f"GRANT SELECT ON {view_name} TO RHFF_READ_ROLE" in views_sql.upper(),
            f"Read-role grant missing for {view_name}",
        )

    structure_installer = read("sql/install_phase5_structure.sql")
    structure_steps = ["@@01_schema/install_schema.sql", "@@02_staging/install_staging.sql"]
    positions = [structure_installer.find(step) for step in structure_steps]
    require(all(position >= 0 for position in positions), "Structure installer is incomplete")
    require(positions == sorted(positions), "Structure installer order is wrong")

    load_runner = read("sql/run_phase5_load.sql")
    load_steps = [
        "@@03_load/01_seed_lookup_data.sql",
        "@@03_load/02_validate_staging.sql",
        "@@03_load/03_load_locations.sql",
        "@@03_load/04_load_facilities.sql",
        "@@03_load/05_create_review_candidates.sql",
        "@@06_views/install_base_views.sql",
        "@@03_load/06_reconcile_load.sql",
        "@@03_load/07_gather_statistics.sql",
    ]
    positions = [load_runner.find(step) for step in load_steps]
    require(all(position >= 0 for position in positions), "Load runner is incomplete")
    require(positions == sorted(positions), "Load runner order is wrong")

    validation_sql = read("sql/03_load/02_validate_staging.sql").upper()
    require("STAGING MUST CONTAIN EXACTLY 600 ROWS" in validation_sql, "Exact staging count check missing")
    require("DEFAULT NULL ON CONVERSION ERROR" in validation_sql, "Safe conversion checks missing")
    require("NVL(LOCATION_METHOD, 'NONE')" in validation_sql, "Null location evidence is not rejected")

    reconciliation_sql = read("sql/03_load/06_reconcile_load.sql").upper()
    for expected_text in (
        "ASSERT_COUNT(V_COUNT, 600, 'FACILITY ROW COUNT MISMATCH.')",
        "ASSERT_COUNT(V_COUNT, 5, 'PROVINCE ROW COUNT MISMATCH.')",
        "ASSERT_COUNT(V_COUNT, 30, 'DISTRICT ROW COUNT MISMATCH.')",
        "ASSERT_COUNT(V_COUNT, 554, 'DISTRICT-ASSIGNED FACILITY COUNT MISMATCH.')",
        "ASSERT_COUNT(V_COUNT, 73, 'TOTAL AUTOMATIC OPEN-REVIEW COUNT MISMATCH.')",
    ):
        require(expected_text in reconciliation_sql, f"Reconciliation assertion missing: {expected_text}")

    loader = read("python/load_oracle.py")
    require("EXPECTED_RECORD_COUNT = 600" in loader, "Loader count is not fixed at 600")
    require("getpass.getpass" in loader, "Loader password prompt is not hidden")
    require("executemany" in loader and "batcherrors=True" in loader, "Batch loading controls missing")
    require("connection.rollback()" in loader and "connection.commit()" in loader, "Loader transaction controls missing")
    require("--password" not in loader, "Loader must not accept a password argument")
    for bind_name in (
        "source_row_number",
        "source_uuid",
        "osm_id_text",
        "location_method",
        "quality_flags",
    ):
        require(f":{bind_name}" in loader, f"Loader bind missing: {bind_name}")

    with (REPOSITORY_ROOT / "data/raw/rwanda.csv").open(
        "r", encoding="utf-8-sig", newline=""
    ) as source:
        raw_rows = list(csv.DictReader(source))
    require(len(raw_rows) == 600, "Raw project extract is not 600 rows")
    require(
        Counter(map_facility_type(row) for row in raw_rows) == EXPECTED_TYPE_COUNTS,
        "Facility-type load mapping does not match the real source",
    )

    with (REPOSITORY_ROOT / "data/processed/rwanda_healthsites_prepared.csv").open(
        "r", encoding="utf-8", newline=""
    ) as source:
        prepared_rows = list(csv.DictReader(source))
    require(len(prepared_rows) == 600, "Prepared import is not 600 rows")
    require(sum(bool(row["district_name"]) for row in prepared_rows) == 554, "District count mismatch")
    require(sum(not row["district_name"] for row in prepared_rows) == 46, "Missing-coordinate count mismatch")
    require(sum(not row["name"].strip() for row in prepared_rows) == 27, "Missing-name count mismatch")

    cleanup = read("sql/99_cleanup_phase5.sql").upper()
    require("DROP_RHFF_PHASE5" in cleanup, "Cleanup confirmation is missing")
    require("DROP USER" not in cleanup and "DROP TABLESPACE" not in cleanup, "Phase 5 cleanup removes Phase 4 environment")

    execution_record = read("docs/05_schema_load/execution_record_template.md")
    require("Pending live run" in execution_record, "Documentation overstates live Oracle execution")

    print(
        "Phase 5 verification passed: schema, staging, loader, views, load order, "
        "security controls and 600-row reconciliation evidence match."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
