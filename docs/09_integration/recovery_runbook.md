# Demonstration recovery runbook

## Normal demonstration rule

Use a savepoint before any temporary workflow. Demonstrate the secure package,
show the changed KPI/audit information, and then roll back to the savepoint.
Do not demonstrate by updating owner tables directly.

```sql
SAVEPOINT demo_start;
-- Call RHFF_OWNER.PKG_SECURE_FACILITY_API procedures here.
ROLLBACK TO demo_start;
```

## Confirm the clean baseline

Run as `RHFF_OWNER`:

```sql
@08_integration/01_verify_integrated_state.sql
```

The expected baseline is 600 facilities, 554 with coordinates, 27 missing
names and 73 open reviews. The test also rejects invalid owner objects.

## If a session stops mid-demonstration

1. Issue `ROLLBACK;` in that session before disconnecting.
2. Reconnect as `RHFF_OWNER` to the correct PDB (`XEPDB1`).
3. Run the integrated-state script above.
4. If the baseline is correct, continue. If it is not, stop and inspect the
   changed review/audit rows; do not delete evidence or rerun the data load
   blindly.

Denied audit events use an autonomous transaction and therefore survive a
caller rollback by design. Their presence does not change facilities or
reviews. Existing audit rows are append-only and must never be edited or
deleted for cosmetic cleanup.

## Full rebuild boundary

A full Phase 5 reload is a last resort and must use the guarded cleanup and
documented load runbook. Never drop the PDB, users or tablespaces merely to
recover a demonstration transaction.
