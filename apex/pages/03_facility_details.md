# Page 3 — Facility Details

Purpose: show one listing and let an authorized editor open a review.

Create hidden item `P3_FACILITY_ID` as **Session State Protected — Checksum
Required**. The details region uses:

```sql
select display_name,
       source_uuid,
       osm_type || ' ' || osm_id as source_object,
       type_name,
       province_name,
       district_name,
       longitude,
       latitude,
       coordinate_status,
       completeness_score,
       source_updated_at,
       open_review_count
  from rhff_owner.vw_apex_facility_directory
 where facility_id = :P3_FACILITY_ID
```

The Review History report uses:

```sql
select review_id,
       review_status,
       reason_name,
       review_note,
       opened_by,
       opened_at,
       resolution_note,
       closed_by,
       closed_at
  from rhff_owner.vw_apex_review_queue
 where facility_id = :P3_FACILITY_ID
 order by opened_at desc
```

Apply `IS_EDITOR` to the history region if visitor users should not see editor
metadata.

## Flag for Review

Apply `IS_EDITOR` to the entire region. Add:

- `P3_REASON_CODE`: Select List using shared LOV `REVIEW_REASONS`, required.
- `P3_REVIEW_NOTE`: Text Area, required, maximum length 500.
- `P3_NEW_REVIEW_ID`: Hidden, Protected.
- `OPEN_REVIEW`: Button with Database Action `Defined by Dynamic Action` or
  Submit Page; request value `OPEN_REVIEW`.

Create an After Submit PL/SQL process by copying
`apex/processes/open_review.sql`. On success, branch back to page 3 and show
`Review &P3_NEW_REVIEW_ID. opened.`. Do not add `COMMIT`; APEX completes the
successful request transaction and rolls back a failed one.
