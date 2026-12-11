-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Fail unless all Phase 7 security objects and grants are valid.
-- Connect as: RHFF_OWNER after Phase 7 installation.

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
                -20780,
                p_message || ' Expected ' || p_expected || ', found ' || p_actual || '.'
            );
        END IF;
    END assert_count;
BEGIN
    SELECT COUNT(*) INTO v_count
      FROM user_objects
     WHERE object_name IN ('PKG_RHFF_SECURITY', 'PKG_SECURE_FACILITY_API')
       AND object_type IN ('PACKAGE', 'PACKAGE BODY')
       AND status = 'VALID';
    assert_count(v_count, 4, 'A Phase 7 package specification or body is invalid.');

    SELECT COUNT(*) INTO v_count
      FROM user_errors
     WHERE name IN (
         'PKG_RHFF_SECURITY',
         'PKG_SECURE_FACILITY_API',
         'TRG_AUDIT_LOG_IMMUTABLE',
         'TRG_HOLIDAY_AUDIT'
     );
    assert_count(v_count, 0, 'A Phase 7 object has compiler errors.');

    SELECT COUNT(*) INTO v_count
      FROM user_triggers
     WHERE trigger_name IN ('TRG_AUDIT_LOG_IMMUTABLE', 'TRG_HOLIDAY_AUDIT')
       AND status = 'ENABLED';
    assert_count(v_count, 2, 'A Phase 7 trigger is missing or disabled.');

    SELECT COUNT(*) INTO v_count
      FROM user_objects
     WHERE object_name = 'VW_AUDIT_ACTIVITY'
       AND object_type = 'VIEW'
       AND status = 'VALID';
    assert_count(v_count, 1, 'The approved audit view is missing or invalid.');

    SELECT COUNT(*) INTO v_count
      FROM user_tab_privs_made
     WHERE table_name = 'PKG_SECURE_FACILITY_API'
       AND grantee = 'RHFF_EDITOR_ROLE'
       AND privilege = 'EXECUTE';
    assert_count(v_count, 1, 'The editor role lacks secure-facade execution.');

    SELECT COUNT(*) INTO v_count
      FROM user_tab_privs_made
     WHERE table_name = 'PKG_FACILITY_DIRECTORY'
       AND grantee = 'RHFF_EDITOR_ROLE'
       AND privilege = 'EXECUTE';
    assert_count(v_count, 0, 'The editor role can bypass the secure facade.');

    SELECT COUNT(*) INTO v_count
      FROM user_tab_privs_made
     WHERE table_name = 'PKG_RHFF_SECURITY'
       AND grantee IN ('RHFF_EDITOR_ROLE', 'RHFF_READ_ROLE', 'RHFF_APP');
    assert_count(v_count, 0, 'An application identity can manipulate security test controls.');

    SELECT COUNT(*) INTO v_count
      FROM user_tab_privs_made
     WHERE table_name = 'VW_AUDIT_ACTIVITY'
       AND grantee = 'RHFF_EDITOR_ROLE'
       AND privilege = 'SELECT';
    assert_count(v_count, 1, 'The editor role lacks approved audit-view access.');

    DBMS_OUTPUT.PUT_LINE('Phase 7 security object and grant verification passed.');
END;
/
