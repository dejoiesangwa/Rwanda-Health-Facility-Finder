# Requirements traceability baseline

The lecturer's original briefs and any later written revisions remain the
authoritative requirements. This baseline shows where the currently understood
requirements will be implemented. Statuses will be updated as evidence is
created.

| Lecturer area | Understood requirement | Internal build phase | Planned evidence | Status |
|---|---|---:|---|---|
| Phase 0 | Unique, manageable topic with a real public dataset, repository, proposal and research evidence | 1–2, 10 | Charter, dataset card, references, repository and proposal | Topic, repository and dataset evidenced; final research log planned |
| Phase I | Explain the problem, workflow, users, requirements, rules, scope and research decisions | 1, 3 | Charter, requirements specification, workflows and decision log | Design evidence complete |
| Phase II | Preserve a raw dataset of at least 500 records; profile, clean and normalize to 3NF with at least five related tables | 2–3 | Raw checksum, profile, cleaning report, ERD, normalization and dictionary | Dataset and design evidence complete |
| Phase III | Use the required Oracle PDB, administration, users, privileges and tablespaces | 4 | Environment SQL, connection tests, privilege matrix and setup guide | Scripts and static verification complete; live execution record pending |
| Phase IV | Implement schema, constraints, indexes, staging, loading, validation, views and referential-action tests | 5 | DDL, load logs, reconciliation and schema tests | Scripts and static verification complete; live Oracle evidence pending |
| Phase V | Implement required procedures, functions, package, cursor, bulk processing, analytic functions, exceptions and transactions | 6 | PL/SQL source and positive/negative tests | Scripts and static verification complete; live Oracle evidence pending |
| Phase VI | Implement editing restrictions, holidays, allowed/denied auditing, autonomous logging, simple/compound triggers, access and injection tests, and trace evidence | 7 | Security SQL, trigger tests, audit output and TKPROF evidence | Scripts and static verification complete; live Oracle/TKPROF evidence pending |
| Phase VII | Deliver a complete repository, live innovation connected to the student's Oracle database, pipeline evidence, documentation, presentation and demonstration | 8–10 | APEX export, reports, guide, slides and demo checklist | Phase 8 APEX source contract, secure processes, preview and runbook complete; genuine live export and final evidence pending |

## Cross-cutting controls

| Control | Repository evidence |
|---|---|
| Real data only | `data/raw/`, dataset card and checksum |
| No invented facility facts | Cleaning rules and rejected/unknown-value handling |
| PL/SQL is the main technical focus | `sql/04_plsql/` and `sql/05_security/` |
| Project extract remains reproducible and immutable | Full-source checksum, selection manifest and staging-only import |
| No credentials in Git | `.gitignore`, placeholders and phase diff review |
| Work remains explainable | Small scope, ordered scripts, tests and demo guide |

## Change procedure

When the lecturer supplies a new or revised brief:

1. preserve the new instruction as a project reference;
2. compare it with this matrix;
3. record the decision and affected artifacts;
4. implement and test the smallest compliant change; and
5. update the evidence link and status.
