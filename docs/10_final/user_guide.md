# User guide

## Visitor

Open the Overview to see current totals. Use Facility Directory to filter by
name, type, province or district. Open a facility to view its known details.
Blank source data appears as unknown rather than an invented value.

## Editor

Sign in with an APEX account in the `RHFF_EDITOR` group. Open the Review Queue,
select a facility and use a controlled reason. Corrections are available only
during approved Rwanda working hours and outside active holidays. Close the
review as `RESOLVED` or `DISMISSED` with a note.

Every modifying action calls `PKG_SECURE_FACILITY_API`. The UI contains no
direct table DML.
