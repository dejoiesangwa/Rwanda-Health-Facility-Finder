-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Install the complete Phase 4 environment in the current PDB.
-- Connect as: SYS AS SYSDBA to an existing lecturer-approved PDB or RHFFPDB.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

PROMPT === Rwanda Health Facility Finder: Phase 4 installation ===

@@00_inspect_database.sql
@@02_create_tablespaces.sql
@@03_create_roles.sql
@@04_create_users.sql
@@05_grant_privileges.sql
@@06_verify_environment.sql

PROMPT Phase 4 installation completed. Run the two connection tests separately.
