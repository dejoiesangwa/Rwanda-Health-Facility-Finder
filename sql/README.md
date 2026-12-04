# Oracle SQL and PL/SQL

Scripts are organized in execution order:

1. `00_environment/` — PDB, users, roles and tablespaces
2. `01_schema/` — normalized tables, constraints, sequences and indexes
3. `02_staging/` — raw import objects
4. `03_load/` — validation, transformation and reconciliation
5. `04_plsql/` — packages, procedures, functions and analytics
6. `05_security/` — restrictions, triggers, audit and permissions
7. `06_views/` — reporting and APEX-facing views
8. `07_tests/` — executable database verification
9. `08_integration/` — end-to-end workflow, recovery and execution-plan evidence

Build Phase 5 completes the normalized schema, staging contract, validated
600-row loading pipeline, base views, database tests and guarded schema cleanup.
`install_phase5_structure.sql` creates the structure; after the Python staging
transport, `run_phase5_load.sql` performs all Oracle-side transformation and
reconciliation. Build Phase 6 completes `04_plsql/` with the assessed package,
typed procedures, functions, cursor, bulk processing, analytical view and
transaction tests. Build Phase 7 completes `05_security/` with a secure facade,
Rwanda-time and holiday restrictions, autonomous denied logging, triggers,
least-privilege checks and trace controls. Build Phase 8 extends `06_views/`
with six APEX contract views and exact clean-load reconciliation.
`install_phase8_apex_support.sql` is the Phase 8 database entrypoint; all APEX
modifications continue through the Phase 7 secure facade.

Build Phase 9 adds `run_phase9_owner_tests.sql` and
`run_phase9_app_tests.sql`. Together they verify the final 600-row baseline,
secure workflow, caller-controlled rollback, restrictions, auditing, triggers,
least privilege, APEX KPI contract and a reproducible Oracle execution plan.
Run both entry points from this `sql` directory so their relative includes are
unambiguous.
