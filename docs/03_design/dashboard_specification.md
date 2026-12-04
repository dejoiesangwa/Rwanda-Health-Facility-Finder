# Oracle APEX dashboard specification

## Technology and location

The interface will be built in an Oracle APEX workspace connected to the
project's Oracle schema. APEX will query approved views and call only
`PKG_SECURE_FACILITY_API` for modifications. The application export will be stored under
`apex/application_export/`.

Python is not part of the running dashboard. It is limited to the reproducible
dataset preparation performed before Oracle loading.

## Page 1 — Overview

### KPI cards

- Total facility listings
- Facilities with coordinates
- Facilities missing names
- Open listing reviews

### Charts

- Horizontal bar chart: facilities by province
- Bar or doughnut chart: facilities by facility type
- Bar or doughnut chart: reviews by status or reason

All values come from Oracle views. No summary number is typed into APEX.

## Page 2 — Facility directory

An interactive report supports:

- partial facility-name search;
- province filter;
- district filter;
- facility-type filter; and
- open-review filter.

The report shows name, type, province, district, coordinate availability,
source-update date and open-review count. A null name displays as `Name missing`
without changing the stored value.

## Page 3 — Facility details

The page shows one listing, source identifiers, location, completeness value
and review history. Editors receive a `Flag for review` action. Visitors do not.

## Page 4 — Map

An APEX map region plots only facilities with both longitude and latitude. The
map is optional during the live examination because map tiles may require
network access. The facility report remains the primary search method.

## Page 5 — Review queue

Editors filter reviews by status, reason, facility type and district. Opening a
review provides secure-facade actions to record a correction, resolve or
dismiss it. Closed reviews are read-only.

## Implemented Phase 8 database contract

| View | Purpose |
|---|---|
| `VW_APEX_FACILITY_DIRECTORY` | Joined search, detail, chart and map fields with open-review count |
| `VW_APEX_DASHBOARD_KPI` | One-row totals for the four KPI cards |
| `VW_APEX_REVIEW_QUEUE` | Editor-facing review detail and summary source |
| `VW_APEX_TYPE_LOV` | Active controlled facility types |
| `VW_APEX_REASON_LOV` | Active controlled review reasons |
| `VW_APEX_DISTRICT_LOV` | Province-qualified district values |

Province/type charts group the directory view and review charts group the
queue view, avoiding three unnecessary summary views. The versioned page
queries and processes are under `apex/`; live APEX execution remains separate
evidence.

## Live demonstration

1. Filter pharmacies in the City of Kigali.
2. Open a listing and flag it.
3. Return to Overview and show the open-review count increase.
4. Open the review queue and close the review.
5. Show the changed review count and matching Oracle audit row.

This sequence connects the visible dashboard to the project's PL/SQL logic and
Oracle data without requiring a large interface.
