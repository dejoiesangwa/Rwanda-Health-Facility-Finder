-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Create and verify the approved normalized schema.
-- Connect as: RHFF_OWNER to the project PDB.

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

@@01_create_tables.sql
@@02_create_sequences.sql
@@03_create_indexes.sql
@@04_verify_schema.sql

PROMPT Core schema installation completed.
