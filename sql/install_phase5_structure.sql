-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Install the Phase 5 core schema and staging contract.
-- Connect as: RHFF_OWNER to the project PDB.

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

PROMPT === Phase 5 structure installation ===

@@01_schema/install_schema.sql
@@02_staging/install_staging.sql

PROMPT Structure installation passed.
PROMPT Next: run python/load_oracle.py, then run sql/run_phase5_load.sql.
