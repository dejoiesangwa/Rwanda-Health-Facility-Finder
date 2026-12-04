# Page 2 — Facility Directory

Purpose: search the 600 real facility listings without editing the data.

## Filter items

Create a region with these items and enable **Partial Page Refresh**:

| Item | Type | Source |
|---|---|---|
| `P2_NAME` | Text Field | no source |
| `P2_TYPE_CODE` | Select List | shared LOV `FACILITY_TYPES`; include null `All types` |
| `P2_PROVINCE` | Select List | SQL below; include null `All provinces` |
| `P2_DISTRICT_ID` | Select List | shared LOV `DISTRICTS`; include null `All districts` |
| `P2_REVIEW_STATE` | Select List | static `ALL;OPEN;NONE`; default `ALL` |

Province LOV:

```sql
select province_name display_value, province_name return_value
  from rhff_owner.vw_apex_facility_directory
 where province_name is not null
 group by province_name
 order by province_name
```

Add a Search button that submits or refreshes the report, and a Clear button
that clears page 2 cache.

## Facility Interactive Report

```sql
select facility_id,
       display_name,
       type_name,
       province_name,
       district_name,
       coordinate_status,
       source_updated_at,
       open_review_count
  from rhff_owner.vw_apex_facility_directory
 where (:P2_NAME is null
        or lower(display_name) like '%' || lower(trim(:P2_NAME)) || '%')
   and (:P2_TYPE_CODE is null or type_code = :P2_TYPE_CODE)
   and (:P2_PROVINCE is null or province_name = :P2_PROVINCE)
   and (:P2_DISTRICT_ID is null or district_id = :P2_DISTRICT_ID)
   and (nvl(:P2_REVIEW_STATE, 'ALL') = 'ALL'
        or (:P2_REVIEW_STATE = 'OPEN' and open_review_count > 0)
        or (:P2_REVIEW_STATE = 'NONE' and open_review_count = 0))
```

Set **Page Items to Submit** to all five filter items. Link `DISPLAY_NAME` to
page 3 and pass `P3_FACILITY_ID = #FACILITY_ID#`. Hide the numeric ID column.
