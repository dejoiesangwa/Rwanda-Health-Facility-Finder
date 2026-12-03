# Phase 4 privilege matrix

## Database identities

| Identity | Purpose | Storage | Direct system privileges | Role grants |
|---|---|---|---|---|
| `RHFF_OWNER` | Own tables, views, sequences, packages and triggers | 500 MB on `RHFF_DATA`; 250 MB on `RHFF_INDEX` | `CREATE SESSION`, `CREATE TABLE`, `CREATE VIEW`, `CREATE SEQUENCE`, `CREATE PROCEDURE`, `CREATE TRIGGER` | None |
| `RHFF_APP` | Restricted terminal/APEX demonstration identity | Zero quota on both project tablespaces | `CREATE SESSION` | `RHFF_EDITOR_ROLE` |
| `RHFF_READ_ROLE` | Receives approved view access in later phases | None | None | None |
| `RHFF_EDITOR_ROLE` | Receives approved PL/SQL package execution in later phases | None | None | `RHFF_READ_ROLE` |

## Least-privilege decisions

- `RHFF_OWNER` receives object-creation privileges only in its own schema. It
  does not receive `DBA`, `RESOURCE`, `CONNECT`, `UNLIMITED TABLESPACE` or any
  privilege containing `ANY`.
- `RHFF_APP` cannot create database objects because it has zero storage quota
  and no object-creation system privilege.
- The application user will not receive direct table DML. Later phases grant
  `SELECT` on approved views to `RHFF_READ_ROLE` and `EXECUTE` on the controlled
  PL/SQL API to `RHFF_EDITOR_ROLE`.
- `SYS` is used only for installation and verification, not normal application
  work.

## Storage controls

| Tablespace | Initial file | Growth increment | Maximum file size | Intended objects |
|---|---:|---:|---:|---|
| `RHFF_DATA` | 100 MB | 20 MB | 1 GB | Tables, LOBs and ordinary schema data |
| `RHFF_INDEX` | 50 MB | 10 MB | 500 MB | Explicit indexes |

Oracle Managed Files chooses the physical file location. This keeps the scripts
portable and avoids committing local server paths.
