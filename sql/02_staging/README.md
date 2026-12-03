# Facility import staging

`STG_FACILITY_IMPORT` receives 17 prepared source/enrichment fields as text,
plus four technical fields used to validate and reconcile the load. It is not
an application table and is not exposed to the read or editor roles.

The Python loader inserts only into this table. All numeric/date conversion,
facility-type mapping, normalization and rejection decisions remain in Oracle
SQL scripts under `sql/03_load/`.
