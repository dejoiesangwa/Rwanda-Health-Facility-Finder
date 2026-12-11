# SQL Trace and TKPROF evidence

This directory contains sanitized evidence generated from the live Oracle XE
21c environment on 10 December 2026.

- `rhff_trace_session.txt` records the controlled SQL*Plus trace sequence and
  verified query results.
- `rhff_phase10_tkprof.txt` is the formatted TKPROF output. It records Oracle
  parse/execute/fetch statistics and execution plans while replacing the
  machine-specific diagnostic directory with a neutral placeholder.
- Trace settings enabled waits and plan statistics but disabled bind capture.
- `ALTER SESSION` was granted directly to `RHFF_OWNER` only for the trace and
  revoked immediately after the session completed.

Raw `.trc` files and credentials are intentionally excluded from Git.
