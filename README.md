# Rwanda Health Facility Finder

An academic Oracle Database and PL/SQL project that organizes public Rwanda
health-facility listings into a searchable directory and a controlled listing
review workflow.

## Project identity

- **Student:** Sangwa De Joie
- **Student ID:** 20251SEN209
- **Group:** C
- **Course:** INSY 8311 — Database Development with PL/SQL
- **Instructor:** Eric Maniraguha
- **Repository:** <https://github.com/dejoiesangwa/Rwanda-Health-Facility-Finder>

## Current status

**Build Phase 9 — integrated Oracle system tested on the real 600-row dataset**

The foundation, 600-record dataset, database design, Oracle environment,
schema, loading, PL/SQL business logic, security and APEX data contract are
complete as versioned source. Phase 9 installs and exercises these layers in a
real Oracle XE 21c `XEPDB1` database, adds rollback-only integration/recovery
tests, preserves execution evidence and resolves three defects discovered only
by live execution. The generated APEX application export and runtime
screenshots are still committed only after a genuine workspace build.

See [PROJECT_STATUS.md](PROJECT_STATUS.md) for the milestone checklist.

## Purpose

People looking for a health facility in an unfamiliar part of Rwanda need a
simple way to narrow public directory listings by location and facility type.
Public listings can also contain missing or potentially outdated details. The
project therefore supports two connected activities:

1. Visitors search and filter facility listings.
2. A directory editor flags questionable or incomplete listings, records a
   reason, applies a verified correction and closes the review.

The system is a **directory and listing-verification prototype**. It is not a
hospital-management, patient-record, appointment, pharmacy-inventory or
emergency-response system.

## Verified data sources

The primary source is the public **Rwanda Healthsites** dataset published on
the Humanitarian Data Exchange:

<https://data.humdata.org/dataset/rwanda-healthsites>

The HDX download contains 1,359 records. To keep the examination project small,
the repository uses a reproducible subset of exactly **600 real records** and
all 35 source columns. The selection manifest preserves the published checksum
and proves how the subset was chosen; no fictional facilities are generated.

Because locality text is missing for almost every facility, the preparation
process also uses openly licensed simplified Rwanda ADM1 and ADM2 boundaries
from geoBoundaries. A deterministic spatial join assigns all 554 selected
facilities with coordinates to one of 5 provinces and 30 districts. The 46 facilities
without coordinates remain unassigned rather than receiving guessed locations.

See [the dataset card](docs/02_dataset/dataset_card.md) and
[data-quality report](docs/02_dataset/data_quality_report.md) for evidence and
limitations.

The approved requirements, ERD, normalization analysis, data dictionary,
source mapping and dashboard contract are under
[`docs/03_design/`](docs/03_design/README.md).

## Technology

- **Oracle Database** — authoritative data store
- **Oracle SQL and PL/SQL** — validation, loading, business rules, auditing,
  security and analytical queries
- **Oracle APEX** — small search and review interface
- **Python (optional)** — dataset profiling or loading assistance only; it will
  not replace PL/SQL business logic

## Planned core database areas

- Facility types
- Localities available in the source data
- Facilities and coordinates
- Standard review reasons
- Listing reviews and verified corrections
- Public holidays and editing restrictions
- Audit records for allowed and denied operations

The approved design is in `docs/03_design/`; the implemented schema and load
runbook are in `docs/05_schema_load/` and `sql/`.

## Repository map

```text
data/                     Raw and processed dataset artifacts
docs/01_foundation/       Scope, decisions, roadmap and traceability
docs/02_dataset/          Dataset card and profiling outputs
docs/03_design/           ERD, normalization and data dictionary
docs/04_environment/      Oracle setup design and execution record
docs/05_schema_load/      Schema/load runbook and execution record
docs/06_plsql/            PL/SQL API, tests and execution record
docs/07_security/         Security design, tests and trace/TKPROF runbook
docs/08_apex/             APEX page catalog, build/export and demo runbooks
docs/09_integration/      Live results, test plan, defects and recovery guide
docs/04_testing/          Test plans, results and performance evidence
docs/05_presentation/     Final presentation and demonstration materials
sql/00_environment/       PDB, users, roles and tablespaces
sql/01_schema/            Tables, constraints, sequences and indexes
sql/02_staging/           Raw staging objects
sql/03_load/              Validation, transformation and loading
sql/04_plsql/             Procedures, functions, packages and analytics
sql/05_security/          Restrictions, triggers, auditing and permissions
sql/06_views/             Reporting and APEX-facing views
sql/07_tests/             Executable database tests
sql/08_integration/       End-to-end, recovery and performance tests
apex/                     APEX contract, processes, preview and export location
python/                   Optional, limited dataset utilities
tests/                    Cross-component verification material
```

## Build policy

The project is implemented through ten internal build phases documented in
[build_roadmap.md](docs/01_foundation/build_roadmap.md). Each phase must meet its
exit criteria, be reviewed for secrets and unintended files, and be committed
and pushed as a distinct milestone.

The lecturer's official briefs remain authoritative. The mapping from those
briefs to implementation artifacts is maintained in
[requirements_traceability.md](docs/01_foundation/requirements_traceability.md).
