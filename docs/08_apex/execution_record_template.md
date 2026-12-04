# Phase 8 live execution record

Status: **PENDING — fill only from the real Oracle APEX environment.**

## Local availability check — 4 December 2026

A read-only SYSDBA check confirmed that local Oracle XE 21c was running and
that its open PDBs were readable. `DBA_REGISTRY` returned no `APEX` component
and `DBA_USERS` returned neither `RHFF_OWNER` nor `RHFF_APP` in the checked
PDBs. Therefore no APEX workspace build or export was claimed. Install the
project database phases in the chosen PDB and obtain an APEX-enabled workspace
before completing the record below.

## Environment

| Item | Observed value |
|---|---|
| Execution date/time and timezone | PENDING |
| Oracle Database version | PENDING |
| PDB/service name | PENDING |
| APEX version | PENDING |
| Workspace (non-secret identifier) | PENDING |
| Parsing schema | expected `RHFF_APP` |
| Application ID | expected `100`, PENDING |

## Database contract results

| Check | Expected | Observed |
|---|---:|---:|
| Valid APEX views | 6 | PENDING |
| Facilities | 600 | PENDING |
| Coordinate-ready facilities | 554 | PENDING |
| Missing facility names | 27 | PENDING |
| Baseline open reviews | 73 | PENDING |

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
