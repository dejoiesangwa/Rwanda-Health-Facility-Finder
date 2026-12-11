-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Run all Phase 6 owner-side tests in order.
-- Connect as: RHFF_OWNER after Phase 6 installation.

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

@@07_tests/04_test_plsql_positive.sql
@@07_tests/05_test_plsql_negative.sql
@@07_tests/06_test_bulk_cursor_analytics.sql
@@07_tests/07_test_transaction_control.sql

PROMPT All Phase 6 RHFF_OWNER tests passed.
