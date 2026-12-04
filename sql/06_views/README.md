# Reporting views

Phase 5 creates four base views for the later PL/SQL and APEX work:

- `VW_FACILITY_DIRECTORY` — searchable facility, type and location fields;
- `VW_REVIEW_QUEUE` — review details with facility context;
- `VW_FACILITY_TYPE_SUMMARY` — counts by controlled type; and
- `VW_LOAD_RECONCILIATION` — staged, loaded, rejected and normalized totals.

Only these approved views are granted to `RHFF_READ_ROLE`. Core tables remain
ungranted to the application roles.

Phase 8 adds a narrower interface contract:

- `VW_APEX_DASHBOARD_KPI` — the four overview totals;
- `VW_APEX_FACILITY_DIRECTORY` — search, detail, chart and map columns;
- `VW_APEX_REVIEW_QUEUE` — editor review context;
- `VW_APEX_TYPE_LOV`, `VW_APEX_REASON_LOV` and `VW_APEX_DISTRICT_LOV` —
  controlled APEX list values.

Run `install_apex_views.sql` as `RHFF_OWNER` after Phase 7. Its verification
expects the clean 600-row baseline and stops on any mismatch.
