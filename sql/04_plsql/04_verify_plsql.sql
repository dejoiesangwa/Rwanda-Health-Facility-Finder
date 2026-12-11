-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Fail unless the Phase 6 package, grants and analytic view are valid.
-- Connect as: RHFF_OWNER after all Phase 6 creation scripts.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_count PLS_INTEGER;

    PROCEDURE assert_count(
        p_actual   IN PLS_INTEGER,
        p_expected IN PLS_INTEGER,
        p_message  IN VARCHAR2
    ) IS
    BEGIN
        IF p_actual <> p_expected THEN
            RAISE_APPLICATION_ERROR(
                -20600,
                p_message || ' Expected ' || p_expected || ', found ' || p_actual || '.'
            );
        END IF;
    END assert_count;
BEGIN
    SELECT COUNT(*)
      INTO v_count
      FROM user_objects
     WHERE object_name = 'PKG_FACILITY_DIRECTORY'
       AND object_type IN ('PACKAGE', 'PACKAGE BODY')
       AND status = 'VALID';
    assert_count(v_count, 2, 'The package specification or body is invalid.');

    SELECT COUNT(*)
      INTO v_count
      FROM user_errors
     WHERE name = 'PKG_FACILITY_DIRECTORY';
    assert_count(v_count, 0, 'The package has compiler errors.');

    SELECT COUNT(*)
      INTO v_count
      FROM user_procedures
     WHERE object_name = 'PKG_FACILITY_DIRECTORY'
       AND procedure_name IN (
           'OPEN_REVIEW',
           'CORRECT_FACILITY_NAME',
           'CORRECT_FACILITY_TYPE',
           'CORRECT_FACILITY_LOCATION',
           'CLOSE_REVIEW',
           'GET_FACILITY_DISPLAY_NAME',
           'GET_OPEN_REVIEW_COUNT',
           'PRINT_OPEN_REVIEWS',
           'SYNC_MISSING_DATA_REVIEWS'
       );
    assert_count(v_count, 9, 'The public package API is incomplete.');

    SELECT COUNT(*)
      INTO v_count
      FROM user_tab_privs_made
     WHERE table_name = 'PKG_FACILITY_DIRECTORY'
       AND grantee = 'RHFF_EDITOR_ROLE'
       AND privilege = 'EXECUTE';
    assert_count(v_count, 1, 'The editor role does not have package execution access.');

    SELECT COUNT(*)
      INTO v_count
      FROM user_objects
     WHERE object_name = 'VW_FACILITY_ANALYTICS'
       AND object_type = 'VIEW'
       AND status = 'VALID';
    assert_count(v_count, 1, 'The analytical view is missing or invalid.');

    SELECT COUNT(*)
      INTO v_count
      FROM user_tab_privs_made
     WHERE table_name = 'VW_FACILITY_ANALYTICS'
       AND grantee = 'RHFF_READ_ROLE'
       AND privilege = 'SELECT';
    assert_count(v_count, 1, 'The read role does not have analytical-view access.');

    DBMS_OUTPUT.PUT_LINE('Phase 6 package and analytical-view verification passed.');
END;
/

PROMPT Phase 6 object verification completed.
