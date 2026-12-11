-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- DESTRUCTIVE: Remove only Phase 7 security objects and restore Phase 6 access.
-- Connect as: RHFF_OWNER. Schema, data and Phase 6 core package are preserved.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

ACCEPT p_cleanup_confirmation CHAR PROMPT 'Type DROP_RHFF_PHASE7 to continue: '

DECLARE
    v_confirmation VARCHAR2(40) := q'~&p_cleanup_confirmation~';
    v_count        PLS_INTEGER;

    PROCEDURE drop_trigger_if_present(p_name IN VARCHAR2) IS
    BEGIN
        SELECT COUNT(*) INTO v_count FROM user_triggers WHERE trigger_name = p_name;
        IF v_count = 1 THEN
            EXECUTE IMMEDIATE 'DROP TRIGGER ' || DBMS_ASSERT.SIMPLE_SQL_NAME(p_name);
        END IF;
    END;

    PROCEDURE drop_view_if_present(p_name IN VARCHAR2) IS
    BEGIN
        SELECT COUNT(*) INTO v_count FROM user_views WHERE view_name = p_name;
        IF v_count = 1 THEN
            EXECUTE IMMEDIATE 'DROP VIEW ' || DBMS_ASSERT.SIMPLE_SQL_NAME(p_name);
        END IF;
    END;

    PROCEDURE drop_package_if_present(p_name IN VARCHAR2) IS
    BEGIN
        SELECT COUNT(*) INTO v_count
          FROM user_objects
         WHERE object_name = p_name
           AND object_type = 'PACKAGE';
        IF v_count = 1 THEN
            EXECUTE IMMEDIATE 'DROP PACKAGE ' || DBMS_ASSERT.SIMPLE_SQL_NAME(p_name);
        END IF;
    END;
BEGIN
    IF SYS_CONTEXT('USERENV', 'SESSION_USER') <> 'RHFF_OWNER' THEN
        RAISE_APPLICATION_ERROR(-20790, 'Run Phase 7 cleanup as RHFF_OWNER.');
    END IF;
    IF v_confirmation <> 'DROP_RHFF_PHASE7' THEN
        RAISE_APPLICATION_ERROR(-20791, 'Cleanup cancelled: confirmation text did not match.');
    END IF;

    drop_trigger_if_present('TRG_HOLIDAY_AUDIT');
    drop_trigger_if_present('TRG_AUDIT_LOG_IMMUTABLE');
    drop_view_if_present('VW_AUDIT_ACTIVITY');
    drop_package_if_present('PKG_SECURE_FACILITY_API');
    drop_package_if_present('PKG_RHFF_SECURITY');

    EXECUTE IMMEDIATE
        'GRANT EXECUTE ON pkg_facility_directory TO rhff_editor_role';
    DBMS_OUTPUT.PUT_LINE('Phase 7 objects removed and Phase 6 package access restored.');
END;
/

UNDEFINE p_cleanup_confirmation
