# Phase 7 live test runbook

Prerequisites: complete the Phase 4 environment, Phase 5 load and Phase 6
installation in the same PDB.

## 1. Install as `RHFF_OWNER`

```text
@sql/05_security/install_security.sql
```

The verifier must report two valid package specifications, two valid package
bodies, two enabled triggers, one valid audit view and the expected grants.

## 2. Run owner security tests

```text
@sql/run_phase7_owner_tests.sql
```

The schedule, holiday, trigger and injection tests roll back their business and
configuration rows. The denied-operation test deliberately leaves one
autonomously committed `DENIED` audit row as the required evidence.

## 3. Run application least-privilege test

Reconnect as `RHFF_APP` and run:

```text
@sql/07_tests/13_test_app_security_access.sql
```

Expected: secure facade and audit view succeed; core package, security test
controls, direct facility update and direct audit-table query are denied.

## 4. Produce trace evidence

Follow [trace_tkprof_runbook.md](trace_tkprof_runbook.md). Enable trace only for
the short controlled sequence and always run the disable script, including
after an error.

## 5. Save evidence

Spool installation/tests, capture the audit rows, record Oracle/PDB identities
and complete `execution_record_template.md`. Do not commit passwords, raw trace
files or bind values.

## Optional guarded cleanup

`sql/05_security/99_cleanup_security.sql` requires `DROP_RHFF_PHASE7`. It drops
only Phase 7 objects and restores the Phase 6 core-package grant.
