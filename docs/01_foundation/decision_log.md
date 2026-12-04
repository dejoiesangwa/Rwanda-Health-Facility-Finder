# Decision log

| ID | Date | Decision | Reason | Status |
|---|---|---|---|---|
| D-001 | 2026-12-02 | Use the title **Rwanda Health Facility Finder** | This is the topic submitted for lecturer approval | Locked |
| D-002 | 2026-12-02 | Keep the system to directory search and listing verification | Clear purpose and manageable examination scope | Locked |
| D-003 | 2026-12-02 | Use the HDX Rwanda Healthsites source proposed by the student | Verified public Rwanda-focused CSV with 1,359 records and ODbL metadata | Verified |
| D-004 | 2026-12-02 | Use Oracle Database, SQL and PL/SQL as the core | Required course technology and assessment focus | Locked |
| D-005 | 2026-12-02 | Use Oracle APEX for the interface | Direct Oracle integration and a simpler demo than a separate web stack | Locked |
| D-006 | 2026-12-02 | Use Python only if it materially helps profile or load data | Keeps PL/SQL central and avoids unnecessary technology | Locked |
| D-007 | 2026-12-02 | Never infer missing facility facts | Protects data accuracy and makes cleaning rules defensible | Locked |
| D-008 | 2026-12-02 | Preserve the raw download unchanged and load through staging | Replaced when the student limited the project to 600 records | Superseded by D-020 |
| D-009 | 2026-12-02 | Push one verified milestone after every internal build phase | Keeps the submitted repository reviewable and recoverable | Locked |
| D-010 | 2026-12-02 | Use verified geoBoundaries ADM1 and ADM2 files for location enrichment | The primary CSV has usable coordinates but almost no locality text | Locked |
| D-011 | 2026-12-02 | Keep all selected source rows and flag incomplete listings instead of deleting them | Incomplete records are central to the listing-review workflow | Locked |
| D-012 | 2026-12-02 | Leave records without coordinates geographically unassigned | Assigning a district without source evidence would invent data | Locked |
| D-013 | 2026-12-03 | Load ten useful source fields instead of all thirty-five into the application staging contract | Sparse fields do not support the approved use cases; the project extract keeps all 35 source columns | Locked |
| D-014 | 2026-12-03 | Use eight normalized application tables plus one staging table | Meets relational and assessment needs without unnecessary entities | Locked |
| D-015 | 2026-12-03 | Keep all 1,359 facilities in the normalized load | Replaced by the student's 600-record limit | Superseded by D-020 |
| D-016 | 2026-12-03 | Limit automatic candidates to missing name, coordinates, type or outside-boundary location | Avoids creating 589 automatic address reviews in the selected data | Locked |
| D-017 | 2026-12-03 | Use three review statuses: OPEN, RESOLVED and DISMISSED | Supports the complete demonstration with a simple terminal workflow | Locked |
| D-018 | 2026-12-03 | Use APEX reports as primary search and keep the map optional | Ensures the examination demo works without external map tiles | Locked |
| D-019 | 2026-12-03 | Route application changes through PL/SQL packages | Keeps validation, restrictions, transactions and auditing in the assessed technology | Locked |
| D-020 | 2026-12-03 | Use exactly 600 real source records selected reproducibly by UUID hash | Meets the student's size limit without generating fictional data or choosing facilities subjectively | Locked |
| D-021 | 2026-12-03 | Prefer a lecturer-approved existing PDB and keep `RHFFPDB` creation optional | Existing `FREEPDB1`, `XEPDB1` or a provided PDB is simpler to demonstrate and avoids unnecessary administration | Locked |
| D-022 | 2026-12-03 | Use `RHFF_OWNER` for schema objects and restricted `RHFF_APP` for the demonstration connection | Separates ownership from ordinary application access and makes privilege testing clear | Locked |
| D-023 | 2026-12-03 | Use `RHFF_DATA`, `RHFF_INDEX`, `RHFF_READ_ROLE` and `RHFF_EDITOR_ROLE` with explicit quotas and grants | Meets the administration requirement without broad legacy roles or machine-specific file paths | Locked |
| D-024 | 2026-12-03 | Limit Python to inserting prepared CSV values into `STG_FACILITY_IMPORT` | Keeps Oracle SQL responsible for validation, classification, normalization and reconciliation | Locked |
| D-025 | 2026-12-03 | Implement all surrogate keys with explicit sequences and all integrity rules with named constraints | Makes the Oracle design visible, testable and easy to explain in the examination | Locked |
| D-026 | 2026-12-03 | Make the load fail unless all expected 600 rows, 5 provinces, 30 districts and review counts reconcile | Prevents a partial or silently changed dataset from appearing successful | Locked |
| D-027 | 2026-12-04 | Use three typed facility-correction procedures instead of a generic dynamic field/value update | Removes dynamic SQL, keeps validation explicit and is easier to explain safely | Locked |
| D-028 | 2026-12-04 | Keep transaction completion under caller control; package procedures use savepoints but never commit | Lets APEX or a demonstration combine operations and roll them back as one unit | Locked |
| D-029 | 2026-12-04 | Write allowed audit events in Phase 6 and defer editing restrictions, denied autonomous logs and triggers to Phase 7 | Separates business workflow from the lecturer's security/trigger milestone without overclaiming | Locked |
| D-030 | 2026-12-04 | Demonstrate bulk processing by synchronizing never-created missing-name and missing-coordinate reviews | Uses a real project task, remains idempotent and avoids artificial bulk updates | Locked |
| D-031 | 2026-12-04 | Permit modifications Monday–Friday from 08:00 inclusive to 17:00 exclusive in `Africa/Kigali` time | Simple, deterministic office-hours policy for the examination; not presented as employment law | Locked |
| D-032 | 2026-12-04 | Put security in `PKG_SECURE_FACILITY_API` and revoke application access to the Phase 6 core package | Preserves separation of concerns and prevents the application from bypassing schedule checks | Locked |
| D-033 | 2026-12-04 | Keep allowed audit events transactional but commit denied events in one autonomous logging routine | Allowed evidence follows successful business work while denied evidence survives rollback | Locked |
| D-034 | 2026-12-04 | Use a simple trigger for audit immutability and a compound trigger for holiday configuration auditing | Gives each required trigger type one clear, non-duplicated responsibility | Locked |
| D-035 | 2026-12-04 | Version trace controls and a TKPROF runbook but never fabricate trace output | Performance evidence must come from the student's live Oracle session | Locked |
| D-036 | 2026-12-04 | Use `RHFF_APP` as the APEX parsing schema and expose only six purpose-built views | Preserves the owner/application separation and keeps page queries small | Locked |
| D-037 | 2026-12-04 | Keep APEX to five pages and make the map optional | Covers search and review clearly without making the exam depend on external tiles | Locked |
| D-038 | 2026-12-04 | Route every APEX modification through `PKG_SECURE_FACILITY_API` | Reuses PL/SQL validation, schedule restrictions, transactions and auditing | Locked |
| D-039 | 2026-12-04 | Generate the application export only from a real APEX workspace | A handwritten export would be false evidence and might not import | Locked |
| D-040 | 2026-12-04 | Include a labelled, read-only local preview as a design aid only | Lets the student inspect the interface before workspace access without misrepresenting it as APEX | Locked |
| D-041 | 2026-12-04 | Use `XEPDB1` as the verified local project PDB | Oracle XE 21c was already installed locally and the complete 600-row system executed successfully there | Verified |
| D-042 | 2026-12-04 | Make Phase 9 integration demonstrations rollback-only | Repeated tests must prove the workflow without changing the clean 600-facility and 73-open-review baseline | Locked |
| D-043 | 2026-12-04 | Record and regression-test every defect found by live Oracle execution | Static checks cannot substitute for package compilation, view execution and cross-account testing | Locked |
| D-044 | 2026-12-04 | Keep APEX/ORDS binaries and local passwords outside Git while recording only sanitized versions and results | Runtime tools and credentials are machine-specific; repository evidence must remain portable and safe | Locked |
| D-045 | 2026-12-04 | Use separate APEX editor and visitor accounts in `RHFF_WORKSPACE` | Makes the authorization difference demonstrable without giving a visitor development privileges | Locked |

## Open decisions

- Whether the optional APEX map is reliable enough to include in the live demo
