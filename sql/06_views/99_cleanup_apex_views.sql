-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- DESTRUCTIVE: Remove only the six Phase 8 APEX contract views.
-- Connect as: RHFF_OWNER. Earlier schema, packages and security remain.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

ACCEPT p_cleanup_confirmation CHAR PROMPT 'Type DROP_RHFF_PHASE8_VIEWS to continue: '

DECLARE
    v_confirmation VARCHAR2(40) := q'~&p_cleanup_confirmation~';
    v_count        PLS_INTEGER;

    PROCEDURE drop_view_if_present(p_name IN VARCHAR2) IS
    BEGIN
        SELECT COUNT(*) INTO v_count FROM user_views WHERE view_name = p_name;
        IF v_count = 1 THEN
            EXECUTE IMMEDIATE 'DROP VIEW ' || DBMS_ASSERT.SIMPLE_SQL_NAME(p_name);
        END IF;
    END;
BEGIN
    IF SYS_CONTEXT('USERENV', 'SESSION_USER') <> 'RHFF_OWNER' THEN
        RAISE_APPLICATION_ERROR(-20990, 'Run Phase 8 view cleanup as RHFF_OWNER.');
    END IF;
    IF v_confirmation <> 'DROP_RHFF_PHASE8_VIEWS' THEN
        RAISE_APPLICATION_ERROR(-20991, 'Cleanup cancelled: confirmation text did not match.');
    END IF;

    drop_view_if_present('VW_APEX_REASON_LOV');
    drop_view_if_present('VW_APEX_TYPE_LOV');
    drop_view_if_present('VW_APEX_DISTRICT_LOV');
    drop_view_if_present('VW_APEX_REVIEW_QUEUE');
    drop_view_if_present('VW_APEX_FACILITY_DIRECTORY');
    drop_view_if_present('VW_APEX_DASHBOARD_KPI');

    DBMS_OUTPUT.PUT_LINE('Phase 8 APEX views removed; earlier phases preserved.');
END;
/

UNDEFINE p_cleanup_confirmation
