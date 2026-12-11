-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Install and verify all Build Phase 6 PL/SQL objects.
-- Connect as: RHFF_OWNER after the complete Phase 5 load.

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

@@01_create_package_spec.sql
@@02_create_package_body.sql
@@03_create_analytics_view.sql
@@04_verify_plsql.sql

PROMPT Phase 6 PL/SQL installation completed.
