-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Confirm a direct RHFF_OWNER login reaches the correct PDB.
-- Connect as: RHFF_OWNER to the project PDB; enter the password interactively.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_count PLS_INTEGER;
BEGIN
    IF SYS_CONTEXT('USERENV', 'SESSION_USER') <> 'RHFF_OWNER' THEN
        RAISE_APPLICATION_ERROR(-20060, 'This test must run as RHFF_OWNER.');
    END IF;

    IF SYS_CONTEXT('USERENV', 'CON_NAME') = 'CDB$ROOT' THEN
        RAISE_APPLICATION_ERROR(-20061, 'RHFF_OWNER connected to CDB$ROOT instead of the project PDB.');
    END IF;

    SELECT COUNT(*)
      INTO v_count
      FROM session_privs
     WHERE privilege IN (
         'CREATE SESSION',
         'CREATE TABLE',
         'CREATE VIEW',
         'CREATE SEQUENCE',
         'CREATE PROCEDURE',
         'CREATE TRIGGER'
     );

    IF v_count <> 6 THEN
        RAISE_APPLICATION_ERROR(-20062, 'RHFF_OWNER session privileges are incomplete.');
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'RHFF_OWNER connection passed in ' || SYS_CONTEXT('USERENV', 'CON_NAME') || '.'
    );
END;
/
