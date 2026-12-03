#!/usr/bin/env python3
"""Insert the 600 prepared facility rows into Oracle staging.

Python is limited to CSV transport. Oracle SQL performs validation,
normalization, type mapping, reference loading and reconciliation.
"""

from __future__ import annotations

import argparse
import csv
import getpass
import os
import sys
from pathlib import Path


REPOSITORY_ROOT = Path(__file__).resolve().parents[1]
DEFAULT_INPUT = REPOSITORY_ROOT / "data/processed/rwanda_healthsites_prepared.csv"
EXPECTED_RECORD_COUNT = 600

SOURCE_TO_BIND = {
    "source_row_number": "source_row_number",
    "uuid": "source_uuid",
    "osm_id": "osm_id_text",
    "osm_type": "osm_type_text",
    "name": "facility_name",
    "amenity": "source_amenity",
    "healthcare": "source_healthcare",
    "X": "longitude_text",
    "Y": "latitude_text",
    "completeness": "completeness_text",
    "changeset_timestamp": "source_updated_text",
    "province_name": "province_name",
    "province_code": "province_code",
    "district_name": "district_name",
    "district_boundary_id": "district_boundary_id",
    "location_method": "location_method",
    "quality_flags": "quality_flags",
}

INSERT_SQL = """
INSERT INTO stg_facility_import (
    staging_id,
    source_row_number,
    source_uuid,
    osm_id_text,
    osm_type_text,
    facility_name,
    source_amenity,
    source_healthcare,
    longitude_text,
    latitude_text,
    completeness_text,
    source_updated_text,
    province_name,
    province_code,
    district_name,
    district_boundary_id,
    location_method,
    quality_flags,
    load_status,
    validation_message,
    processed_at
) VALUES (
    seq_stg_facility_import.NEXTVAL,
    :source_row_number,
    :source_uuid,
    :osm_id_text,
    :osm_type_text,
    :facility_name,
    :source_amenity,
    :source_healthcare,
    :longitude_text,
    :latitude_text,
    :completeness_text,
    :source_updated_text,
    :province_name,
    :province_code,
    :district_name,
    :district_boundary_id,
    :location_method,
    :quality_flags,
    'PENDING',
    NULL,
    NULL
)
"""


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Load the prepared Rwanda facility CSV into Oracle staging."
    )
    parser.add_argument("--input", type=Path, default=DEFAULT_INPUT)
    parser.add_argument(
        "--dsn",
        default=os.environ.get("ORACLE_DSN"),
        help="Oracle service, for example localhost:1521/FREEPDB1",
    )
    parser.add_argument(
        "--user", default=os.environ.get("ORACLE_USER", "RHFF_OWNER")
    )
    parser.add_argument(
        "--replace",
        action="store_true",
        help="Truncate existing staging rows before inserting the 600-row extract",
    )
    return parser.parse_args()


def read_prepared_rows(path: Path) -> list[dict[str, str | None]]:
    input_path = path.resolve(strict=True)
    with input_path.open("r", encoding="utf-8", newline="") as source:
        reader = csv.DictReader(source)
        missing_headers = sorted(set(SOURCE_TO_BIND) - set(reader.fieldnames or []))
        if missing_headers:
            raise ValueError(f"Prepared CSV is missing columns: {missing_headers}")

        rows: list[dict[str, str | None]] = []
        for csv_line, source_row in enumerate(reader, start=2):
            if None in source_row:
                raise ValueError(f"CSV line {csv_line} contains extra values.")
            bind_row: dict[str, str | None] = {}
            for source_name, bind_name in SOURCE_TO_BIND.items():
                value = (source_row[source_name] or "").strip()
                bind_row[bind_name] = value or None
            rows.append(bind_row)

    if len(rows) != EXPECTED_RECORD_COUNT:
        raise ValueError(
            f"Expected {EXPECTED_RECORD_COUNT} prepared rows, found {len(rows)}."
        )

    required_fields = (
        "source_row_number",
        "source_uuid",
        "osm_id_text",
        "osm_type_text",
        "completeness_text",
        "source_updated_text",
    )
    for index, row in enumerate(rows, start=2):
        missing = [field for field in required_fields if not row[field]]
        if missing:
            raise ValueError(f"Prepared CSV line {index} is missing {missing}.")

    uuids = [str(row["source_uuid"]) for row in rows]
    osm_keys = [(row["osm_type_text"], row["osm_id_text"]) for row in rows]
    if len(set(uuids)) != len(uuids):
        raise ValueError("Prepared CSV contains duplicate source UUIDs.")
    if len(set(osm_keys)) != len(osm_keys):
        raise ValueError("Prepared CSV contains duplicate OpenStreetMap keys.")

    return rows


def load_rows(
    rows: list[dict[str, str | None]],
    *,
    dsn: str,
    user: str,
    password: str,
    replace: bool,
) -> None:
    try:
        import oracledb
    except ImportError as error:
        raise RuntimeError(
            "python-oracledb is required. Install python/requirements-oracle.txt."
        ) from error

    with oracledb.connect(user=user, password=password, dsn=dsn) as connection:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT SYS_CONTEXT('USERENV', 'SESSION_USER'),
                       SYS_CONTEXT('USERENV', 'CON_NAME')
                  FROM dual
                """
            )
            session_user, container_name = cursor.fetchone()
            if session_user != "RHFF_OWNER":
                raise RuntimeError(
                    f"Loader must connect as RHFF_OWNER, not {session_user}."
                )
            if container_name == "CDB$ROOT":
                raise RuntimeError("Loader connected to CDB$ROOT instead of the project PDB.")

            cursor.execute(
                "SELECT COUNT(*) FROM user_tables WHERE table_name = 'STG_FACILITY_IMPORT'"
            )
            if cursor.fetchone()[0] != 1:
                raise RuntimeError("STG_FACILITY_IMPORT is not installed.")

            cursor.execute("SELECT COUNT(*) FROM stg_facility_import")
            existing_count = cursor.fetchone()[0]
            if existing_count and not replace:
                raise RuntimeError(
                    f"Staging already has {existing_count} rows. Use --replace to reload it."
                )
            if replace:
                cursor.execute("TRUNCATE TABLE stg_facility_import")

            cursor.executemany(INSERT_SQL, rows, batcherrors=True)
            errors = cursor.getbatcherrors()
            if errors:
                connection.rollback()
                details = "; ".join(
                    f"row offset {error.offset}: {error.message}" for error in errors[:10]
                )
                raise RuntimeError(f"Oracle rejected staging rows: {details}")

            cursor.execute("SELECT COUNT(*) FROM stg_facility_import")
            staged_count = cursor.fetchone()[0]
            if staged_count != EXPECTED_RECORD_COUNT:
                connection.rollback()
                raise RuntimeError(
                    f"Staging reconciliation failed: expected 600, found {staged_count}."
                )

        connection.commit()
        print(
            f"Loaded {EXPECTED_RECORD_COUNT} real facility rows into "
            f"{container_name}.STG_FACILITY_IMPORT."
        )


def main() -> int:
    args = parse_args()
    if not args.dsn:
        raise ValueError("Provide --dsn or set ORACLE_DSN.")

    rows = read_prepared_rows(args.input)
    password = getpass.getpass(f"Oracle password for {args.user}: ")
    if not password:
        raise ValueError("Oracle password cannot be blank.")

    load_rows(
        rows,
        dsn=args.dsn,
        user=args.user.upper(),
        password=password,
        replace=args.replace,
    )
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (OSError, ValueError, RuntimeError) as error:
        print(f"Load failed: {error}", file=sys.stderr)
        raise SystemExit(1)
