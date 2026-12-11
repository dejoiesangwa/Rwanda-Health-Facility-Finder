-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Reconcile the APEX view contract to the clean 600-row project load.
-- Connect as: RHFF_OWNER after APEX views are created.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_count PLS_INTEGER;
    v_total PLS_INTEGER;
    v_coordinates PLS_INTEGER;
    v_missing_names PLS_INTEGER;
    v_open_reviews PLS_INTEGER;

    PROCEDURE assert_count(
        p_actual   IN PLS_INTEGER,
        p_expected IN PLS_INTEGER,
        p_message  IN VARCHAR2
    ) IS
    BEGIN
        IF p_actual <> p_expected THEN
            RAISE_APPLICATION_ERROR(
                -20900,
                p_message || ' Expected ' || p_expected || ', found ' || p_actual || '.'
            );
        END IF;
    END assert_count;
BEGIN
    SELECT COUNT(*) INTO v_count
      FROM user_objects
     WHERE object_name IN (
         'VW_APEX_DASHBOARD_KPI',
         'VW_APEX_FACILITY_DIRECTORY',
         'VW_APEX_REVIEW_QUEUE',
         'VW_APEX_TYPE_LOV',
         'VW_APEX_REASON_LOV',
         'VW_APEX_DISTRICT_LOV'
     )
       AND object_type = 'VIEW'
       AND status = 'VALID';
    assert_count(v_count, 6, 'An APEX contract view is missing or invalid.');

    SELECT total_facilities,
           facilities_with_coordinates,
           facilities_missing_names,
           open_reviews
      INTO v_total, v_coordinates, v_missing_names, v_open_reviews
      FROM vw_apex_dashboard_kpi;
    assert_count(v_total, 600, 'Dashboard total is incorrect.');
    assert_count(v_coordinates, 554, 'Dashboard coordinate count is incorrect.');
    assert_count(v_missing_names, 27, 'Dashboard missing-name count is incorrect.');
    assert_count(v_open_reviews, 73, 'Dashboard open-review count is incorrect.');

    SELECT COUNT(*) INTO v_count FROM vw_apex_facility_directory;
    assert_count(v_count, 600, 'APEX directory row count is incorrect.');

    SELECT COUNT(*) INTO v_count
      FROM vw_apex_facility_directory
     WHERE coordinate_status = 'Available';
    assert_count(v_count, 554, 'APEX map-eligible count is incorrect.');

    SELECT COUNT(*) INTO v_count FROM vw_apex_review_queue;
    assert_count(v_count, 73, 'APEX review queue row count is incorrect.');

    SELECT COUNT(*) INTO v_count FROM vw_apex_type_lov;
    assert_count(v_count, 9, 'APEX type LOV count is incorrect.');

    SELECT COUNT(*) INTO v_count FROM vw_apex_reason_lov;
    assert_count(v_count, 10, 'APEX reason LOV count is incorrect.');

    SELECT COUNT(*) INTO v_count FROM vw_apex_district_lov;
    assert_count(v_count, 30, 'APEX district LOV count is incorrect.');

    SELECT COUNT(*) INTO v_count
      FROM user_tab_privs_made
     WHERE table_name IN (
         'VW_APEX_DASHBOARD_KPI',
         'VW_APEX_FACILITY_DIRECTORY',
         'VW_APEX_TYPE_LOV',
         'VW_APEX_DISTRICT_LOV'
     )
       AND grantee = 'RHFF_READ_ROLE'
       AND privilege = 'SELECT';
    assert_count(v_count, 4, 'APEX read-role grants are incomplete.');

    SELECT COUNT(*) INTO v_count
      FROM user_tab_privs_made
     WHERE table_name IN ('VW_APEX_REVIEW_QUEUE', 'VW_APEX_REASON_LOV')
       AND grantee = 'RHFF_EDITOR_ROLE'
       AND privilege = 'SELECT';
    assert_count(v_count, 2, 'APEX editor-role grants are incomplete.');

    DBMS_OUTPUT.PUT_LINE('APEX view contract and clean-load reconciliation passed.');
END;
/
