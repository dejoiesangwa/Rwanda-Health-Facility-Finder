-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Run Phase 7 owner-side security tests in their required order.
-- Connect as: RHFF_OWNER after Phase 7 installation.

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

@@07_tests/09_test_security_rules.sql
@@07_tests/10_test_denied_autonomous_audit.sql
@@07_tests/11_test_security_triggers.sql
@@07_tests/12_test_sql_injection.sql

PROMPT All Phase 7 RHFF_OWNER security tests passed.
