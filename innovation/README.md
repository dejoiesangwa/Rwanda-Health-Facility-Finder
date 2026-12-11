# Innovation: live Oracle APEX health-facility directory

## Tool and version

- Oracle APEX 24.2.0, application 102
- Oracle REST Data Services 26.3.1
- Oracle XE 21c PDB `XEPDB1`

## What it adds

The APEX app is the project's practical innovation: it turns the Oracle
database into a small, understandable interface without moving business rules
out of PL/SQL. Its five pages are Overview, Facility Directory, Facility Map
Data, Review Queue and Audit Evidence.

## Database connection

The APEX workspace is associated with parsing schema `RHFF_APP`. That account
receives read and editor roles, contract views and execute access to
`RHFF_OWNER.PKG_SECURE_FACILITY_API`. It receives no direct DML on core tables.

## Run locally

1. Start Oracle XE and open `XEPDB1`.
2. Start ORDS with the local configuration and APEX images path.
3. Open `http://127.0.0.1:8181/ords/f?p=102:1`.
4. Import the application export in `source/` if the app is not installed.
5. Sign in with a locally managed APEX account. Never store its password in Git.

## Source and evidence

- `source/f102.sql` is the genuine final APEX-generated application export.
- `screenshots/apex_overview.png` shows 600 / 554 / 27 / 73 live totals.
- `screenshots/apex_facility_directory.png` shows the searchable directory.
- `screenshots/apex_review_queue.png` shows real review candidates.
- `screenshots/apex_audit_evidence.png` shows persisted denied-action evidence.
- The page contract and safe page-process PL/SQL remain under `apex/`.

No passwords, session cookies or private connection strings are stored in Git.
