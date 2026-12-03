# Normalization analysis

## Starting source structure

The original CSV is one wide facility extract. It mixes:

- facility identity and source metadata;
- facility type values;
- coordinates;
- repeated textual place names after enrichment; and
- many sparse optional attributes.

The project must also support multiple reviews for one facility. Storing review
details inside the facility row would require repeating columns or duplicating
facility data.

## Unnormalized form

A hypothetical unnormalized application record would look like:

```text
Facility(
  UUID, OSM key, name, type text,
  district name, province name,
  coordinates, source update,
  {review reason, review status, note, editor, dates}...
)
```

Problems:

- A facility can have many reviews.
- Province and district text repeat across many facilities.
- Type text repeats across many facilities.
- Review-reason descriptions repeat across many reviews.
- Updating a province, type or reason name would require many row changes.

## First normal form

First normal form requires atomic values and one value per field.

- Keep one facility per facility row.
- Store longitude and latitude as separate atomic values.
- Move each review into its own listing-review row.
- Keep one controlled reason per review.

This removes the repeating review group.

## Second normal form

The planned tables use single-column surrogate primary keys, so every
non-key attribute depends on the full primary key. Natural alternate keys are
still enforced:

- facility `source_uuid`;
- facility `(osm_type, osm_id)`;
- province code and name;
- district boundary ID and `(province_id, district_name)`;
- facility-type code and name;
- review-reason code; and
- holiday date.

No table contains an attribute that depends on only part of a composite primary
key.

## Third normal form

Third normal form removes transitive dependencies.

### Location

`district_id → province_id → province_name`

Province is therefore stored in `PROVINCE`, district in `DISTRICT`, and only
`district_id` is stored in `FACILITY`. Province is not repeated in the facility
row.

### Facility type

`facility_type_id → type_code, type_name, is_active`

The facility stores the type key, not repeated type descriptions.

### Review reason

`review_reason_id → reason_code, reason_name, automatic_candidate, is_active`

The review stores the reason key, not repeated reason descriptions.

### Review event

`review_id → facility_id, reason_id, status, notes, users, timestamps`

Review attributes describe the review event and not the facility type or
location.

## Resulting third-normal-form tables

| Table | Main dependency |
|---|---|
| `PROVINCE` | `province_id → province_code, province_name` |
| `DISTRICT` | `district_id → province_id, district_name, boundary_id` |
| `FACILITY_TYPE` | `facility_type_id → type_code, type_name, is_active` |
| `FACILITY` | `facility_id → source identifiers, name, type, district, coordinates, source metadata` |
| `REVIEW_REASON` | `review_reason_id → code, name, automatic flag, active flag` |
| `LISTING_REVIEW` | `review_id → facility, reason, status, notes, users, timestamps` |
| `HOLIDAY` | `holiday_id → holiday_date, holiday_name, is_active` |
| `AUDIT_LOG` | `audit_id → event details and before/after evidence` |

`AUDIT_LOG` intentionally stores immutable before/after snapshots in CLOB
fields. It is technical evidence rather than a source for normalized business
reporting. It has no foreign key to the changed row so a denied autonomous log
can survive even when the business transaction rolls back.

## Staging exception

`STG_FACILITY_IMPORT` is intentionally not normalized. It is a temporary
loading contract that receives selected prepared fields as text so invalid
values can be diagnosed before conversion. Application queries never use the
staging table.

## Normalization conclusion

The eight application tables are in third normal form. Lookup data is stored
once, facilities do not repeat province or type descriptions, and reviews can
grow without duplicating facility data. The design remains small enough to
explain and implement with ordinary Oracle constraints and PL/SQL.
