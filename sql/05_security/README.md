# Security, triggers and auditing

Run `install_security.sql` as `RHFF_OWNER` after Phase 6.

The application role loses direct execution of the Phase 6 core package and
receives only `PKG_SECURE_FACILITY_API`. The facade checks Monday–Friday,
08:00–17:00 Africa/Kigali time and active `HOLIDAY` rows before modifications.

Allowed events remain in the caller's transaction. Denied events are written by
`PKG_RHFF_SECURITY.LOG_DENIED_ATTEMPT` using an autonomous transaction so the
evidence survives the rejected business transaction.

`TRG_AUDIT_LOG_IMMUTABLE` is the simple row trigger that makes audit history
append-only. `TRG_HOLIDAY_AUDIT` is the compound trigger that collects holiday
changes per row and inserts their audit evidence after the statement.

`08_enable_session_trace.sql` and `09_disable_session_trace.sql` bracket a
short trace without recording bind values. The trace file and TKPROF output are
live-environment evidence and are not fabricated in the repository.
