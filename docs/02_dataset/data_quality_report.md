# Data quality report

## Verification result

The project file is a valid CSV with exactly 600 real data rows and 35 columns.
It is a deterministic subset of the verified 1,359-row HDX download; its
selection evidence is stored in `data/raw/selection_manifest.json`. All 600
rows have a unique UUID, unique OpenStreetMap type/ID key, changeset metadata
and numeric completeness value. No exact duplicate source rows were found.

## Main findings

| Finding | Records | Percent |
|---|---:|---:|
| Missing coordinates | 46 | 7.67% |
| Missing facility name | 27 | 4.50% |
| Missing locality in the primary CSV | 596 | 99.33% |
| Missing street address | 589 | 98.17% |
| Coordinates assigned to province and district | 554 | 92.33% |
| Coordinates outside downloaded Rwanda boundaries | 0 | 0.00% |

Only four selected records contain `addr_city`. Therefore the application
cannot rely on source locality text for a useful district filter. The
deterministic spatial join assigns all 554 coordinate records and leaves 46
records honestly unassigned. All 46 missing-coordinate rows are OpenStreetMap
`way` records, and the preparation process does not generate artificial
centroids.

## Coordinate profile

- Parsed longitude values: 554
- Longitude range: 28.8930438951123 to 30.8255862196338
- Parsed latitude values: 554
- Latitude range: -2.74099947433311 to -1.20436067205361
- Numeric parse failures: 0

Every parsed coordinate matched one ADM1 and one ADM2 reference polygon. The
result includes all five provinces and all thirty districts.

## Identifier and duplicate checks

| Check | Duplicate groups | Rows in groups | Extra rows after first |
|---|---:|---:|---:|
| UUID | 0 | 0 | 0 |
| OpenStreetMap type and ID | 0 | 0 | 0 |
| Exact source row | 0 | 0 | 0 |
| Exact coordinate pair | 2 | 6 | 4 |
| Normalized facility name | 12 | 26 | 14 |

Repeated coordinates or names are not automatically duplicates. Several
facilities may share a site or name, and a mapped polygon may use a related
coordinate. The preparation process retains every selected row. Database
uniqueness uses the verified UUID and OpenStreetMap key.

## Timestamp profile

All 600 selected changeset timestamps parsed successfully. They range from 12
August 2011 to 26 September 2026. A recent changeset timestamp means that a
mapping record changed; it does not prove every facility attribute was verified
on that date.

## Sparse fields

The source is highly sparse beyond identifier, type, name and coordinate
attributes. Operational status, bed count, doctor count, nurse count, health
amenity type, insurance, water source, electricity, health area, health zone
and URL are entirely blank. These fields will not be used to make service or
capacity claims.

## Decision

The 600 selected records satisfy the lecturer's minimum of 500 real records,
contain stable unique identifiers and provide useful type and coordinate data.
The project remains a directory and listing-quality prototype. Missing names,
coordinates and addresses become review conditions, not values to be guessed
or silently discarded.
