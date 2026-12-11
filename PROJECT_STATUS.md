# Project status

Last updated: 10 December 2026

## Active milestone

Build Phase 10 — Final documentation, innovation and presentation — COMPLETE

## Completed Phase 1 controls

- [x] Official local folder and GitHub repository identified
- [x] Project identity and purpose recorded
- [x] Scope and explicit non-goals documented
- [x] Technology responsibilities documented
- [x] Ten-phase implementation roadmap created
- [x] Lecturer-phase traceability baseline created
- [x] Repository structure created
- [x] Naming, security and Git conventions documented
- [x] Known risks and open verification items recorded
- [x] Phase 1 milestone prepared for GitHub publication

## Phase 2 completion checklist

- [x] Official Rwanda Healthsites download verified and its checksum preserved
- [x] Deterministic 600-record real-data project extract created
- [x] HDX metadata response preserved
- [x] Published primary-source MD5 independently verified
- [x] ODbL source and attribution notice recorded
- [x] Source schema, row count, column count and timestamps validated
- [x] Missing values, duplicates, categories and numeric ranges profiled
- [x] Geographic limitation identified and documented
- [x] Rwanda ADM1 and ADM2 boundary references downloaded and verified
- [x] 554 coordinate records assigned to 5 provinces and 30 districts
- [x] Records without coordinates left unassigned
- [x] Deterministic preparation utility implemented
- [x] Prepared CSV and machine-readable profile generated
- [x] Cleaning rules and prohibited assumptions documented
- [x] Unit and end-to-end Phase 2 verification implemented
- [x] Phase 2 milestone prepared for GitHub publication

## Phase 3 completion checklist

- [x] Actors, use cases and system boundary documented
- [x] Functional and non-functional requirements documented
- [x] Thirty enforceable business rules defined
- [x] Reduced application-column decision incorporated
- [x] Facility-type mapping reconciled to all 600 selected source rows
- [x] Missing-location behavior defined for 46 records
- [x] Listing-review lifecycle and correction workflow defined
- [x] UNF through 3NF analysis completed
- [x] Eight-table core ERD created
- [x] Oracle data dictionary and referential actions specified
- [x] Reduced staging contract and source-to-target mapping specified
- [x] APEX dashboard pages, views and live demonstration specified
- [x] Automated Phase 3 design verification implemented
- [x] Phase 3 milestone prepared for GitHub publication

## Phase 4 completion checklist

- [x] Existing-PDB installation route documented as the simplest option
- [x] Optional Oracle Managed Files PDB creation script implemented
- [x] `RHFF_DATA` and `RHFF_INDEX` creation made rerunnable
- [x] `RHFF_OWNER` and `RHFF_APP` creation implemented with hidden prompts
- [x] Read and editor roles created with least-privilege grants
- [x] Broad `ANY`, `DBA`, legacy role and unlimited-tablespace grants excluded
- [x] DBA environment verification implemented
- [x] Owner and application connection checks implemented
- [x] Destructive cleanup isolated behind exact confirmation phrases
- [x] Privilege matrix and live execution record template documented
- [x] Automated static Phase 4 verification implemented
- [x] Phase 4 milestone prepared for GitHub publication

## Phase 5 completion checklist

- [x] Eight normalized application tables created with named constraints
- [x] Nine explicit application and staging sequences created
- [x] Search, foreign-key, audit and conditional open-review indexes created
- [x] Text-first 600-row staging contract implemented
- [x] Python loader limited to authenticated CSV transport into staging
- [x] Oracle staging validation and safe conversions implemented
- [x] Province, district, facility type, facility and review loads implemented
- [x] Four reporting and application-facing views created
- [x] Read-only view grants assigned to the project read role
- [x] Exact 600-row, location, category and review reconciliation implemented
- [x] Constraint, referential-action, access and count tests implemented
- [x] Guarded Phase 5 cleanup preserves the Phase 4 environment
- [x] Static verification and Python loader unit tests implemented
- [x] Live Oracle execution record clearly marked pending
- [x] Phase 5 milestone prepared for GitHub publication

## Phase 6 completion checklist

- [x] Definer-rights `PKG_FACILITY_DIRECTORY` API implemented
- [x] Review opening, typed correction and terminal closure procedures implemented
- [x] Display-name and open-review-count functions implemented
- [x] Friendly application errors and named exception paths implemented
- [x] Procedure savepoints and caller-controlled transaction behavior implemented
- [x] Parameterized explicit cursor demonstration implemented
- [x] `BULK COLLECT` and `FORALL` candidate synchronization implemented
- [x] Allowed-operation audit rows included in the caller transaction
- [x] Window analytics implemented with `COUNT`, `AVG` and `DENSE_RANK`
- [x] Package and analytical view granted through least-privilege roles
- [x] Positive, negative, bulk, cursor, analytics and transaction tests implemented
- [x] Application-role package/view access test implemented
- [x] Guarded Phase 6 cleanup preserves schema and data
- [x] Static Phase 6 verification implemented
- [x] Live Oracle execution record clearly marked pending
- [x] Phase 6 milestone prepared for GitHub publication

## Phase 7 completion checklist

- [x] Monday–Friday 08:00–17:00 `Africa/Kigali` editing policy implemented
- [x] Active public-holiday restriction implemented from `HOLIDAY`
- [x] Owner-only deterministic session test clock implemented
- [x] Secure application facade implemented around the Phase 6 package
- [x] Editor access to the core package revoked to prevent policy bypass
- [x] Allowed audit events retained in the caller transaction
- [x] Denied audit events implemented with an autonomous transaction
- [x] Append-only audit-log simple trigger implemented
- [x] Multirow holiday-audit compound trigger implemented
- [x] Approved editor audit view implemented
- [x] Application least-privilege and bypass tests implemented
- [x] Quote/comment SQL-injection value test implemented
- [x] Session trace enable/disable scripts implemented without bind capture
- [x] TKPROF live-evidence runbook and template implemented
- [x] Guarded Phase 7 cleanup restores Phase 6 package access
- [x] Static Phase 7 verification implemented
- [x] Live Oracle and TKPROF evidence clearly marked pending
- [x] Phase 7 milestone prepared for GitHub publication

## Phase 8 completion checklist

- [x] Six least-privilege APEX contract views implemented
- [x] Clean-load KPI, directory, queue and LOV reconciliation implemented
- [x] Five-page Oracle APEX application manifest documented
- [x] Visitor and editor navigation/authorization behavior defined
- [x] Facility directory filters and details workflow defined
- [x] Optional 554-point map query and offline fallback defined
- [x] All five editor actions routed through `PKG_SECURE_FACILITY_API`
- [x] Bind variables used; direct DML, dynamic SQL and page-process commits excluded
- [x] APEX workspace build, smoke-test, export and import runbook completed
- [x] Read-only local design preview created from verified project totals
- [x] Automated Phase 8 static verification implemented
- [x] Oracle APEX 24.2 and ORDS 26.3.1 installed and validated locally
- [x] `RHFF_WORKSPACE` created for `RHFF_APP` with editor and visitor accounts
- [x] Live APEX application built and live pages captured through ORDS
- [x] Genuine APEX-generated complete export committed for application 102

## Phase 9 completion checklist

- [x] Oracle XE 21c `XEPDB1` selected and the full project installed live
- [x] Prepared 600-row CSV transported into staging with zero rejected rows
- [x] Schema, base views, PL/SQL, security and APEX support compiled live
- [x] Three Oracle-only code defects corrected and regression-tested
- [x] Integrated state reconciled to 600 / 554 / 27 / 73
- [x] Secure open/correct/close workflow executed through the final facade
- [x] Caller rollback restored review, facility and allowed-audit state
- [x] Constraint, negative, cursor, bulk, analytics and transaction tests passed
- [x] Schedule, holiday, denial, trigger and injection-value tests passed
- [x] `RHFF_APP` least-privilege and APEX contract tests passed
- [x] Function-based name index shown by Oracle `INDEX RANGE SCAN`
- [x] Recovery runbook, defect log and sanitized live record completed
- [x] Automated Phase 9 repository verification passed

## Build phase status

| Build phase | Status | Main result |
|---|---|---|
| 1. Project foundation | Complete | Organized, traceable repository |
| 2. Dataset verification and preparation | Complete | Verified raw dataset and profile |
| 3. Database analysis and design | Complete | Requirements, ERD and data dictionary |
| 4. Oracle environment setup | Complete | Reproducible PDB, users, roles and tablespace scripts |
| 5. Schema and data loading | Complete | Normalized schema and reproducible 600-row load |
| 6. PL/SQL business logic | Complete | Tested package API and window analytics |
| 7. Security, triggers and auditing | Complete | Restricted, least-privilege and auditable operations |
| 8. Oracle APEX interface | Complete | Five-page live APEX 24.2 application and genuine export |
| 9. Integration and complete testing | Complete | Live-tested 600-row Oracle system and recovery evidence |
| 10. Final documentation and presentation | Complete | README, PDF, live APEX evidence, pipeline and ten-slide defense deck |

## Phase 10 completion checklist

- [x] Final README, dataset card, research log and proposal evidence organized
- [x] ERD, business-process and eight-stage pipeline images generated
- [x] Live Oracle APEX 24.2 application 102 verified and exported
- [x] Four sanitized live APEX screenshots committed
- [x] Phase VI security report PDF generated and visually checked
- [x] Sanitized SQL Trace and TKPROF evidence generated with bind capture off
- [x] Exactly ten presentation slides built, validated and rendered in PowerPoint
- [x] Installation guide, user guide, demo script and defense questions completed
- [x] Required student/project headers added to every SQL script
- [x] Automated Phase 10 repository verification added

The only remaining human activity is the student's spoken rehearsal on the
computer that will be used during the examination.
