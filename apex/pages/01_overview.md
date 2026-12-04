# Page 1 — Overview

Purpose: give the examiner a quick, database-driven picture of the directory.
All regions refresh after a successful review action.

## KPI Cards

Create a Cards region using:

```sql
select total_facilities,
       facilities_with_coordinates,
       facilities_missing_names,
       open_reviews
  from rhff_owner.vw_apex_dashboard_kpi
```

Create four cards from the four returned values. Do not type the values into
APEX; the clean load currently returns 600, 554, 27 and 73.

## Facilities by Province

Create a horizontal Bar chart. Label column: `PROVINCE_LABEL`; value column:
`FACILITY_COUNT`.

```sql
select nvl(province_name, 'Unassigned') as province_label,
       count(*) as facility_count
  from rhff_owner.vw_apex_facility_directory
 group by nvl(province_name, 'Unassigned')
 order by facility_count desc, province_label
```

## Facilities by Type

Create a Donut chart with `TYPE_NAME` as label and `FACILITY_COUNT` as value.

```sql
select type_name, count(*) as facility_count
  from rhff_owner.vw_apex_facility_directory
 group by type_name
 order by facility_count desc, type_name
```

## Open Reviews by Reason

Create a horizontal Bar chart with `REASON_NAME` as label and `REVIEW_COUNT`
as value. Apply the `IS_EDITOR` authorization scheme to this region.

```sql
select reason_name, count(*) as review_count
  from rhff_owner.vw_apex_review_queue
 where review_status = 'OPEN'
 group by reason_name
 order by review_count desc, reason_name
```
