# Live Oracle execution record

- Execution date: 4 December 2026
- Machine: student's local Windows computer
- Database: Oracle Database XE 21c
- Container: `XEPDB1`

No password, connection string containing a password, trace file or
machine-specific datafile path is included in this record.

## Installed project state

| Check | Observed result |
|---|---:|
| Staged records | 600 |
| Loaded staging records | 600 |
| Rejected staging records | 0 |
| Facilities | 600 |
| Provinces | 5 |
| Districts | 30 |
| Facilities with coordinate pairs | 554 |
| Facilities with missing names | 27 |
| Open listing reviews | 73 |
| APEX contract views | 6 |

The data was transported from the repository's prepared CSV through the Python
staging loader. Oracle SQL performed validation, normalization, classification
and reconciliation. No fictional facility records were generated.

## Executed checks

- Phase 5 load reconciliation passed with 600 loaded and zero rejected.
- Phase 6 positive, negative, explicit-cursor, bulk, analytics and transaction
  tests passed.
- Phase 7 schedule, holiday, autonomous denial, trigger, injection-value and
  least-privilege application tests passed.
- Phase 8 owner and restricted-account APEX view reconciliation passed with
  KPI values `600 / 554 / 27 / 73`.
- The Phase 9 integrated workflow and recovery results are recorded by the
  repository runners and leave the 600-row baseline unchanged.
- The final owner runner passed every integrated and regression test. Oracle's
  displayed plan used `INDEX RANGE SCAN` on `IDX_FACILITY_NAME_UPPER` (plan hash
  `3238952664`).
- The final `RHFF_APP` runner passed view access, table denial, secure-facade
  enforcement and the `600 / 554 / 27 / 73` APEX KPI contract.

## Runtime components

- Oracle APEX 24.2 was installed into `XEPDB1` from Oracle's verified English
  distribution.
- Oracle REST Data Services 26.3.1 was installed and configured for `XEPDB1`
  with an isolated Microsoft OpenJDK 21.0.13.1 runtime, so the system Java 26
  installation is not used by ORDS. The warmed local APEX sign-in endpoint
  returned HTTP 200 on port 8181.
- `RHFF_WORKSPACE` was created for `RHFF_APP` with separate local
  administrator/editor and visitor accounts. The temporary high-privilege ORDS
  installer account was dropped immediately after installation.
- The generated application export remains governed by the Phase 8 rule: only
  a genuine export from the live workspace may be committed.

## Important interpretation

This record proves execution of the database, data pipeline, PL/SQL and access
layers. The labelled HTML preview remains only a preview; it is not presented
as Oracle APEX. Live APEX workspace/application smoke-test evidence and a
genuine generated export are recorded only after those actions actually occur.
