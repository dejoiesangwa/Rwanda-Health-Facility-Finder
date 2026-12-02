# Python dataset utility

`profile_dataset.py` verifies the expected Rwanda Healthsites schema, profiles
the raw source, performs a deterministic point-in-polygon join to Rwanda ADM1
and ADM2 reference boundaries, adds transparent quality flags and writes the
prepared CSV.

The script uses only the Python standard library. It does not modify the raw
files or invent missing facility information.

Oracle SQL and PL/SQL will remain responsible for the assessed database logic.
This utility is limited to reproducible source preparation.
