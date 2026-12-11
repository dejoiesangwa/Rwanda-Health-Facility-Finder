-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Grant only the privileges needed at this build stage.
-- Connect as: SYS AS SYSDBA to the chosen project PDB.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

BEGIN
    IF SYS_CONTEXT('USERENV', 'CON_NAME') = 'CDB$ROOT' THEN
        RAISE_APPLICATION_ERROR(-20040, 'Run this script inside the project PDB.');
    END IF;
END;
/

GRANT CREATE SESSION,
      CREATE TABLE,
      CREATE VIEW,
      CREATE SEQUENCE,
      CREATE PROCEDURE,
      CREATE TRIGGER
   TO RHFF_OWNER;

GRANT CREATE SESSION TO RHFF_APP;

GRANT RHFF_READ_ROLE TO RHFF_EDITOR_ROLE;
GRANT RHFF_EDITOR_ROLE TO RHFF_APP;

PROMPT Object-level SELECT and EXECUTE grants will be added after schema and package creation.
