# Data quality report

## Verification result

The primary file is a valid CSV with 1,359 data rows and 35 columns. Its MD5
matches the checksum published by HDX. All rows have a unique UUID, a unique
OpenStreetMap type/ID key, changeset metadata and a numeric completeness value.
No exact duplicate source rows were found.

## Main findings

| Finding | Records | Percent |
|---|---:|---:|
| Missing coordinates | 105 | 7.73% |
| Missing facility name | 58 | 4.27% |
| Missing locality in the primary CSV | 1,351 | 99.41% |
| Missing street address | 1,339 | 98.53% |
| Coordinates assigned to province and district | 1,254 | 92.27% |
| Coordinates outside downloaded Rwanda boundaries | 0 | 0.00% |

Only eight records contain `addr_city`. Therefore the application cannot rely
on the primary locality text for a useful district filter. The deterministic
spatial join solves this for the 1,254 records with coordinates and leaves 105
records honestly unassigned. All 105 missing-coordinate rows are OpenStreetMap
`way` records. The preparation process does not generate artificial centroids.

## Coordinate profile

- Parsed longitude values: 1,254
- Longitude range: 28.8743709426794 to 30.8255862196338
- Parsed latitude values: 1,254
- Latitude range: -2.78035326410404 to -1.12541764485158
- Numeric parse failures: 0

Every parsed coordinate matched one ADM1 and one ADM2 reference polygon. The
result includes all five provinces and all thirty districts.

## Identifier and duplicate checks

| Check | Duplicate groups | Rows in groups | Extra rows after first |
|---|---:|---:|---:|
| UUID | 0 | 0 | 0 |
| OpenStreetMap type and ID | 0 | 0 | 0 |
| Exact source row | 0 | 0 | 0 |
| Exact coordinate pair | 5 | 23 | 18 |
| Normalized facility name | 69 | 146 | 77 |

Repeated coordinates or names are not automatically duplicates. Several
facilities may share a site or name, and a mapped polygon may use a related
coordinate. The preparation process retains every row. Build Phase 3 will
define database uniqueness using the verified UUID and OpenStreetMap key.

## Timestamp profile

All 1,359 changeset timestamps parsed successfully. They range from 12 August
2011 to 26 September 2026. A recent changeset timestamp means that a mapping
record changed; it does not prove that every facility attribute was verified on
that date.

## Sparse fields

The source is highly sparse beyond identifier, type, name and coordinate
attributes. Operational status, bed count, doctor count, nurse count, health
amenity type, insurance, water source, electricity, health area, health zone
and URL are entirely blank. These fields will not be used to make service or
capacity claims.

## Decision

The data is acceptable for the project because it exceeds 500 real records,
contains stable unique identifiers and provides useful type and coordinate
data. The project must present itself as a directory and listing-quality
prototype. Missing names, coordinates and addresses become review conditions,
not values to be guessed or silently discarded.
