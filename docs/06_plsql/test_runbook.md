# Phase 6 live test runbook

Prerequisites: complete the Phase 4 environment and Phase 5 600-row load.

## 1. Install as `RHFF_OWNER`

```text
@sql/04_plsql/install_plsql.sql
```

The verification step must report a valid package specification/body, all nine
public subprograms, the editor-role grant and the analytical view.

## 2. Run owner-side tests

```text
@sql/run_phase6_owner_tests.sql
```

The tests use savepoints and roll back their temporary reviews, corrections,
facilities and allowed-audit rows. The original 600 facilities remain intact.

## 3. Run application-access test

Reconnect as `RHFF_APP` to the same PDB and run:

```text
@sql/07_tests/08_test_app_package_access.sql
```

This confirms the app user can execute the approved package and query the
analytical view through roles. The Phase 5 table-denial test should continue to
pass.

This is the Phase 6 checkpoint test. After installing Phase 7, direct access to
the core package is intentionally revoked; use
`sql/07_tests/13_test_app_security_access.sql` instead.

## 4. Save observed evidence

Spool the install and test output. Record the Oracle version, PDB, connected
users, package/view validity and every test result in the execution record.
Never place passwords in the spool or repository.

## Optional guarded cleanup

`sql/04_plsql/99_cleanup_plsql.sql` requires the exact confirmation
`DROP_RHFF_PHASE6`. It removes only the Phase 6 package and analytical view.
