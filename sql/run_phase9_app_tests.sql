-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Verify the final least-privilege application connection.
-- Start from the repository's sql directory while connected as RHFF_APP.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

@@07_tests/02_test_app_view_access.sql
@@07_tests/13_test_app_security_access.sql

DECLARE
    v_total        PLS_INTEGER;
    v_coordinates  PLS_INTEGER;
    v_missing_name PLS_INTEGER;
    v_open_reviews PLS_INTEGER;
BEGIN
    SELECT total_facilities,
           facilities_with_coordinates,
           facilities_missing_names,
           open_reviews
      INTO v_total, v_coordinates, v_missing_name, v_open_reviews
      FROM rhff_owner.vw_apex_dashboard_kpi;

    IF v_total <> 600 OR v_coordinates <> 554
       OR v_missing_name <> 27 OR v_open_reviews <> 73 THEN
        RAISE_APPLICATION_ERROR(-20940, 'RHFF_APP received incorrect APEX KPI values.');
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'RHFF_APP APEX contract passed: 600 / 554 / 27 / 73.'
    );
END;
/

PROMPT Phase 9 application integration suite passed.
