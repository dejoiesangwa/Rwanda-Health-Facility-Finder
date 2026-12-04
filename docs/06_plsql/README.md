# Phase 6 — PL/SQL business logic

Build Phase 6 turns the normalized database into a controlled application API.
It remains intentionally small: one package owns the listing-review workflow,
three typed correction operations and the required PL/SQL demonstrations.

## What is implemented

- package specification and body with definer rights;
- procedures to open, correct and close reviews;
- two reusable functions;
- named application errors and exception handling;
- savepoints and caller-controlled transactions;
- a parameterized explicit cursor;
- `BULK COLLECT` and `FORALL` candidate synchronization;
- an analytical view using `COUNT`, `AVG` and `DENSE_RANK` windows;
- allowed-operation audit records in the same business transaction;
- role-based package/view grants; and
- positive, negative, bulk, analytics, transaction and application-access tests.

## Important boundary

Phase 6 writes allowed audit evidence but does not yet implement the lecturer's
editing schedule, holiday restriction, denied-operation autonomous logging or
triggers. Those are Phase 7 controls. This separation keeps each examination
concept visible and prevents the current milestone from claiming unfinished
security behavior.

Static verification is complete. The Oracle execution record remains
**Pending live run** until Phase 5 is loaded and the Phase 6 scripts execute in
the selected project PDB.

See [api_reference.md](api_reference.md) for the public API and
[test_runbook.md](test_runbook.md) for the live sequence.

## Oracle references

- [FORALL statement](https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/FORALL-statement.html)
- [Explicit cursor declaration and definition](https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/explicit-cursor-declaration-and-definition.html)
- [Analytic functions](https://docs.oracle.com/en/database/oracle/oracle-database/21/sqlrf/Analytic-Functions.html)
