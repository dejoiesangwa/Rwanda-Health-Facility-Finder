# Phase 5 live load runbook

Run this only after Phase 4 has created `RHFF_OWNER`, `RHFF_APP` and the project
roles in the chosen PDB. The examples use SQLcl/SQL*Plus syntax and deliberately
omit passwords.

## 1. Install structure as the owner

Connect to the chosen PDB as `RHFF_OWNER`, confirm the current container, then
run:

```text
@sql/install_phase5_structure.sql
```

The installer creates the normalized tables, sequences, indexes and staging
contract. It stops at the first Oracle error. The base views are created later
in the Oracle load runner after the data is available.

## 2. Transport the prepared CSV into staging

From the repository root, install the optional Oracle driver and run the
loader. The password is requested with a hidden prompt.

```text
python -m pip install -r python/requirements-oracle.txt
python python/load_oracle.py --dsn localhost:1521/FREEPDB1 --user RHFF_OWNER
```

Replace the service with the lecturer-approved PDB. On a deliberate reload,
add `--replace`; otherwise the loader refuses to overwrite populated staging.

## 3. Validate and normalize in Oracle

Reconnect as `RHFF_OWNER` and run:

```text
@sql/run_phase5_load.sql
```

This seeds lookups, validates staging text, loads locations and facilities,
creates review candidates, recreates the views, asserts exact counts and
gathers optimizer statistics.

## 4. Run database tests

Still as `RHFF_OWNER`:

```text
@sql/07_tests/01_test_constraints.sql
@sql/07_tests/03_test_load_counts.sql
```

Then connect as `RHFF_APP` and run:

```text
@sql/07_tests/02_test_app_view_access.sql
```

The app user must see all 600 directory rows through the granted view and must
not be able to query owner tables directly.

## 5. Save evidence

Spool the commands and outputs, record the PDB/service and Oracle version, and
complete the execution record. Never commit passwords, wallet files or local
connection descriptors containing secrets.

## Optional guarded cleanup

`sql/99_cleanup_phase5.sql` removes only the Phase 5 schema objects after the
operator types the exact phrase `DROP_RHFF_PHASE5`. It preserves the users,
roles and tablespaces created in Phase 4.
