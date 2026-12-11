# Oracle APEX interface

Build Phase 8 defines a small Oracle APEX application named **Rwanda Health
Facility Finder**. It uses `RHFF_APP` as its parsing schema, reads only the
six `VW_APEX_*` contract views, and sends every modification through
`RHFF_OWNER.PKG_SECURE_FACILITY_API`.

## Repository contents

- `application_manifest.yaml` — the exact application, page and shared-component contract
- `pages/` — page-by-page APEX Builder instructions and region SQL
- `processes/` — the five PL/SQL page processes used for controlled changes
- `application_export/` — location for a genuine APEX-generated export
- `prototype/` — a static, read-only design preview for local inspection

The static preview is not the submitted innovation and does not connect to
Oracle. The actual innovation is the APEX application built from this contract
and connected to the student's Oracle database.

## Build and export

Follow [`docs/08_apex/build_runbook.md`](../docs/08_apex/build_runbook.md).
The runbook separates reproducible preparation from live evidence. The genuine
final export from live application 102 is committed as
`application_export/f102.sql`; it must never be typed or fabricated by hand.
