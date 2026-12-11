-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Create the read-only and editor database roles.
-- Connect as: SYS AS SYSDBA to the chosen project PDB.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_count PLS_INTEGER;

    PROCEDURE create_role_if_missing(p_role_name IN VARCHAR2) IS
    BEGIN
        SELECT COUNT(*)
          INTO v_count
          FROM dba_roles
         WHERE role = p_role_name;

        IF v_count = 0 THEN
            EXECUTE IMMEDIATE 'CREATE ROLE ' || DBMS_ASSERT.SIMPLE_SQL_NAME(p_role_name);
            DBMS_OUTPUT.PUT_LINE('Created role ' || p_role_name || '.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('Role ' || p_role_name || ' already exists; skipped.');
        END IF;
    END create_role_if_missing;
BEGIN
    IF SYS_CONTEXT('USERENV', 'CON_NAME') = 'CDB$ROOT' THEN
        RAISE_APPLICATION_ERROR(-20020, 'Run this script inside the project PDB.');
    END IF;

    create_role_if_missing('RHFF_READ_ROLE');
    create_role_if_missing('RHFF_EDITOR_ROLE');
END;
/
