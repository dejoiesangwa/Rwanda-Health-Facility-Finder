# Schema and data loading evidence

Build Phase 5 implements the normalized Oracle schema and a reproducible load
for exactly 600 real Rwanda Healthsites records.

## Delivered artifacts

- eight normalized application tables and one staging table;
- explicitly named keys, checks, referential actions, sequences and indexes;
- a Python transport utility that inserts the prepared CSV into staging;
- Oracle validation, transformation, lookup seeding and merge scripts;
- automatic review candidates for missing names or coordinates;
- four read-only reporting views and least-privilege view grants;
- exact reconciliation assertions and executable constraint/access tests; and
- guarded Phase 5 cleanup that preserves the Phase 4 environment.

Python is used only to transport CSV values. Oracle SQL performs conversion,
validation, classification, normalization and reconciliation.

## Evidence status

Static verification and Python loader unit tests are complete. The live Oracle
execution record remains **Pending live run** until the scripts are executed in
the student's selected PDB. Do not treat the expected counts below as a claim
that a particular Oracle instance has already been loaded.

Expected successful reconciliation:

| Measure | Expected |
|---|---:|
| Staged rows | 600 |
| Loaded facilities | 600 |
| Rejected rows | 0 |
| Provinces | 5 |
| Districts | 30 |
| Facilities with coordinates and district | 554 |
| Facilities without coordinates or district | 46 |
| Missing-name candidates | 27 |
| Missing-coordinate candidates | 46 |
| Total automatic open reviews | 73 |

Use [load_runbook.md](load_runbook.md) for the live sequence and copy
[execution_record_template.md](execution_record_template.md) into the final
test evidence after the run.
