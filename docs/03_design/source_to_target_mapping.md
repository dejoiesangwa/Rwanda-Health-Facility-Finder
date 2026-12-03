# Source-to-target mapping

## Reduced import contract

The raw CSV retains all 35 source columns. The Oracle staging contract uses ten
source fields, five derived location fields, the source row number and quality
flags. Sparse fields that do not support the approved use cases are not loaded
into application tables.

| Prepared field | Staging field | Final target | Rule |
|---|---|---|---|
| `source_row_number` | `source_row_number` | Load evidence only | Trace rejected or questioned rows back to the CSV |
| `uuid` | `source_uuid` | `FACILITY.source_uuid` | Trim; require nonblank; enforce unique |
| `osm_id` | `osm_id_text` | `FACILITY.osm_id` | Convert to number; require nonblank |
| `osm_type` | `osm_type_text` | `FACILITY.osm_type` | Trim and uppercase; permit `NODE` or `WAY` |
| `name` | `facility_name` | `FACILITY.facility_name` | Trim; blank becomes null; never invent a name |
| `amenity` | `source_amenity` | `FACILITY_TYPE` lookup | Apply mapping precedence below |
| `healthcare` | `source_healthcare` | `FACILITY_TYPE` lookup | Fallback when amenity is blank or supporting value agrees |
| `X` | `longitude_text` | `FACILITY.longitude` | Convert to number; blank becomes null |
| `Y` | `latitude_text` | `FACILITY.latitude` | Convert to number; blank becomes null |
| `completeness` | `completeness_text` | `FACILITY.completeness_score` | Convert to number and validate 0–100 |
| `changeset_timestamp` | `source_updated_text` | `FACILITY.source_updated_at` | Parse source timezone and store with time zone |
| `province_name` | `province_name` | `PROVINCE.province_name` | Insert distinct verified values |
| `province_code` | `province_code` | `PROVINCE.province_code` | Insert distinct verified values |
| `district_name` | `district_name` | `DISTRICT.district_name` | Insert distinct verified values when present |
| `district_boundary_id` | `district_boundary_id` | `DISTRICT.boundary_id` | Unique boundary reference |
| `location_method` | `location_method` | Validation evidence | Accept district only when value is `COORDINATE_SPATIAL_JOIN` |
| `quality_flags` | `quality_flags` | Review-candidate query | Split only for candidate reporting; do not store as facility text |

Oracle also maintains three technical staging fields: `load_status`,
`validation_message` and `processed_at`. Python never assigns final validation
results; the Oracle validation and load scripts own those values.

## Facility-type mapping

`amenity` has priority because it is populated for 598 selected rows. `healthcare` is
used as the fallback when `amenity` is blank. The mapping covers every current
record.

| Priority rule | Controlled type | Current records |
|---|---|---:|
| `amenity = hospital`, or blank amenity with `healthcare = hospital` | `HOSPITAL` | 330 |
| `amenity in (pharmacy, drugstore)`, or blank amenity with `healthcare = pharmacy` | `PHARMACY` | 220 |
| `amenity = clinic`, or blank amenity with `healthcare in (clinic, centre)` | `CLINIC` | 42 |
| `amenity = doctors`, or blank amenity with `healthcare = doctor` | `DOCTOR` | 5 |
| `amenity = dentist`, or blank amenity with `healthcare = dentist` | `DENTIST` | 1 |
| Blank amenity with `healthcare = laboratory` | `LABORATORY` | 2 |
| Blank amenity with `healthcare = alternative` | `ALTERNATIVE_CARE` | 0 |
| Blank amenity with `healthcare = physiotherapist` | `PHYSIOTHERAPY` | 0 |
| Any future unmapped or missing combination | `OTHER` and review candidate | 0 current |

The current counts total 600. Source values remain available in staging for
reconciliation but are not repeated in the final facility row.

## Source columns intentionally excluded from application tables

These fields remain in the immutable 600-row project extract but are not needed by the
approved prototype:

- `operator`, `source`, `speciality`, `operator_type`;
- `operational_status`, `opening_hours`;
- `beds`, `staff_doctors`, `staff_nurses`;
- `health_amenity_type`, `dispensing`, `wheelchair`, `emergency`;
- `insurance`, `water_source`, `electricity`;
- `is_in_health_area`, `is_in_health_zone`, `url`;
- `addr_housenumber`, `addr_street`, `addr_postcode`, `addr_city`; and
- `changeset_id`, `changeset_version`.

Many are entirely blank or too sparse to support a reliable application
feature. Excluding them keeps the database understandable without deleting the
selected source evidence.

## Load reconciliation

The loading scripts must report:

```text
prepared rows = staged rows
staged rows = accepted facility rows + rejected rows
accepted source UUID count = accepted facility row count
```

The current prepared source contains 600 rows. The target is to load all 600
because each row has a valid UUID, OpenStreetMap key and resolvable type.
Missing name, coordinates or district remain nullable review conditions.
