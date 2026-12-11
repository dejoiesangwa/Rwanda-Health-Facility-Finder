# Phase 8 live execution record template

This pre-build template is retained for reproducibility. The completed record
is `live_execution_record.md`.

Status: **PLATFORM VERIFIED — application pages, smoke tests and export pending.**

## Local availability check — 4 December 2026

The project database and Oracle APEX were installed after the initial
availability check. `DBA_REGISTRY` now reports Oracle APEX 24.2.0 as `VALID`
with zero invalid `APEX_240200` objects. ORDS 26.3.1 is configured with an
isolated Microsoft OpenJDK 21 runtime, and the local APEX sign-in endpoint
returned HTTP 200. `RHFF_WORKSPACE` is associated with `RHFF_APP`; one
administrator/editor and one visitor account were created locally. Passwords
are not recorded in Git.

## Environment

| Item | Observed value |
|---|---|
| Execution date/time and timezone | 4 December 2026, Africa/Cairo |
| Oracle Database version | Oracle Database XE 21c |
| PDB/service name | `XEPDB1` |
| APEX version | 24.2.0 (`VALID`) |
| ORDS / Java | ORDS 26.3.1 / Microsoft OpenJDK 21.0.13.1 |
| Workspace (non-secret identifier) | `RHFF_WORKSPACE` |
| Parsing schema | `RHFF_APP` |
| Application ID | expected `100`, PENDING |

## Database contract results

| Check | Expected | Observed |
|---|---:|---:|
| Valid APEX views | 6 | 6 |
| Facilities | 600 | 600 |
| Coordinate-ready facilities | 554 | 554 |
| Missing facility names | 27 | 27 |
| Baseline open reviews | 73 | 73 |

## APEX smoke tests

| Test | Result/evidence |
|---|---|
| Visitor can open pages 1–4 | PENDING |
| Visitor cannot see editor actions/page 5 | PENDING |
| Editor can open a review through secure API | PENDING |
| Dashboard/queue refresh reflects transaction | PENDING |
| Editor can apply typed correction and close review | PENDING |
| Restricted action shows friendly error and denied audit | PENDING |
| Optional map plots only coordinate-ready rows | PENDING |

## Export evidence

| Item | Value |
|---|---|
| Complete export path | PENDING |
| Split export path | PENDING |
| Export timestamp | PENDING |
| SHA-256 | PENDING |
| Test import result | PENDING |

Attach only sanitized screenshots/output. Never record passwords, cookies or
private connection strings.
