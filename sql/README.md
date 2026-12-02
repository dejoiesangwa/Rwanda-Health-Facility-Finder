# Oracle SQL and PL/SQL

Scripts will be added in execution order:

1. `00_environment/` — PDB, users, roles and tablespaces
2. `01_schema/` — normalized tables, constraints, sequences and indexes
3. `02_staging/` — raw import objects
4. `03_load/` — validation, transformation and reconciliation
5. `04_plsql/` — packages, procedures, functions and analytics
6. `05_security/` — restrictions, triggers, audit and permissions
7. `06_views/` — reporting and APEX-facing views
8. `07_tests/` — executable database verification

No database implementation is included in Build Phase 1.
