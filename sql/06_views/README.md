# Reporting views

Phase 5 creates four base views for the later PL/SQL and APEX work:

- `VW_FACILITY_DIRECTORY` — searchable facility, type and location fields;
- `VW_REVIEW_QUEUE` — review details with facility context;
- `VW_FACILITY_TYPE_SUMMARY` — counts by controlled type; and
- `VW_LOAD_RECONCILIATION` — staged, loaded, rejected and normalized totals.

Only these approved views are granted to `RHFF_READ_ROLE`. Core tables remain
ungranted to the application roles.
