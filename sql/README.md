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

Build Phase 4 completes `00_environment/` with an existing-PDB installer,
optional dedicated-PDB creation, least-privilege users and roles, verification
and guarded cleanup. Schema DDL begins in Build Phase 5.
