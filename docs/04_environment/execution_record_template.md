# Oracle environment execution record

Complete this document after running Build Phase 4 on the student's Oracle
installation. Do not record a password, wallet path or secret.

## Environment

| Item | Recorded value |
|---|---|
| Execution date | Not yet executed |
| Oracle edition/version | Pending live run |
| Host type | Pending live run |
| CDB name | Pending live run |
| Project PDB/service | Pending live run |
| Client (`sqlplus` or `sql`) | Pending live run |
| Installer | `sql/00_environment/install_existing_pdb.sql` |

## Results

| Check | Expected | Actual |
|---|---|---|
| Project PDB open mode | `READ WRITE` | Pending |
| `RHFF_DATA` status | `ONLINE` | Pending |
| `RHFF_INDEX` status | `ONLINE` | Pending |
| `RHFF_OWNER` account | `OPEN` | Pending |
| `RHFF_APP` account | `OPEN` | Pending |
| DBA verification script | Passed | Pending |
| Owner connection test | Passed | Pending |
| App connection test | Passed | Pending |

## Sanitized evidence

Paste only non-secret output from `06_verify_environment.sql`,
`07_verify_owner_connection.sql` and `08_verify_app_connection.sql` here. If a
check fails, record the Oracle error number, the cause and the correction.

## Sign-off

- [ ] No credential appears in this record.
- [ ] Environment assertions passed.
- [ ] Both project users connected to the correct PDB.
- [ ] The committed scripts match the scripts that were executed.
