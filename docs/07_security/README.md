# Phase 7 — Security, triggers and auditing

Build Phase 7 adds the security layer around the tested Phase 6 business logic.
The application user executes only `PKG_SECURE_FACILITY_API`; its former grant
on the core package is revoked so the editing policy cannot be bypassed.

## Implemented controls

- Monday–Friday editing from 08:00 inclusive to 17:00 exclusive;
- all schedule decisions evaluated in `Africa/Kigali` time;
- active `HOLIDAY` dates deny modifications for the complete local day;
- allowed operations remain part of the caller's transaction;
- denied operations use an autonomous transaction and survive rollback;
- `AUDIT_LOG` is append-only through a simple trigger;
- holiday configuration changes are recorded by a compound trigger;
- editors query audit evidence through `VW_AUDIT_ACTIVITY`, not the table;
- the application has no direct table DML, core-package access or test-clock
  access;
- quote/comment injection payloads are treated as ordinary values; and
- trace scripts disable bind capture and are paired with an explicit stop.

The office hours are a project policy chosen for a simple examination
demonstration; they are not presented as Rwandan employment law. Public
holidays are administrator-maintained configuration, not fabricated seed data.

## Evidence status

Static verification is complete. Live Oracle execution, trace-file generation
and TKPROF output remain **Pending live run**. The repository contains scripts
and an evidence template but does not invent performance results.

See [security_design.md](security_design.md), [test_runbook.md](test_runbook.md)
and [trace_tkprof_runbook.md](trace_tkprof_runbook.md).

## Oracle references

- [Autonomous transactions](https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/static-sql.html#GUID-7BAB5C28-E274-4FCD-A14E-ADD2CBB3E4F3)
- [CREATE TRIGGER](https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/CREATE-TRIGGER-statement.html)
- [DBMS_SESSION](https://docs.oracle.com/en/database/oracle/oracle-database/21/arpls/DBMS_SESSION.html)
- [SQL Trace and TKPROF](https://docs.oracle.com/en/database/oracle/oracle-database/21/tgsql/performing-application-tracing.html)
