# Page 4 — Map

Purpose: provide an optional geographic view without making the examination
depend on external map tiles.

Create an APEX Map region using:

```sql
select facility_id,
       display_name,
       type_name,
       province_name,
       district_name,
       longitude,
       latitude
  from rhff_owner.vw_apex_facility_directory
 where coordinate_status = 'Available'
```

Set Geometry Source to **Longitude/Latitude Columns**, Longitude to
`LONGITUDE`, Latitude to `LATITUDE`, and tooltip to `DISPLAY_NAME`. Link a point
to page 3 with `P3_FACILITY_ID = &FACILITY_ID.` and a checksum.

The clean load plots 554 of 600 listings. Add a Static Content region saying
that 46 source records have no coordinates and are intentionally excluded.
If map tiles are unavailable during the examination, demonstrate page 2
instead; the directory is the primary interface.
