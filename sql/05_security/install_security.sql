-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Install and verify the complete Phase 7 security layer.
-- Connect as: RHFF_OWNER after Phase 6 installation.

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

@@01_create_security_package.sql
@@02_create_secure_api_spec.sql
@@03_create_secure_api_body.sql
@@04_create_triggers.sql
@@05_create_audit_view.sql
@@06_apply_security_grants.sql
@@07_verify_security.sql

PROMPT Phase 7 security installation completed.
