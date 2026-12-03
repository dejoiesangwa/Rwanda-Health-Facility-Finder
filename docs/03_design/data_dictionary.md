# Data dictionary

The types below are the approved Phase 3 design implemented in Build Phase 5
with explicitly named constraints and sequences.

## PROVINCE

Stores the five Rwanda ADM1 areas from the verified reference boundaries.

| Column | Oracle type | Null | Key/default | Description |
|---|---|---:|---|---|
| `province_id` | `NUMBER(2)` | No | PK, sequence | Internal identifier |
| `province_code` | `VARCHAR2(10)` | No | UK | Reference code such as `RW-01` |
| `province_name` | `VARCHAR2(50)` | No | UK | Province display name |

## DISTRICT

Stores the thirty Rwanda ADM2 areas.

| Column | Oracle type | Null | Key/default | Description |
|---|---|---:|---|---|
| `district_id` | `NUMBER(3)` | No | PK, sequence | Internal identifier |
| `province_id` | `NUMBER(2)` | No | FK to `PROVINCE` | Parent province |
| `district_name` | `VARCHAR2(60)` | No | UK with `province_id` | District display name |
| `boundary_id` | `VARCHAR2(40)` | No | UK | geoBoundaries ADM2 shape ID |

Delete rule: province deletion receives no cascading action.

## FACILITY_TYPE

Stores the small controlled facility categories used by the application.

| Column | Oracle type | Null | Key/default | Description |
|---|---|---:|---|---|
| `facility_type_id` | `NUMBER(2)` | No | PK, sequence | Internal identifier |
| `type_code` | `VARCHAR2(30)` | No | UK | Stable code such as `HOSPITAL` |
| `type_name` | `VARCHAR2(50)` | No | UK | Display name |
| `is_active` | `CHAR(1)` | No | Default `Y`; check `Y/N` | Whether new loads and reviews may select the type |

Planned codes: `HOSPITAL`, `PHARMACY`, `CLINIC`, `DOCTOR`, `DENTIST`,
`LABORATORY`, `ALTERNATIVE_CARE`, `PHYSIOTHERAPY` and `OTHER`.

## FACILITY

Stores the reduced, searchable facility record. Sparse source columns are not
copied into this table.

| Column | Oracle type | Null | Key/default | Description |
|---|---|---:|---|---|
| `facility_id` | `NUMBER(10)` | No | PK, sequence | Internal identifier |
| `source_uuid` | `VARCHAR2(32)` | No | UK | Healthsites source UUID |
| `osm_id` | `NUMBER(20)` | No | UK with `osm_type` | OpenStreetMap identifier |
| `osm_type` | `VARCHAR2(10)` | No | Check `NODE/WAY` | OpenStreetMap object type |
| `facility_name` | `VARCHAR2(200)` | Yes | — | Public listing name; null remains unknown |
| `facility_type_id` | `NUMBER(2)` | No | FK to `FACILITY_TYPE` | Controlled type |
| `district_id` | `NUMBER(3)` | Yes | FK to `DISTRICT`, delete set null | Derived district when coordinates are available |
| `longitude` | `NUMBER(18,15)` | Yes | Range check | Source longitude |
| `latitude` | `NUMBER(18,15)` | Yes | Range check | Source latitude |
| `completeness_score` | `NUMBER(5,2)` | No | Check 0–100 | Healthsites completeness value |
| `source_updated_at` | `TIMESTAMP WITH TIME ZONE` | No | — | Source changeset timestamp |
| `created_at` | `TIMESTAMP WITH TIME ZONE` | No | Default `SYSTIMESTAMP` | Oracle insertion time |

Additional constraints:

- unique `(osm_type, osm_id)`;
- longitude and latitude must both be null or both be non-null;
- longitude from -180 through 180;
- latitude from -90 through 90; and
- facility-type deletion receives no cascading action.

Planned indexes support name, facility type and district searches.

## REVIEW_REASON

Stores controlled reasons for checking a listing.

| Column | Oracle type | Null | Key/default | Description |
|---|---|---:|---|---|
| `review_reason_id` | `NUMBER(2)` | No | PK, sequence | Internal identifier |
| `reason_code` | `VARCHAR2(30)` | No | UK | Stable reason code |
| `reason_name` | `VARCHAR2(100)` | No | — | Display name |
| `automatic_candidate` | `CHAR(1)` | No | Default `N`; check `Y/N` | Whether import quality flags may suggest it |
| `is_active` | `CHAR(1)` | No | Default `Y`; check `Y/N` | Whether editors may open new reviews with it |

Planned reasons include missing name, missing coordinates, missing or unknown
type, outside-boundary coordinates, incomplete address, possible duplicate and
other data issue. Incomplete address is not an automatic candidate.

## LISTING_REVIEW

Stores one review event for one facility and reason.

| Column | Oracle type | Null | Key/default | Description |
|---|---|---:|---|---|
| `review_id` | `NUMBER(10)` | No | PK, sequence | Internal identifier |
| `facility_id` | `NUMBER(10)` | No | FK to `FACILITY`, delete cascade | Reviewed facility |
| `review_reason_id` | `NUMBER(2)` | No | FK to `REVIEW_REASON` | Controlled reason |
| `review_status` | `VARCHAR2(12)` | No | Default `OPEN`; status check | `OPEN`, `RESOLVED` or `DISMISSED` |
| `review_note` | `VARCHAR2(500)` | No | — | What must be verified |
| `opened_by` | `VARCHAR2(128)` | No | Session user | Oracle user that opened the review |
| `opened_at` | `TIMESTAMP WITH TIME ZONE` | No | Default `SYSTIMESTAMP` | Opening time |
| `resolution_note` | `VARCHAR2(500)` | Yes | Required when closed | Resolution explanation |
| `closed_by` | `VARCHAR2(128)` | Yes | Required when closed | Oracle user that closed the review |
| `closed_at` | `TIMESTAMP WITH TIME ZONE` | Yes | Required when closed | Closing time |

A function-based unique index will prevent more than one open review for a
facility/reason pair. Status consistency is enforced by constraints and PL/SQL.

## HOLIDAY

Stores dates on which restricted modifications are denied.

| Column | Oracle type | Null | Key/default | Description |
|---|---|---:|---|---|
| `holiday_id` | `NUMBER(5)` | No | PK, sequence | Internal identifier |
| `holiday_date` | `DATE` | No | UK; time truncated | Restricted calendar date |
| `holiday_name` | `VARCHAR2(100)` | No | — | Holiday description |
| `is_active` | `CHAR(1)` | No | Default `Y`; check `Y/N` | Whether the date currently blocks DML |

## AUDIT_LOG

Stores immutable evidence for allowed and denied operations.

| Column | Oracle type | Null | Key/default | Description |
|---|---|---:|---|---|
| `audit_id` | `NUMBER(20)` | No | PK, sequence | Audit identifier |
| `event_timestamp` | `TIMESTAMP WITH TIME ZONE` | No | Default `SYSTIMESTAMP` | Event time |
| `db_username` | `VARCHAR2(128)` | No | Session user | Oracle user responsible |
| `action_name` | `VARCHAR2(30)` | No | — | Procedure or DML action |
| `object_name` | `VARCHAR2(30)` | No | — | Affected table or logical object |
| `record_key` | `VARCHAR2(100)` | Yes | — | Affected business or primary key |
| `outcome` | `VARCHAR2(10)` | No | Check `ALLOWED/DENIED` | Result of the attempted operation |
| `reason_text` | `VARCHAR2(500)` | Yes | — | Denial or business explanation |
| `old_values` | `CLOB` | Yes | — | Before-state evidence |
| `new_values` | `CLOB` | Yes | — | After-state or attempted values |

The audit table deliberately has no foreign key to a business record. This
allows denied autonomous logs to survive a rolled-back transaction.

## STG_FACILITY_IMPORT

Temporary loading table for the reduced prepared-data contract. Application
queries do not use this table. Except for the generated staging key, fields are
loaded as text and converted during validation.

| Column | Oracle type | Null | Source |
|---|---|---:|---|
| `staging_id` | `NUMBER(10)` | No | Sequence |
| `source_row_number` | `VARCHAR2(10)` | No | Prepared CSV |
| `source_uuid` | `VARCHAR2(40)` | No | `uuid` |
| `osm_id_text` | `VARCHAR2(30)` | No | `osm_id` |
| `osm_type_text` | `VARCHAR2(20)` | No | `osm_type` |
| `facility_name` | `VARCHAR2(400)` | Yes | `name` |
| `source_amenity` | `VARCHAR2(100)` | Yes | `amenity` |
| `source_healthcare` | `VARCHAR2(100)` | Yes | `healthcare` |
| `longitude_text` | `VARCHAR2(50)` | Yes | `X` |
| `latitude_text` | `VARCHAR2(50)` | Yes | `Y` |
| `completeness_text` | `VARCHAR2(30)` | No | `completeness` |
| `source_updated_text` | `VARCHAR2(50)` | No | `changeset_timestamp` |
| `province_name` | `VARCHAR2(100)` | Yes | Derived ADM1 |
| `province_code` | `VARCHAR2(20)` | Yes | Derived ADM1 |
| `district_name` | `VARCHAR2(100)` | Yes | Derived ADM2 |
| `district_boundary_id` | `VARCHAR2(60)` | Yes | Derived ADM2 |
| `location_method` | `VARCHAR2(40)` | Yes | Prepared spatial-join evidence |
| `quality_flags` | `VARCHAR2(500)` | Yes | Prepared flags |
| `load_status` | `VARCHAR2(10)` | No | Oracle load state: `PENDING`, `VALID`, `REJECTED` or `LOADED` |
| `validation_message` | `VARCHAR2(1000)` | Yes | Semicolon-delimited validation failures |
| `processed_at` | `TIMESTAMP WITH TIME ZONE` | Yes | Most recent validation/load processing time |

This table uses only fields needed for the prototype. The immutable 600-row
project extract and its selection manifest remain the complete source evidence.
