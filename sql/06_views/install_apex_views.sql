-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Install the Phase 8 APEX view contract.
-- Connect as: RHFF_OWNER after Phase 7 installation.

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

@@03_create_apex_views.sql
@@04_verify_apex_views.sql

PROMPT Phase 8 APEX view contract installation completed.
