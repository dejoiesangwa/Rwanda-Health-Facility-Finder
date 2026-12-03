# Oracle environment evidence

Build Phase 4 provides a reproducible, least-privilege Oracle environment for
the project. The executable scripts are in `sql/00_environment/`.

## Implemented configuration

- optional dedicated PDB: `RHFFPDB`;
- schema owner: `RHFF_OWNER`;
- restricted demonstration/application user: `RHFF_APP`;
- roles: `RHFF_READ_ROLE` and `RHFF_EDITOR_ROLE`;
- tablespaces: `RHFF_DATA` and `RHFF_INDEX`;
- hidden interactive password prompts;
- bounded tablespace quotas and auto-extension limits;
- automated DBA and user connection checks; and
- separately guarded destructive cleanup.

The scripts use Oracle Managed Files so the repository does not contain a
Windows, Linux or Docker-specific data-file path.

## Evidence boundary

The SQL and static verification are complete. Actual Oracle version, selected
PDB service, execution date and SQL*Plus/SQLcl results must be recorded when the
student runs the scripts on the examination database. Until then, the project
does not claim that an Oracle instance was changed.

See:

- `privilege_matrix.md` for why each grant exists;
- `execution_record_template.md` for live-run evidence; and
- `sql/00_environment/README.md` for installation and cleanup steps.

## Oracle references

- Oracle Database 21c SQL Language Reference: [CREATE PLUGGABLE DATABASE](https://docs.oracle.com/en/database/oracle/oracle-database/21/sqlrf/CREATE-PLUGGABLE-DATABASE.html)
- Oracle Database 21c Administrator's Guide: [Using Oracle Managed Files](https://docs.oracle.com/en/database/oracle/oracle-database/21/admin/using-oracle-managed-files.html)
- Oracle SQL*Plus User's Guide: [ACCEPT and hidden input](https://docs.oracle.com/en/database/oracle/oracle-database/26/sqpug/ACCEPT.html)
- Oracle Database Security Guide: [Creating user accounts](https://docs.oracle.com/en/database/oracle/oracle-database/26/dbseg/creating-user-accounts.html)
