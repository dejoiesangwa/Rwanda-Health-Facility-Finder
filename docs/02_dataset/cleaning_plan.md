# Cleaning and preparation plan

## Principle

Preserve the full-download metadata and checksums, keep the 600-row project
extract reproducible and make every derived change traceable. Cleaning may
standardize structure, but it must not invent facility facts.

## Approved transformations

1. Validate that the CSV has the expected 35 columns in the expected order.
2. Preserve all 600 real rows in the approved deterministic project extract.
3. Add `source_row_number` so every prepared row can be traced to the raw file.
4. Remove leading and trailing whitespace from field values. Do not rewrite
   spelling, punctuation or capitalization in stored source values.
5. Parse coordinates and changeset timestamps for validation only. Preserve the
   original text values in the prepared file.
6. Assign `province_name`, `province_code`, `district_name` and
   `district_boundary_id` through point-in-polygon matching against the
   downloaded boundary files.
7. Set `location_method` to `COORDINATE_SPATIAL_JOIN` only when both province
   and district match.
8. Add semicolon-separated `quality_flags` using transparent rules.
9. Keep repeated names and coordinates. Do not merge records automatically.

## Quality flags

| Flag | Rule | Planned use |
|---|---|---|
| `MISSING_COORDINATES` | Longitude or latitude is blank | Listing-review candidate; no map point or derived district |
| `INVALID_COORDINATES` | Nonblank coordinate cannot parse or is outside global numeric bounds | Reject coordinate value from normalized location fields and flag review |
| `COORDINATE_OUTSIDE_REFERENCE_BOUNDARY` | Valid coordinate matches no Rwanda ADM1/ADM2 polygon | Flag for investigation; do not assign a place |
| `MISSING_DIRECTORY_NAME` | `name` is blank | Listing-review candidate |
| `MISSING_FACILITY_TYPE` | All three type fields are blank | Listing-review candidate |
| `MISSING_SOURCE_LOCALITY` | City, health area and health zone are all blank | Source-quality evidence; derived district may still be available |
| `MISSING_STREET_ADDRESS` | House number, street and postcode are all blank | Listing-review candidate, not a reason to delete the record |
| `DUPLICATE_UUID` | More than one nonblank UUID | Block normalized load pending investigation |
| `DUPLICATE_OSM_KEY` | More than one nonblank OpenStreetMap type/ID pair | Block normalized load pending investigation |

The current source produced four flags: missing coordinates, directory name,
source locality and street address. It produced no invalid coordinate,
duplicate-identifier or missing-type flags.

## Prohibited transformations

- Do not invent a facility name, address, type, status, service or capacity.
- Do not convert a source tag into an official regulatory classification.
- Do not infer district for a record without coordinates.
- Do not treat a repeated name or coordinate as proof of a duplicate.
- Do not remove a row merely because it is incomplete.
- Do not manually overwrite the project extract or boundary files.

## Output

`data/processed/rwanda_healthsites_prepared.csv` contains the original columns,
trimmed values, source row number, derived ADM1/ADM2 fields, location method and
quality flags. It is a reproducible import candidate, not a replacement for the
raw evidence.

Build Phase 3 will translate these findings into normalization, data types,
keys and business rules. Build Phase 5 will still load through a staging area
and reconcile source, prepared and normalized row counts.
