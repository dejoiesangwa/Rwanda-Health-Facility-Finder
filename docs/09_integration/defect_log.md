# Live defect log

Static checks found the expected files and patterns, but a real Oracle execution
was still necessary. The following defects were discovered and corrected on
4 December 2026.

| ID | Symptom | Root cause | Correction | Regression evidence | Status |
|---|---|---|---|---|---|
| L-01 | Unused facility types displayed one missing-coordinate facility | A `LEFT JOIN` produced one null placeholder row and the summary counted it | Require a non-null `facility_id` before counting a missing coordinate | Phase 9 integrated-state assertion | Resolved |
| L-02 | `PKG_FACILITY_DIRECTORY` body failed to compile on Oracle 21c | A private PL/SQL helper function was referenced inside SQL statements | Use `SYS_CONTEXT('USERENV','SESSION_USER')` directly in the SQL | Package validity assertion and full PL/SQL suite | Resolved |
| L-03 | APEX KPI view raised `ORA-00937` | Aggregate scalar subqueries and aggregate expressions were mixed in one select block | Aggregate facilities and reviews separately, then `CROSS JOIN` the two one-row results | KPI assertion through owner and app accounts | Resolved |
| L-04 | Tablespace creation could not use an unspecified file destination | Local XE had no `DB_CREATE_FILE_DEST` value | Resolve the existing `XEPDB1` datafile directory and configure it explicitly for this local installation | Successful tablespace/schema installation | Resolved locally |
| L-05 | Earlier test entry points depended on the launch directory | Nested relative SQL includes were easy to start from the wrong folder | Add Phase 9 runners whose `@@` includes are relative to the runner stored in `sql/` | Both Phase 9 runners | Resolved |

No facility facts were changed to fix these defects, and no credentials or
machine-specific Oracle paths are stored in the repository.
