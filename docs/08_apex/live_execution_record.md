# Oracle APEX live execution record

Status: **COMPLETE**

## Verified environment

| Item | Observed value |
|---|---|
| Final verification date | 10 December 2026 |
| Oracle Database | Oracle XE 21c, PDB `XEPDB1` |
| Oracle APEX | 24.2.0, `VALID` |
| ORDS / Java | ORDS 26.3.1 / Java 21 |
| Workspace | `RHFF_WORKSPACE` |
| Parsing schema | `RHFF_APP` |
| Application | 102, Rwanda Health Facility Finder |
| Authentication | Oracle APEX Accounts |

## Live pages

The application contains Overview, Facility Directory, Facility Map Data,
Review Queue and Audit Evidence pages. The Overview reconciles to 600
facilities, 554 coordinate pairs, 27 missing names and 73 open reviews.

The directory, review and audit pages were opened through ORDS and captured in
`innovation/screenshots/`. Passwords, cookies and connection strings are not
stored in the repository.

## Export evidence

| Item | Value |
|---|---|
| Complete export | `apex/application_export/f102.sql` |
| Innovation copy | `innovation/source/f102.sql` |
| Export date | 10 December 2026 |
| SHA-256 | `F4477B5E78B9B684C5A91682B0F25575033C49A6401D52F12B2756688B526DED` |
| Import marker | `prompt --application/set_environment` present |

The export was produced from the live `RHFF_APP` parsing schema after the final
branding and Overview query corrections.
