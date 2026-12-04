# Phase 9 — Integration and complete testing

Phase 9 joins the separate database layers and proves that they work together
against the real 600-row Rwanda dataset. The tests are deliberately small,
repeatable and rollback-only so the examination database returns to the same
baseline after a demonstration.

## Evidence

- `test_plan.md` — test scope, order and acceptance criteria
- `live_execution_record.md` — sanitized results from the local Oracle run
- `defect_log.md` — defects found only by live execution and their fixes
- `recovery_runbook.md` — how to restore a failed demonstration safely
- `../../sql/08_integration/` — executable integrated-state, workflow,
  recovery and plan scripts
- `../../sql/run_phase9_owner_tests.sql` — owner regression entry point
- `../../sql/run_phase9_app_tests.sql` — least-privilege application entry point
- `../../tests/verify_phase9.py` — repository-level static verification

## Definition of done

Phase 9 is complete when the static verifier passes, both Oracle runners pass,
the database returns to 600 facilities and 73 open reviews, no invalid owner
objects remain, and every critical live defect is resolved and documented.
