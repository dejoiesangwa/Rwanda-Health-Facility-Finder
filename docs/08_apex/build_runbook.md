# Oracle APEX build, export and import runbook

## 1. Preconditions

1. Use the lecturer-approved Oracle PDB; never run in `CDB$ROOT`.
2. Complete Phases 4–7 and the 600-row load.
3. As `RHFF_OWNER`, run:

   ```sql
   @sql/install_phase8_apex_support.sql
   ```

4. Connect as `RHFF_APP` and prove these work before opening APEX:

   ```sql
   select * from rhff_owner.vw_apex_dashboard_kpi;
   select count(*) from rhff_owner.vw_apex_facility_directory;
   select count(*) from rhff_owner.vw_apex_review_queue;
   ```

   Expected clean-load values are 600 facilities, 554 with coordinates, 27
   missing names and 73 open reviews.

## 2. Workspace and users

Ask the database/APEX administrator to create or use a workspace associated
with schema `RHFF_APP`. In Workspace Administration:

1. create the group `RHFF_EDITOR`;
2. create one demonstration editor account and add it to that group; and
3. optionally create a visitor account that is not in the group.

Use APEX Accounts authentication for this academic demonstration. Do not put
the workspace name, passwords or cookies in Git.

## 3. Create the application

In App Builder choose **Create > New Application**:

- Name: `Rwanda Health Facility Finder`
- Application ID: `100` if available; otherwise accept the assigned ID and
  update the manifest/export filename
- Schema: `RHFF_APP`
- Authentication: `Oracle APEX Accounts`
- Theme: Universal Theme

Enable Session State Protection. Create the `IS_EDITOR` authorization scheme
and shared LOVs exactly as listed in `apex/application_manifest.yaml`. Then
build pages 1–5 from the versioned instructions in `apex/pages/`.

For each modifying process, paste the matching file from `apex/processes/`.
Do not create Automatic Row Processing, direct DML, dynamic SQL or an explicit
`COMMIT`. All changes must call `RHFF_OWNER.PKG_SECURE_FACILITY_API`.

## 4. Functional check

1. Sign in as the visitor and confirm pages 1–4 work and editor actions do not
   appear.
2. Sign in as the editor and confirm page 5 appears.
3. Search for a facility, open its details and flag it for review during the
   allowed Rwanda-time editing window.
4. Confirm the overview count and queue change after the transaction.
5. Apply one typed correction, close the review, and confirm the audit record.
6. Repeat one action outside the allowed window or under an active test holiday
   and confirm the friendly denial and autonomous denied audit row.

Use a transaction or a clearly identified test listing if the demonstration
must leave the baseline data unchanged.

## 5. Export for source control

APEX-generated output is the only acceptable export evidence. From App Builder
use **Export/Import > Export > Application**, choose a complete readable export
and save it as `apex/application_export/f102.sql` (or the actual application
ID). Oracle SQLcl may be used instead:

```text
sql /nolog
connect RHFF_APP@<project-service>
apex export -applicationid 102
apex export -applicationid 102 -split
exit
```

Run SQLcl from `apex/application_export/`. The split export is preferred for
reviewable source control; keep the complete export for simple import. Record a
SHA-256 checksum and rerun `tests/verify_phase8.py`.

## 6. Import check

In a suitable test workspace use **App Builder > Import**, upload the complete
export, select the `RHFF_APP` parsing schema, install it, and run the app. If
the target ID conflicts, let APEX assign another ID and record it. An export is
not considered verified until this import and at least the visitor/editor smoke
tests succeed.
