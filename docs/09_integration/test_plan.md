# Phase 9 test plan

## Test environment

- Oracle Database XE 21c
- Pluggable database: `XEPDB1`
- Owner connection: `RHFF_OWNER`
- Restricted application connection: `RHFF_APP`
- Prepared dataset: exactly 600 real Rwanda Healthsites records

Passwords are intentionally absent from this plan and from Git.

## Ordered checks

| Area | Connection | Evidence | Pass condition |
|---|---|---|---|
| Integrated state | Owner | `08_integration/01_verify_integrated_state.sql` | 600 staged/loaded/facilities, 554 coordinate pairs, 27 missing names, 73 open reviews, no invalid objects |
| View regressions | Owner | Same script | Unused types show zero missing coordinates; KPI view returns one correct row |
| Secure workflow | Owner | `08_integration/02_test_secure_workflow.sql` | Open, KPI refresh, name/type/location correction, close and five audit events work through the secure facade |
| Transaction control | Owner | Secure workflow and existing Phase 6 tests | Caller rollback removes the temporary review, corrections and allowed audits |
| Recovery | Owner | `08_integration/03_test_recovery.sql` | Savepoint rollback restores application and trigger-audit state |
| Constraints and errors | Owner | Tests 01, 04–07 | Valid work succeeds; invalid coordinates, duplicate open reviews and bad input fail with controlled errors |
| Restrictions and auditing | Owner | Tests 09–12 | Office hours, weekend, holiday, trigger, autonomous denial and injection-value cases pass |
| Least privilege | App | Tests 02 and 13 | Approved views/secure package work; owner tables, core package and test clock remain inaccessible |
| APEX data contract | App | `run_phase9_app_tests.sql` | KPI values are 600 / 554 / 27 / 73 through the restricted account |
| Performance evidence | Owner | `08_integration/04_explain_performance.sql` | Search index is valid and Oracle displays a reproducible execution plan |
| Repository regression | Local Python | `tests/verify_phase9.py` | Required files and live defect fixes are present; no secret is committed |

## Commands

From the repository root:

```powershell
python tests/verify_phase9.py
```

From the `sql` directory in SQL*Plus or SQLcl:

```sql
-- Connected as RHFF_OWNER
@run_phase9_owner_tests.sql

-- Reconnect as RHFF_APP
@run_phase9_app_tests.sql
```

The owner runner intentionally creates one autonomous `DENIED` audit record in
the existing Phase 7 denial test. That row is evidence, not a failed cleanup.
