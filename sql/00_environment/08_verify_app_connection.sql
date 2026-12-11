-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Confirm RHFF_APP has its editor role but no schema-creation privilege.
-- Connect as: RHFF_APP to the project PDB; enter the password interactively.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_count PLS_INTEGER;
BEGIN
    IF SYS_CONTEXT('USERENV', 'SESSION_USER') <> 'RHFF_APP' THEN
        RAISE_APPLICATION_ERROR(-20070, 'This test must run as RHFF_APP.');
    END IF;

    IF SYS_CONTEXT('USERENV', 'CON_NAME') = 'CDB$ROOT' THEN
        RAISE_APPLICATION_ERROR(-20071, 'RHFF_APP connected to CDB$ROOT instead of the project PDB.');
    END IF;

    SELECT COUNT(*)
      INTO v_count
      FROM session_roles
     WHERE role = 'RHFF_EDITOR_ROLE';

    IF v_count <> 1 THEN
        RAISE_APPLICATION_ERROR(-20072, 'RHFF_EDITOR_ROLE is not enabled for RHFF_APP.');
    END IF;

    SELECT COUNT(*)
      INTO v_count
      FROM session_privs
     WHERE privilege IN ('CREATE TABLE', 'CREATE PROCEDURE', 'UNLIMITED TABLESPACE')
        OR privilege LIKE '% ANY %';

    IF v_count <> 0 THEN
        RAISE_APPLICATION_ERROR(-20073, 'RHFF_APP has an unexpected broad privilege.');
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'RHFF_APP connection passed in ' || SYS_CONTEXT('USERENV', 'CON_NAME') || '.'
    );
END;
/
