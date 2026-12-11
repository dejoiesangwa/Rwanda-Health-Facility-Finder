# Rwanda Health Facility Finder

An Oracle Database and PL/SQL capstone that turns public Rwanda health-facility
data into a searchable directory and a controlled data-quality review system.

## Project identity

| Item | Value |
|---|---|
| Student | Sangwa De Joie |
| Student ID | 20251SEN209 |
| Group | C |
| Course | INSY 8311 — Database Development with PL/SQL |
| Instructor | Eric Maniraguha |
| Oracle PDB | `XEPDB1` |
| Repository | <https://github.com/dejoiesangwa/Rwanda-Health-Facility-Finder> |

## Problem

Public health-facility listings can be difficult to search and may contain
missing names or coordinates. A visitor needs a simple way to find facilities
by type and location. A directory editor also needs a safe process for flagging
questionable listings, recording verified corrections and keeping evidence of
allowed and denied actions.

The project is a directory and listing-verification prototype. It does not
manage patients, appointments, medical records, medicines or emergencies.

## Objectives

The main objective is to build a secure Oracle PL/SQL system that helps users
find Rwanda health facilities and helps an editor control listing-quality
reviews.

Specific objectives are to:

1. load exactly 600 real Rwanda facility records into normalized Oracle tables;
2. support searches by facility name, type, province and district;
3. identify listings with missing names or coordinates;
4. manage an `OPEN`, `RESOLVED` or `DISMISSED` review lifecycle through PL/SQL;
5. restrict changes to approved Rwanda working hours and non-holiday dates;
6. record immutable audit evidence for allowed and denied attempts; and
7. demonstrate the database through a small Oracle APEX interface.

## Dataset

The primary dataset is [Rwanda Healthsites on HDX](https://data.humdata.org/dataset/rwanda-healthsites),
published by Open Healthsite Consulting under the Open Database Licence. The
verified download has 1,359 records and 35 source columns. A reproducible
SHA-256 selection keeps exactly **600 real records** for the examination
project. No fictional facility is generated.

The project also uses openly licensed Rwanda ADM1 and ADM2 geoBoundaries data
to assign 554 coordinate-bearing facilities to 5 provinces and 30 districts.
The remaining 46 records have no source coordinates and remain unassigned.

- Full source CSV: 247,283 bytes
- Project extract: 108,544 bytes
- Loaded facilities: 600
- Facilities with coordinates: 554
- Facilities with missing names: 27
- Initial open reviews: 73

See [the lecturer-facing dataset card](data/dataset_card.md), the
[complete dataset card](docs/02_dataset/dataset_card.md), the
[selection manifest](data/raw/selection_manifest.json) and the
[ODbL notice](data/ODBL_NOTICE.md).

## Business process

The process was modeled as a swimlane diagram in diagrams.net. A visitor
searches the directory. An editor flags a data issue and uses typed PL/SQL
procedures to correct or close the review. The database checks the schedule and
holiday rules before it changes data, then records an audit event.

- [Business-process explanation](docs/business_process/README.md)
- [Editable diagrams.net source](docs/business_process/facility_review_process.drawio)
- [Published process image](docs/business_process/facility_review_process.png)

## Database design

The normalized design uses eight core tables: `PROVINCE`, `DISTRICT`,
`FACILITY_TYPE`, `FACILITY`, `REVIEW_REASON`, `LISTING_REVIEW`, `HOLIDAY` and
`AUDIT_LOG`. `STG_FACILITY_IMPORT` is a text-first staging table used only by
the loading pipeline.

- [ERD image](docs/design/erd.png)
- [ERD source and relationship notes](docs/03_design/erd.md)
- [Normalization from UNF to 3NF](docs/03_design/normalization.md)
- [Data dictionary](docs/03_design/data_dictionary.md)
- [Business rules](docs/03_design/business_rules.md)

## Data pipeline

The Phase 10 pipeline covers eight stages: source acquisition, quality and
design, Oracle environment, cleaning and loading, PL/SQL logic, security and
auditing, Oracle APEX innovation, and final verified results.

- [Pipeline image](docs/pipeline/data_pipeline.png)
- [Editable diagrams.net source](docs/pipeline/data_pipeline.drawio)
- [Pipeline explanation](docs/pipeline/README.md)

## PL/SQL implementation

`PKG_FACILITY_DIRECTORY` contains the core business API. It opens reviews,
applies typed name, type or location corrections, closes reviews and provides
helper functions. The implementation demonstrates packages, procedures,
functions, explicit cursors, exceptions, savepoints, `BULK COLLECT`, `FORALL`
and analytic functions.

`PKG_SECURE_FACILITY_API` is the only modifying interface granted to the
application role. It checks the Monday–Friday 08:00–17:00 Africa/Kigali rule
and active holidays before calling the core package. Page processes use bind
variables and never perform direct table DML or dynamic SQL.

## Triggers, security and auditing

- `TRG_AUDIT_LOG_IMMUTABLE` rejects updates and deletes on audit evidence.
- A compound holiday trigger records multirow holiday changes safely.
- Allowed audit rows share the caller transaction.
- Denied audit rows use an autonomous transaction so they survive rollback.
- `RHFF_APP` receives roles and views, not direct application-table access.
- SQL injection text is treated as a value and tested through bind-safe APIs.

See [the security design](docs/07_security/security_design.md),
[audit demonstration queries](queries/audit_log_queries.sql) and the
[Phase VI report](docs/phase6_report.pdf).

## Innovation: live Oracle APEX directory

The innovation is a small Oracle APEX interface connected directly to Oracle
views and PL/SQL packages. It presents an overview, facility directory, map
data, review queue and audit evidence. The UI does not replace database rules:
all modifications still pass through `RHFF_OWNER.PKG_SECURE_FACILITY_API`.

Versioned page specifications and safe process code are under `apex/`. The
genuine APEX export, connection instructions and screenshots are under
[`innovation/`](innovation/README.md) after the live workspace build.

## Reproduce the project

Run all database commands in `XEPDB1`, never in `CDB$ROOT`.

1. Inspect or create the environment as a DBA:

   ```sql
   @sql/00_environment/00_inspect_database.sql
   @sql/00_environment/install_existing_pdb.sql
   ```

2. Connect as `RHFF_OWNER` and create the schema and staging area:

   ```sql
   @sql/install_phase5_structure.sql
   ```

3. Transport the prepared CSV into staging. Python performs transport only:

   ```text
   python -m pip install -r python/requirements-oracle.txt
   python python/load_oracle.py --csv data/processed/rwanda_healthsites_prepared.csv
   ```

4. Let Oracle validate, normalize and load the 600 rows:

   ```sql
   @sql/run_phase5_load.sql
   ```

5. Install PL/SQL, security and APEX support:

   ```sql
   @sql/04_plsql/install_plsql.sql
   @sql/05_security/install_security.sql
   @sql/install_phase8_apex_support.sql
   ```

6. Run the owner and restricted-application tests:

   ```sql
   @sql/run_phase9_owner_tests.sql
   @sql/run_phase9_app_tests.sql
   ```

7. Import the genuine APEX export from `innovation/source/`, associate it with
   `RHFF_APP`, and follow [the APEX runbook](docs/08_apex/build_runbook.md).

No password, cookie, wallet or machine-specific datafile path belongs in Git.

## Verified results

The complete database ran on Oracle XE 21c in `XEPDB1` on 4 December 2026.
All 600 staging rows loaded and zero rows were rejected. The final owner and
application suites passed. Oracle used `INDEX RANGE SCAN` on
`IDX_FACILITY_NAME_UPPER` with plan hash `3238952664`.

See [the live execution record](docs/09_integration/live_execution_record.md),
[test plan](docs/09_integration/test_plan.md), [defect log](docs/09_integration/defect_log.md)
and [recovery runbook](docs/09_integration/recovery_runbook.md).

## Challenges and future work

The public dataset lacks useful locality text for most rows and has 46 records
without coordinates. The project therefore uses verified boundary joins only
when coordinates exist and never guesses a place. Future work could add an
authoritative Ministry of Health verification source, more recent service
information and stronger geographic search. Those extensions should preserve
the current PL/SQL security boundary and must not introduce patient data.

## Final demonstration order

1. Open this README and explain the problem, data and design.
2. Connect to `XEPDB1` and show the current container name.
3. Run one function or procedure and show the affected table/view.
4. Demonstrate one denied change and its surviving audit row.
5. Open the live APEX directory and filter facilities.
6. Show the eight-stage pipeline and conclude with the verified totals.

Detailed speaking notes are in [the live demo script](docs/10_final/live_demo_script.md).

## Repository map

```text
data/                 Raw data, prepared data, licence and dataset card
docs/                 Research, design, pipeline, reports and presentation
database/setup/       Lecturer-facing setup index
plsql/                Lecturer-facing PL/SQL component index
queries/              Audit and demonstration queries
sql/                  Canonical executable Oracle SQL and PL/SQL
tests/                 Python and repository verification
trace/                 Sanitized trace/TKPROF evidence
innovation/            APEX instructions, export source and screenshots
screenshots/           Final database and application evidence
```

## References

geoBoundaries. (2025). *Rwanda administrative boundaries*. Humanitarian Data
Exchange. <https://data.humdata.org/>

Open Healthsite Consulting. (2026). *Rwanda Healthsites* [Data set].
Humanitarian Data Exchange. <https://data.humdata.org/dataset/rwanda-healthsites>

Oracle. (2024). *Oracle APEX 24.2 documentation*.
<https://docs.oracle.com/en/database/oracle/apex/24.2/>

Oracle. (2021). *Oracle Database PL/SQL language reference, 21c*.
<https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/>

Open Data Commons. (n.d.). *Open Database License (ODbL) v1.0*.
<https://opendatacommons.org/licenses/odbl/1-0/>
