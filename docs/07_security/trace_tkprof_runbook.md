# SQL Trace and TKPROF runbook

This produces real performance evidence from the student's Oracle instance.
Do not create placeholder timings or copy output from another machine.

## Controlled trace sequence

Connect to the project PDB as the identity being demonstrated and run:

```text
@sql/05_security/08_enable_session_trace.sql

SELECT COUNT(*) FROM RHFF_OWNER.VW_FACILITY_DIRECTORY;
SELECT COUNT(*) FROM RHFF_OWNER.VW_AUDIT_ACTIVITY;

@sql/05_security/09_disable_session_trace.sql
```

The enable script captures waits and execution plans but sets `binds => FALSE`
so user-entered values are not written to the trace.

If any traced statement fails, run the disable script before troubleshooting.
Tracing adds overhead and must not remain enabled.

## Locate the trace file

Ask the DBA/lecturer environment owner for the diagnostic trace directory and
the file containing the identifier `RHFF_PHASE7`. A DBA may locate it through
Oracle diagnostic views. Ordinary application users should not receive broad
diagnostic privileges merely for this project.

## Format with TKPROF

From a machine that has Oracle client tools, use the observed paths:

```text
tkprof <observed_trace_file.trc> <phase7_tkprof.txt> sort=exeela,fchela
```

Record the command, Oracle version, trace filename, start/end time and output
checksum. Review parse/execute/fetch counts, elapsed time, logical reads and
the execution plan. Store only the sanitized formatted output required by the
lecturer; never commit credentials or raw files that may contain environment
details.

## Evidence status

Trace and TKPROF output: **Completed on 10 December 2026**.

The sanitized evidence is stored in `trace/rhff_trace_session.txt` and
`trace/rhff_phase10_tkprof.txt`. Bind capture was disabled, and the temporary
direct `ALTER SESSION` privilege used for this controlled trace was revoked as
soon as the trace ended.
