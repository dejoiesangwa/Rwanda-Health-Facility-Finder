# Build Phase 4 — Oracle environment setup

These scripts create the Oracle container-level environment needed by the
Rwanda Health Facility Finder. They contain no saved password, wallet or
machine-specific data-file path.

## Recommended route: use an existing PDB

This is the simplest route for the examination and works with a lecturer-
provided PDB, `FREEPDB1`, `XEPDB1` or another approved writable PDB.

1. Open SQL*Plus or SQLcl without putting a password in the command history.
2. Connect as `SYS AS SYSDBA` to the chosen PDB service.
3. Run `@00_inspect_database.sql` and confirm the container is not `CDB$ROOT`.
4. Confirm `DB_CREATE_FILE_DEST` has a value. The portable tablespace scripts
   intentionally rely on Oracle Managed Files instead of hard-coded paths.
5. Run `@install_existing_pdb.sql`.
6. Enter new passwords at the hidden prompts. Use 12–64 characters, begin with
   a letter, and use only the character set displayed by the script.
7. Reconnect separately as `RHFF_OWNER` and run
   `@07_verify_owner_connection.sql`.
8. Reconnect separately as `RHFF_APP` and run
   `@08_verify_app_connection.sql`.

The installer is safe to rerun for existing tablespaces, roles and users. It
does not reset an existing user's password. Object-level role grants are
intentionally deferred until the schema, views and PL/SQL package exist.

## Optional route: create RHFFPDB

Use this only when you control the Oracle CDB and are permitted to create a
dedicated PDB.

1. Connect as `SYS AS SYSDBA` to `CDB$ROOT`.
2. Run `@00_inspect_database.sql` and confirm Oracle Managed Files is enabled.
3. Run `@01_create_pdb_omf.sql` and enter the new PDB administrator password at
   the hidden prompt.
4. Configure or select the service for `RHFFPDB` in the local Oracle client.
5. Connect as `SYS AS SYSDBA` to `RHFFPDB`.
6. Follow the existing-PDB installation steps above.

The PDB script creates `RHFFPDB` only when it does not exist, opens it read/
write and saves its open state. It does not alter a lecturer-provided PDB.

## Ordered scripts

| Script | Connected user | Purpose |
|---|---|---|
| `00_inspect_database.sql` | `SYS AS SYSDBA` | Read-only container and OMF inspection |
| `01_create_pdb_omf.sql` | `SYS AS SYSDBA` in root | Optional dedicated PDB creation |
| `02_create_tablespaces.sql` | `SYS AS SYSDBA` in PDB | Create bounded data and index tablespaces |
| `03_create_roles.sql` | `SYS AS SYSDBA` in PDB | Create read and editor roles |
| `04_create_users.sql` | `SYS AS SYSDBA` in PDB | Create owner and application users |
| `05_grant_privileges.sql` | `SYS AS SYSDBA` in PDB | Apply least-privilege grants |
| `06_verify_environment.sql` | `SYS AS SYSDBA` in PDB | Assert and report the installed environment |
| `07_verify_owner_connection.sql` | `RHFF_OWNER` | Verify owner login and privileges |
| `08_verify_app_connection.sql` | `RHFF_APP` | Verify restricted application login |

`install_existing_pdb.sql` runs scripts 00 and 02–06 in order.

## Cleanup

Cleanup is never part of installation:

- `90_cleanup_pdb_objects.sql` drops the two project users, roles and
  tablespaces from the current PDB after an exact confirmation phrase.
- `99_drop_dedicated_pdb.sql` drops `RHFFPDB` and its files from `CDB$ROOT`
  after a different exact confirmation phrase. Never use it for a shared PDB.

Both cleanup scripts are destructive. Commit and push the repository before
using either one, and take any database backup required by the lecturer.

## Verification status

Repository structure, ordering, privilege intent, secret controls and cleanup
guards are checked by `tests/verify_phase4.py`. Live Oracle execution is not
claimed until the execution record is completed on the student's Oracle
installation.
