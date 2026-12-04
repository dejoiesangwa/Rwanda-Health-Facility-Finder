# Phase 9 integration SQL

Run these scripts after Phases 5–8 are installed in the project PDB.

1. `01_verify_integrated_state.sql` checks the 600-row baseline, object validity,
   APEX contract, packages, triggers, indexes and the two view regressions found
   during live execution.
2. `02_test_secure_workflow.sql` executes the real secure API from review opening
   through correction and closure, then rolls the whole test back.
3. `03_test_recovery.sql` proves application and trigger changes can be restored
   to the clean baseline with a savepoint.
4. `04_explain_performance.sql` displays an Oracle execution plan for the
   function-based facility-name search index without changing project data.

Use `@run_phase9_owner_tests.sql` while the current directory is `sql/`. Run
`@run_phase9_app_tests.sql` separately while connected as `RHFF_APP`.
