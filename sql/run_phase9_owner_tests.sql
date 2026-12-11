-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Run the final owner-side integration and regression suite.
-- Start from the repository's sql directory while connected as RHFF_OWNER.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

PROMPT === Phase 9: integrated state ===
@@08_integration/01_verify_integrated_state.sql

PROMPT === Phase 9: secure end-to-end workflow ===
@@08_integration/02_test_secure_workflow.sql

PROMPT === Phase 9: caller recovery ===
@@08_integration/03_test_recovery.sql

PROMPT === Regression: schema and PL/SQL ===
@@07_tests/01_test_constraints.sql
@@07_tests/04_test_plsql_positive.sql
@@07_tests/05_test_plsql_negative.sql
@@07_tests/06_test_bulk_cursor_analytics.sql
@@07_tests/07_test_transaction_control.sql

PROMPT === Regression: security and triggers ===
@@07_tests/09_test_security_rules.sql
@@07_tests/10_test_denied_autonomous_audit.sql
@@07_tests/11_test_security_triggers.sql
@@07_tests/12_test_sql_injection.sql

PROMPT === Phase 9: execution plan ===
@@08_integration/04_explain_performance.sql

PROMPT Phase 9 owner integration and regression suite passed.
