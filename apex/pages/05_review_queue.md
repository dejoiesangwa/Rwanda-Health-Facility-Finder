# Page 5 — Review Queue

Purpose: let an authorized editor apply a verified correction or close an open
review. Apply the `IS_EDITOR` authorization scheme to the page.

## Queue report

Create an Interactive Report using `RHFF_OWNER.VW_APEX_REVIEW_QUEUE`, ordered
by open reviews first and newest opening time first. Link `REVIEW_ID` to page 5
and set `P5_REVIEW_ID = #REVIEW_ID#`. Only show correction regions when the
selected row is `OPEN`.

```sql
select review_id,
       review_status,
       reason_name,
       facility_name,
       type_name,
       province_name,
       district_name,
       opened_at,
       opened_by
  from rhff_owner.vw_apex_review_queue
 order by case review_status when 'OPEN' then 0 else 1 end,
          opened_at desc
```

## Action items and processes

Create `P5_REVIEW_ID` as Hidden, Required and Session State Protected. Create
the following small regions; every region uses `IS_EDITOR`.

| Action | Items | Button request | Process file |
|---|---|---|---|
| Correct name | `P5_NEW_NAME` required, max 200 | `CORRECT_NAME` | `processes/correct_name.sql` |
| Correct type | `P5_NEW_TYPE_CODE`, LOV `FACILITY_TYPES` | `CORRECT_TYPE` | `processes/correct_type.sql` |
| Correct location | `P5_LONGITUDE`, `P5_LATITUDE`, `P5_DISTRICT_BOUNDARY_ID` | `CORRECT_LOCATION` | `processes/correct_location.sql` |
| Close review | `P5_NEW_STATUS` (`RESOLVED`, `DISMISSED`), `P5_RESOLUTION_NOTE` required, max 500 | `CLOSE_REVIEW` | `processes/close_review.sql` |

For each process set **Point = After Submit**, **Server-side Condition = Request
equals the button request**, **Authorization = IS_EDITOR** and copy the matching
versioned PL/SQL block. After success, branch to page 5 and clear the action
items. Never create Automatic Row Processing or direct table DML.
