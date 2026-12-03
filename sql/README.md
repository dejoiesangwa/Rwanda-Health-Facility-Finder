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

Build Phase 5 completes the normalized schema, staging contract, validated
600-row loading pipeline, base views, database tests and guarded schema cleanup.
`install_phase5_structure.sql` creates the structure; after the Python staging
transport, `run_phase5_load.sql` performs all Oracle-side transformation and
reconciliation. Build Phase 6 adds the assessed PL/SQL business package.
