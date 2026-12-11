-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Install the database-side contract required by the APEX application.
-- Connect as: RHFF_OWNER after Phase 7 installation.

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

@@06_views/install_apex_views.sql

PROMPT Phase 8 database support completed.
