-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- DESTRUCTIVE: Remove only the Phase 6 package and analytical view.
-- Connect as: RHFF_OWNER. Phase 4 and Phase 5 objects are preserved.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

ACCEPT p_cleanup_confirmation CHAR PROMPT 'Type DROP_RHFF_PHASE6 to continue: '

DECLARE
    v_confirmation VARCHAR2(40) := q'~&p_cleanup_confirmation~';
    v_count        PLS_INTEGER;
BEGIN
    IF SYS_CONTEXT('USERENV', 'SESSION_USER') <> 'RHFF_OWNER' THEN
        RAISE_APPLICATION_ERROR(-20690, 'Run Phase 6 cleanup as RHFF_OWNER.');
    END IF;
    IF v_confirmation <> 'DROP_RHFF_PHASE6' THEN
        RAISE_APPLICATION_ERROR(-20691, 'Cleanup cancelled: confirmation text did not match.');
    END IF;

    SELECT COUNT(*) INTO v_count
      FROM user_views
     WHERE view_name = 'VW_FACILITY_ANALYTICS';
    IF v_count = 1 THEN
        EXECUTE IMMEDIATE 'DROP VIEW VW_FACILITY_ANALYTICS';
    END IF;

    SELECT COUNT(*) INTO v_count
      FROM user_objects
     WHERE object_name = 'PKG_FACILITY_DIRECTORY'
       AND object_type = 'PACKAGE';
    IF v_count = 1 THEN
        EXECUTE IMMEDIATE 'DROP PACKAGE PKG_FACILITY_DIRECTORY';
    END IF;

    DBMS_OUTPUT.PUT_LINE('Phase 6 code objects removed; schema and data preserved.');
END;
/

UNDEFINE p_cleanup_confirmation
