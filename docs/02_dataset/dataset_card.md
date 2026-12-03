# Dataset card

## Dataset purpose

The project uses public facility-level data to build an educational Rwanda
health-facility directory and listing-review workflow. The source supports
facility search and data-quality demonstrations. It does not establish whether
a facility is currently open, officially licensed, adequately staffed or able
to provide a particular medical service.

## Primary source

| Item | Verified value |
|---|---|
| Dataset | Rwanda Healthsites |
| Publisher shown by HDX | Open Healthsite Consulting |
| Catalogue | Humanitarian Data Exchange (HDX) |
| Dataset page | <https://data.humdata.org/dataset/rwanda-healthsites> |
| CSV resource | `rwanda-healthsites-csv` |
| Resource file | `rwanda.csv` |
| Resource last modified | 29 September 2026 |
| Download date | 2 December 2026 |
| Licence shown by HDX | Open Database Licence (ODbL) |
| Full download records | 1,359 |
| Project records | **600 real records** |
| Source columns retained | 35 |
| Full download size | 247,283 bytes |
| Project extract size | 108,544 bytes |
| Published MD5 | `0bc437991bd1937c545a2e77111111e4` |
| Full download SHA-256 | `4a056c8b7d34a4e27c54e809bfa566d3f4e2f14aaa66e8fba2a87c91479dfa56` |
| Project extract SHA-256 | `8266fd1637eec99130e2df0a3880f7f7edca038cb15d17d6a66adac38b8add64` |

The full download's MD5 matched the checksum published in the HDX API
metadata. The repository deliberately uses exactly 600 of those real rows to
keep the examination project manageable. `python/select_project_records.py`
ranks source UUIDs by SHA-256, takes 600 and restores source order. The source
checksum, selected line numbers and extract checksum are preserved in
`data/raw/selection_manifest.json`. No synthetic facility is created.

## Geographic reference source

The project extract contains coordinates for 554 records but useful locality
text for only four records. To support the promised location filter without
inventing place names, the preparation process uses simplified Rwanda ADM1 and
ADM2 boundaries published by geoBoundaries through HDX.

| Item | ADM1 | ADM2 |
|---|---|---|
| File | `geoBoundaries-RWA-ADM1_simplified.geojson` | `geoBoundaries-RWA-ADM2_simplified.geojson` |
| Administrative units | 5 provinces | 30 districts |
| Resource last modified | 26 August 2025 | 26 August 2025 |
| Verified SHA-256 | `426c73767ed4bed8b2d92890eaeb2ce8906d5f07e9367dba3330077abcdcc383` | `56b0995c7a7735847659b766e00c5cfa29b1b3a197f231dc396f399948c46c09` |
| Licence shown by HDX | ODbL | ODbL |

The boundary files are reference data. A point-in-polygon spatial join assigns
province and district names only when a facility has valid source coordinates.
No place is inferred for a record without coordinates.

## Source fields

The primary CSV includes identifiers, coordinates, facility tags, facility
name, selected operator and accessibility attributes, address fields and
OpenStreetMap changeset metadata. The complete verified column list and counts
are in `profile_summary.json` and `column_profile.csv`.

Fields completely blank in the 600-row extract include operational status,
beds, doctors, nurses, health amenity type, insurance, water source,
electricity, health area, health zone and URL. The application must not display
invented values for those fields.

## Population and coverage

- All 600 rows have a unique UUID and unique OpenStreetMap type/ID key.
- 554 rows have coordinates and were assigned to one province and district.
- Those assignments cover all 5 provinces and all 30 districts.
- 46 rows have no source coordinates and remain without a derived location.
  All 46 are OpenStreetMap `way` records; no artificial point is manufactured.
- 27 rows have no facility name.
- 596 rows have no locality in the primary CSV.
- 589 rows have no street-address component.

The source is a Rwanda-specific extract. Every selected record with coordinates
fell inside the downloaded Rwanda ADM1 and ADM2 reference boundaries.

## Facility categories

The selected data's `amenity` field contains 330 hospitals, 220 pharmacies, 42
clinics, 5 doctors entries and 1 dentist; 2 rows have no `amenity` value and are
resolved from `healthcare` as laboratories. These are source tags, not a
clinical or regulatory classification. The controlled mapping is documented in
the Phase 3 source-to-target mapping.

## Privacy and sensitivity

The download contains facility metadata, not patient records. No patient,
diagnosis or appointment data is included. Facility names and operators are
public directory attributes. The project will not introduce personal medical
information.

## Licence and attribution

Both datasets are identified by HDX as ODbL data. The project includes an ODbL
notice in `data/ODBL_NOTICE.md`, preserves source metadata and publishes the
method used to create the project extract and prepared derivative. The official
licence text is at <https://opendatacommons.org/licenses/odbl/1-0/>.

## Appropriate use

This dataset is suitable for an academic directory, search, normalization,
quality-review and auditing demonstration. It is not suitable for emergency
routing, clinical decisions or claims about current services without separate
authoritative verification.
