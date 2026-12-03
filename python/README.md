# Python dataset utility

`select_project_records.py` reproducibly selects exactly 600 real records from
the full Rwanda Healthsites download by stable UUID hash. It does not generate
fictional records. `profile_dataset.py` verifies the expected schema, profiles
the raw source, performs a deterministic point-in-polygon join to Rwanda ADM1
and ADM2 reference boundaries, adds transparent quality flags and writes the
prepared CSV.

Both scripts use only the Python standard library and never invent missing
facility information.

Oracle SQL and PL/SQL will remain responsible for the assessed database logic.
This utility is limited to reproducible source preparation.

`load_oracle.py` is the Phase 5 transport utility. It validates the prepared
CSV contract and inserts exactly 600 rows into `STG_FACILITY_IMPORT` using a
hidden password prompt. It does not normalize, classify or update application
tables; those decisions remain in Oracle SQL.

Install its single optional dependency with:

```text
python -m pip install -r python/requirements-oracle.txt
```
