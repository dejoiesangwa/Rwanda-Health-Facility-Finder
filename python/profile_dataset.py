#!/usr/bin/env python3
"""Profile and prepare the Rwanda Healthsites CSV using only the standard library.

The raw input is opened read-only. The script writes deterministic profiling
artifacts and a prepared derivative without inventing missing facility facts.
"""

from __future__ import annotations

import argparse
import csv
import hashlib
import json
import re
from collections import Counter, defaultdict
from datetime import datetime
from decimal import Decimal, InvalidOperation
from pathlib import Path
from typing import Iterable


EXPECTED_COLUMNS = [
    "X",
    "Y",
    "osm_id",
    "osm_type",
    "completeness",
    "amenity",
    "healthcare",
    "name",
    "operator",
    "source",
    "speciality",
    "operator_type",
    "operational_status",
    "opening_hours",
    "beds",
    "staff_doctors",
    "staff_nurses",
    "health_amenity_type",
    "dispensing",
    "wheelchair",
    "emergency",
    "insurance",
    "water_source",
    "electricity",
    "is_in_health_area",
    "is_in_health_zone",
    "url",
    "addr_housenumber",
    "addr_street",
    "addr_postcode",
    "addr_city",
    "changeset_id",
    "changeset_version",
    "changeset_timestamp",
    "uuid",
]

NUMERIC_COLUMNS = [
    "X",
    "Y",
    "completeness",
    "beds",
    "staff_doctors",
    "staff_nurses",
    "changeset_id",
    "changeset_version",
]

CATEGORY_COLUMNS = [
    "osm_type",
    "amenity",
    "healthcare",
    "operator_type",
    "operational_status",
    "health_amenity_type",
    "dispensing",
    "wheelchair",
    "emergency",
    "insurance",
    "water_source",
    "electricity",
    "addr_city",
]

ADDRESS_COLUMNS = ["addr_housenumber", "addr_street", "addr_postcode"]
LOCALITY_COLUMNS = ["addr_city", "is_in_health_area", "is_in_health_zone"]
TYPE_COLUMNS = ["amenity", "healthcare", "health_amenity_type"]
TIMESTAMP_FORMAT = "%Y/%m/%d %H:%M:%S%z"


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Profile the raw Rwanda Healthsites CSV and create a prepared derivative."
    )
    parser.add_argument("--input", type=Path, required=True, help="Raw CSV path")
    parser.add_argument(
        "--report-dir", type=Path, required=True, help="Directory for profile outputs"
    )
    parser.add_argument(
        "--prepared-output", type=Path, required=True, help="Prepared CSV path"
    )
    parser.add_argument(
        "--adm1", type=Path, required=True, help="Rwanda ADM1 boundary GeoJSON path"
    )
    parser.add_argument(
        "--adm2", type=Path, required=True, help="Rwanda ADM2 boundary GeoJSON path"
    )
    return parser.parse_args()


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as source:
        for block in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def md5_file(path: Path) -> str:
    digest = hashlib.md5(usedforsecurity=False)
    with path.open("rb") as source:
        for block in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def clean_cell(value: str | None) -> str:
    return "" if value is None else value.strip()


def normalize_name(value: str) -> str:
    return re.sub(r"\s+", " ", value).strip().casefold()


def parse_decimal(value: str) -> Decimal | None:
    if value == "":
        return None
    try:
        return Decimal(value)
    except InvalidOperation:
        return None


def parse_source_timestamp(value: str) -> datetime:
    normalized = re.sub(r"([+-]\d{2})$", r"\g<1>00", value)
    return datetime.strptime(normalized, TIMESTAMP_FORMAT)


def point_on_segment(
    longitude: float,
    latitude: float,
    start: list[float],
    end: list[float],
    tolerance: float = 1e-12,
) -> bool:
    start_x, start_y = start[:2]
    end_x, end_y = end[:2]
    cross_product = (latitude - start_y) * (end_x - start_x) - (
        longitude - start_x
    ) * (end_y - start_y)
    if abs(cross_product) > tolerance:
        return False
    return (
        min(start_x, end_x) - tolerance
        <= longitude
        <= max(start_x, end_x) + tolerance
        and min(start_y, end_y) - tolerance
        <= latitude
        <= max(start_y, end_y) + tolerance
    )


def point_in_ring(longitude: float, latitude: float, ring: list[list[float]]) -> bool:
    inside = False
    previous = ring[-1]
    for current in ring:
        if point_on_segment(longitude, latitude, previous, current):
            return True
        current_x, current_y = current[:2]
        previous_x, previous_y = previous[:2]
        crosses_latitude = (current_y > latitude) != (previous_y > latitude)
        if crosses_latitude:
            intersect_x = (
                (previous_x - current_x)
                * (latitude - current_y)
                / (previous_y - current_y)
                + current_x
            )
            if longitude < intersect_x:
                inside = not inside
        previous = current
    return inside


def point_in_polygon(
    longitude: float, latitude: float, polygon: list[list[list[float]]]
) -> bool:
    if not polygon or not point_in_ring(longitude, latitude, polygon[0]):
        return False
    return not any(point_in_ring(longitude, latitude, hole) for hole in polygon[1:])


def point_in_geometry(longitude: float, latitude: float, geometry: dict) -> bool:
    geometry_type = geometry.get("type")
    coordinates = geometry.get("coordinates", [])
    if geometry_type == "Polygon":
        return point_in_polygon(longitude, latitude, coordinates)
    if geometry_type == "MultiPolygon":
        return any(point_in_polygon(longitude, latitude, polygon) for polygon in coordinates)
    raise ValueError(f"Unsupported boundary geometry type: {geometry_type!r}")


def load_boundaries(path: Path, expected_level: str) -> list[dict]:
    payload = json.loads(path.read_text(encoding="utf-8"))
    if payload.get("type") != "FeatureCollection":
        raise ValueError(f"Boundary file is not a FeatureCollection: {path}")
    boundaries = []
    for feature in payload.get("features", []):
        properties = feature.get("properties", {})
        if properties.get("shapeType") != expected_level:
            raise ValueError(
                f"Unexpected boundary level in {path}: {properties.get('shapeType')!r}"
            )
        boundaries.append(
            {
                "name": clean_cell(properties.get("shapeName")),
                "code": clean_cell(properties.get("shapeISO")),
                "boundary_id": clean_cell(properties.get("shapeID")),
                "geometry": feature.get("geometry", {}),
            }
        )
    if not boundaries:
        raise ValueError(f"Boundary file contains no features: {path}")
    return boundaries


def find_boundary(
    longitude: Decimal, latitude: Decimal, boundaries: list[dict]
) -> dict | None:
    longitude_float = float(longitude)
    latitude_float = float(latitude)
    matches = [
        boundary
        for boundary in boundaries
        if point_in_geometry(longitude_float, latitude_float, boundary["geometry"])
    ]
    if len(matches) > 1:
        matches.sort(key=lambda boundary: boundary["boundary_id"])
    return matches[0] if matches else None


def duplicate_members(
    rows: list[dict[str, str]], key_columns: Iterable[str], *, normalized_name: bool = False
) -> set[int]:
    grouped: dict[tuple[str, ...], list[int]] = defaultdict(list)
    for index, row in enumerate(rows):
        if normalized_name:
            key = (normalize_name(row["name"]),)
        else:
            key = tuple(row[column] for column in key_columns)
        if all(key):
            grouped[key].append(index)
    return {
        member_index
        for member_indexes in grouped.values()
        if len(member_indexes) > 1
        for member_index in member_indexes
    }


def duplicate_stats(
    rows: list[dict[str, str]], key_columns: Iterable[str], *, normalized_name: bool = False
) -> dict[str, int]:
    grouped: Counter[tuple[str, ...]] = Counter()
    for row in rows:
        if normalized_name:
            key = (normalize_name(row["name"]),)
        else:
            key = tuple(row[column] for column in key_columns)
        if all(key):
            grouped[key] += 1
    duplicate_groups = [count for count in grouped.values() if count > 1]
    return {
        "duplicate_groups": len(duplicate_groups),
        "rows_in_duplicate_groups": sum(duplicate_groups),
        "extra_rows_beyond_first": sum(count - 1 for count in duplicate_groups),
    }


def decimal_to_json(value: Decimal | None) -> str | None:
    return None if value is None else format(value, "f")


def write_json(path: Path, payload: object) -> None:
    path.write_text(
        json.dumps(payload, ensure_ascii=False, indent=2, sort_keys=False) + "\n",
        encoding="utf-8",
        newline="\n",
    )


def main() -> int:
    args = parse_args()
    input_path = args.input.resolve(strict=True)
    adm1_path = args.adm1.resolve(strict=True)
    adm2_path = args.adm2.resolve(strict=True)
    report_dir = args.report_dir.resolve()
    prepared_output = args.prepared_output.resolve()
    report_dir.mkdir(parents=True, exist_ok=True)
    prepared_output.parent.mkdir(parents=True, exist_ok=True)
    adm1_boundaries = load_boundaries(adm1_path, "ADM1")
    adm2_boundaries = load_boundaries(adm2_path, "ADM2")

    with input_path.open("r", encoding="utf-8-sig", newline="") as source:
        reader = csv.DictReader(source)
        if reader.fieldnames != EXPECTED_COLUMNS:
            raise ValueError(
                "Unexpected source schema. Expected "
                f"{EXPECTED_COLUMNS!r}, received {reader.fieldnames!r}."
            )
        rows: list[dict[str, str]] = []
        for source_row_number, source_row in enumerate(reader, start=2):
            if None in source_row:
                raise ValueError(f"Row {source_row_number} contains extra CSV fields.")
            cleaned = {column: clean_cell(source_row[column]) for column in EXPECTED_COLUMNS}
            cleaned["_source_row_number"] = str(source_row_number)
            rows.append(cleaned)

    if not rows:
        raise ValueError("The source CSV has no data rows.")

    uuid_duplicate_indexes = duplicate_members(rows, ["uuid"])
    osm_duplicate_indexes = duplicate_members(rows, ["osm_type", "osm_id"])

    blank_counts = {column: 0 for column in EXPECTED_COLUMNS}
    unique_values: dict[str, set[str]] = {column: set() for column in EXPECTED_COLUMNS}
    frequencies: dict[str, Counter[str]] = {
        column: Counter() for column in CATEGORY_COLUMNS
    }
    numeric_values: dict[str, list[Decimal]] = {column: [] for column in NUMERIC_COLUMNS}
    numeric_parse_errors = {column: 0 for column in NUMERIC_COLUMNS}
    timestamp_values: list[datetime] = []
    timestamp_parse_errors = 0
    quality_flags_by_row: list[list[str]] = []
    location_by_row: list[dict[str, str]] = []
    province_counts: Counter[str] = Counter()
    district_counts: Counter[str] = Counter()
    coordinate_rows = 0
    coordinate_rows_outside_boundaries = 0

    for index, row in enumerate(rows):
        for column in EXPECTED_COLUMNS:
            value = row[column]
            if value == "":
                blank_counts[column] += 1
            else:
                unique_values[column].add(value)
                if column in frequencies:
                    frequencies[column][value] += 1

        for column in NUMERIC_COLUMNS:
            value = row[column]
            parsed = parse_decimal(value)
            if parsed is not None:
                numeric_values[column].append(parsed)
            elif value != "":
                numeric_parse_errors[column] += 1

        timestamp = row["changeset_timestamp"]
        if timestamp:
            try:
                timestamp_values.append(parse_source_timestamp(timestamp))
            except ValueError:
                timestamp_parse_errors += 1

        flags: list[str] = []
        longitude = parse_decimal(row["X"])
        latitude = parse_decimal(row["Y"])
        location = {
            "province_name": "",
            "province_code": "",
            "district_name": "",
            "district_boundary_id": "",
            "location_method": "",
        }
        if not row["X"] or not row["Y"]:
            flags.append("MISSING_COORDINATES")
        elif (
            longitude is None
            or latitude is None
            or not (Decimal("-180") <= longitude <= Decimal("180"))
            or not (Decimal("-90") <= latitude <= Decimal("90"))
        ):
            flags.append("INVALID_COORDINATES")
        else:
            coordinate_rows += 1
            province = find_boundary(longitude, latitude, adm1_boundaries)
            district = find_boundary(longitude, latitude, adm2_boundaries)
            if province and district:
                location = {
                    "province_name": province["name"],
                    "province_code": province["code"],
                    "district_name": district["name"],
                    "district_boundary_id": district["boundary_id"],
                    "location_method": "COORDINATE_SPATIAL_JOIN",
                }
                province_counts[province["name"]] += 1
                district_counts[district["name"]] += 1
            else:
                flags.append("COORDINATE_OUTSIDE_REFERENCE_BOUNDARY")
                coordinate_rows_outside_boundaries += 1
        if not row["uuid"]:
            flags.append("MISSING_UUID")
        if not row["osm_id"] or not row["osm_type"]:
            flags.append("MISSING_OSM_KEY")
        if not row["name"]:
            flags.append("MISSING_DIRECTORY_NAME")
        if not any(row[column] for column in TYPE_COLUMNS):
            flags.append("MISSING_FACILITY_TYPE")
        if not any(row[column] for column in LOCALITY_COLUMNS):
            flags.append("MISSING_SOURCE_LOCALITY")
        if not any(row[column] for column in ADDRESS_COLUMNS):
            flags.append("MISSING_STREET_ADDRESS")
        if index in uuid_duplicate_indexes:
            flags.append("DUPLICATE_UUID")
        if index in osm_duplicate_indexes:
            flags.append("DUPLICATE_OSM_KEY")
        quality_flags_by_row.append(flags)
        location_by_row.append(location)

    quality_flag_counts = Counter(
        flag for row_flags in quality_flags_by_row for flag in row_flags
    )
    rows_with_flags = sum(bool(flags) for flags in quality_flags_by_row)

    column_profile_path = report_dir / "column_profile.csv"
    with column_profile_path.open("w", encoding="utf-8", newline="") as output:
        writer = csv.DictWriter(
            output,
            fieldnames=[
                "column_order",
                "column_name",
                "nonblank_count",
                "blank_count",
                "blank_percent",
                "unique_nonblank_count",
            ],
            lineterminator="\n",
        )
        writer.writeheader()
        for order, column in enumerate(EXPECTED_COLUMNS, start=1):
            blanks = blank_counts[column]
            writer.writerow(
                {
                    "column_order": order,
                    "column_name": column,
                    "nonblank_count": len(rows) - blanks,
                    "blank_count": blanks,
                    "blank_percent": f"{(blanks / len(rows)) * 100:.2f}",
                    "unique_nonblank_count": len(unique_values[column]),
                }
            )

    frequency_path = report_dir / "category_frequencies.csv"
    with frequency_path.open("w", encoding="utf-8", newline="") as output:
        writer = csv.DictWriter(
            output,
            fieldnames=["column_name", "value", "record_count", "record_percent"],
            lineterminator="\n",
        )
        writer.writeheader()
        for column in CATEGORY_COLUMNS:
            for value, count in sorted(
                frequencies[column].items(), key=lambda item: (-item[1], item[0].casefold())
            ):
                writer.writerow(
                    {
                        "column_name": column,
                        "value": value,
                        "record_count": count,
                        "record_percent": f"{(count / len(rows)) * 100:.2f}",
                    }
                )

    flags_path = report_dir / "quality_flag_summary.csv"
    with flags_path.open("w", encoding="utf-8", newline="") as output:
        writer = csv.DictWriter(
            output,
            fieldnames=["quality_flag", "record_count", "record_percent"],
            lineterminator="\n",
        )
        writer.writeheader()
        for flag, count in sorted(quality_flag_counts.items()):
            writer.writerow(
                {
                    "quality_flag": flag,
                    "record_count": count,
                    "record_percent": f"{(count / len(rows)) * 100:.2f}",
                }
            )

    prepared_fields = [
        "source_row_number",
        *EXPECTED_COLUMNS,
        "province_name",
        "province_code",
        "district_name",
        "district_boundary_id",
        "location_method",
        "quality_flags",
    ]
    with prepared_output.open("w", encoding="utf-8", newline="") as output:
        writer = csv.DictWriter(output, fieldnames=prepared_fields, lineterminator="\n")
        writer.writeheader()
        for row, location, flags in zip(
            rows, location_by_row, quality_flags_by_row, strict=True
        ):
            prepared_row = {
                "source_row_number": row["_source_row_number"],
                **{column: row[column] for column in EXPECTED_COLUMNS},
                **location,
                "quality_flags": ";".join(flags),
            }
            writer.writerow(prepared_row)

    numeric_profile = {}
    for column in NUMERIC_COLUMNS:
        values = numeric_values[column]
        numeric_profile[column] = {
            "parsed_count": len(values),
            "parse_error_count": numeric_parse_errors[column],
            "minimum": decimal_to_json(min(values) if values else None),
            "maximum": decimal_to_json(max(values) if values else None),
        }

    profile = {
        "profile_version": "1.0",
        "input_file": input_path.name,
        "file_size_bytes": input_path.stat().st_size,
        "md5": md5_file(input_path),
        "sha256": sha256_file(input_path),
        "reference_boundaries": {
            "adm1": {
                "input_file": adm1_path.name,
                "sha256": sha256_file(adm1_path),
                "feature_count": len(adm1_boundaries),
            },
            "adm2": {
                "input_file": adm2_path.name,
                "sha256": sha256_file(adm2_path),
                "feature_count": len(adm2_boundaries),
            },
        },
        "record_count": len(rows),
        "column_count": len(EXPECTED_COLUMNS),
        "columns": EXPECTED_COLUMNS,
        "blank_counts": blank_counts,
        "unique_nonblank_counts": {
            column: len(unique_values[column]) for column in EXPECTED_COLUMNS
        },
        "numeric_profile": numeric_profile,
        "timestamp_profile": {
            "parsed_count": len(timestamp_values),
            "parse_error_count": timestamp_parse_errors,
            "minimum": min(timestamp_values).isoformat() if timestamp_values else None,
            "maximum": max(timestamp_values).isoformat() if timestamp_values else None,
        },
        "duplicates": {
            "uuid": duplicate_stats(rows, ["uuid"]),
            "osm_key": duplicate_stats(rows, ["osm_type", "osm_id"]),
            "coordinates": duplicate_stats(rows, ["X", "Y"]),
            "normalized_name": duplicate_stats(rows, ["name"], normalized_name=True),
            "exact_source_row": duplicate_stats(rows, EXPECTED_COLUMNS),
        },
        "quality": {
            "rows_with_one_or_more_flags": rows_with_flags,
            "rows_without_flags": len(rows) - rows_with_flags,
            "flag_counts": dict(sorted(quality_flag_counts.items())),
        },
        "location_enrichment": {
            "coordinate_rows": coordinate_rows,
            "rows_assigned_province_and_district": sum(district_counts.values()),
            "coordinate_rows_outside_reference_boundaries": coordinate_rows_outside_boundaries,
            "unique_provinces": len(province_counts),
            "unique_districts": len(district_counts),
            "province_counts": dict(sorted(province_counts.items())),
            "district_counts": dict(sorted(district_counts.items())),
        },
        "prepared_output": prepared_output.name,
    }
    write_json(report_dir / "profile_summary.json", profile)

    print(json.dumps(profile, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
