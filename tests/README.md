# Test area

This directory contains cross-component repository tests and reproducible test
controls. `verify_phase2.py` and `verify_phase3.py` reconcile the real dataset
and approved design. `verify_phase4.py` statically checks the Oracle environment
scripts, secret controls and guarded cleanup. `test_oracle_loader.py` and
`verify_phase5.py` check the staging transport, schema, load order, view grants
and expected 600-row reconciliation. Executable Oracle-specific tests belong in
`sql/07_tests/`. `verify_phase6.py` checks the typed package API, exception and
transaction controls, explicit cursor, bulk processing, window analytics,
role grants and Phase 6 test coverage.

`verify_phase7.py` checks the secure facade, schedule/holiday policy,
autonomous denied logging, simple/compound triggers, least-privilege grants,
injection tests and paired trace controls.

`verify_phase8.py` checks the six APEX-facing views, clean-load totals, five-page
application contract, editor authorization, secure bind-variable page
processes, static preview reconciliation, genuine-export status and live build
runbook.

`verify_phase9.py` checks the integration/recovery runners, the three live
Oracle regression fixes, performance-plan evidence, sanitized live execution
record and absence of the local temporary credentials. The executable owner
and application integration suites are in `sql/08_integration/` and the two
`sql/run_phase9_*_tests.sql` entry points.

`verify_phase10.py` checks the final README and guides, exact 600-row prepared
dataset, genuine application 102 export, live screenshots, diagrams, PDF,
exactly ten presentation slides with notes, required SQL headers, sanitized
TKPROF evidence and repository secret controls.
