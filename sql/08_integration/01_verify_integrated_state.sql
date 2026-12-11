-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Verify the final integrated Oracle state and regression fixes.
-- Connect as: RHFF_OWNER after Phases 5 through 8 are installed.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_count        PLS_INTEGER;
    v_total        PLS_INTEGER;
    v_coordinates  PLS_INTEGER;
    v_missing_name PLS_INTEGER;
    v_open_reviews PLS_INTEGER;

    PROCEDURE assert_equal(
        p_actual   IN NUMBER,
        p_expected IN NUMBER,
        p_message  IN VARCHAR2
    ) IS
    BEGIN
        IF p_actual <> p_expected THEN
            RAISE_APPLICATION_ERROR(
                -20900,
                p_message || ' Expected=' || p_expected || ', actual=' || p_actual || '.'
            );
        END IF;
    END assert_equal;

BEGIN
    IF SYS_CONTEXT('USERENV', 'SESSION_USER') <> 'RHFF_OWNER' THEN
        RAISE_APPLICATION_ERROR(-20901, 'Run Phase 9 owner tests as RHFF_OWNER.');
    END IF;
    IF SYS_CONTEXT('USERENV', 'CON_NAME') = 'CDB$ROOT' THEN
        RAISE_APPLICATION_ERROR(-20902, 'Connect to the project PDB, not CDB$ROOT.');
    END IF;

    SELECT COUNT(*) INTO v_count
      FROM user_objects
     WHERE status <> 'VALID';
    assert_equal(v_count, 0, 'Invalid schema objects remain.');

    SELECT COUNT(*) INTO v_count FROM stg_facility_import;
    assert_equal(v_count, 600, 'Staging count is wrong.');
    SELECT COUNT(*) INTO v_count
      FROM stg_facility_import
     WHERE load_status = 'LOADED';
    assert_equal(v_count, 600, 'Loaded staging count is wrong.');
    SELECT COUNT(*) INTO v_count
      FROM stg_facility_import
     WHERE load_status = 'REJECTED';
    assert_equal(v_count, 0, 'Rejected staging count is wrong.');

    SELECT COUNT(*) INTO v_count FROM facility;
    assert_equal(v_count, 600, 'Facility count is wrong.');
    SELECT COUNT(*) INTO v_count FROM province;
    assert_equal(v_count, 5, 'Province count is wrong.');
    SELECT COUNT(*) INTO v_count FROM district;
    assert_equal(v_count, 30, 'District count is wrong.');
    SELECT COUNT(*) INTO v_count
      FROM facility
     WHERE longitude IS NOT NULL AND latitude IS NOT NULL;
    assert_equal(v_count, 554, 'Coordinate count is wrong.');
    SELECT COUNT(*) INTO v_count
      FROM facility
     WHERE facility_name IS NULL;
    assert_equal(v_count, 27, 'Missing-name count is wrong.');
    SELECT COUNT(*) INTO v_count
      FROM listing_review
     WHERE review_status = 'OPEN';
    assert_equal(v_count, 73, 'Open-review count is wrong.');

    SELECT total_facilities,
           facilities_with_coordinates,
           facilities_missing_names,
           open_reviews
      INTO v_total, v_coordinates, v_missing_name, v_open_reviews
      FROM vw_apex_dashboard_kpi;
    assert_equal(v_total, 600, 'APEX total KPI is wrong.');
    assert_equal(v_coordinates, 554, 'APEX coordinate KPI is wrong.');
    assert_equal(v_missing_name, 27, 'APEX missing-name KPI is wrong.');
    assert_equal(v_open_reviews, 73, 'APEX open-review KPI is wrong.');

    SELECT COUNT(*) INTO v_count
      FROM vw_facility_type_summary
     WHERE facility_count = 0
       AND missing_coordinate_count <> 0;
    assert_equal(
        v_count,
        0,
        'Unused types received a false missing-coordinate count.'
    );

    SELECT COUNT(*) INTO v_count
      FROM user_views
     WHERE view_name IN (
         'VW_APEX_DASHBOARD_KPI',
         'VW_APEX_FACILITY_DIRECTORY',
         'VW_APEX_REVIEW_QUEUE',
         'VW_APEX_TYPE_LOV',
         'VW_APEX_REASON_LOV',
         'VW_APEX_DISTRICT_LOV'
     );
    assert_equal(v_count, 6, 'The APEX view contract is incomplete.');

    SELECT COUNT(*) INTO v_count
      FROM user_objects
     WHERE object_name IN (
         'PKG_FACILITY_DIRECTORY',
         'PKG_RHFF_SECURITY',
         'PKG_SECURE_FACILITY_API'
     )
       AND object_type IN ('PACKAGE', 'PACKAGE BODY')
       AND status = 'VALID';
    assert_equal(v_count, 6, 'One or more package units are not valid.');

    SELECT COUNT(*) INTO v_count
      FROM user_objects
     WHERE object_name IN ('TRG_AUDIT_LOG_IMMUTABLE', 'TRG_HOLIDAY_AUDIT')
       AND object_type = 'TRIGGER'
       AND status = 'VALID';
    assert_equal(v_count, 2, 'Security triggers are not both valid.');

    SELECT COUNT(*) INTO v_count
      FROM user_indexes
     WHERE index_name IN (
         'IDX_FACILITY_NAME_UPPER',
         'IDX_FACILITY_TYPE',
         'IDX_FACILITY_DISTRICT',
         'IDX_REVIEW_FACILITY',
         'UQ_LISTING_REVIEW_OPEN'
     )
       AND status = 'VALID';
    assert_equal(v_count, 5, 'Required search/workflow indexes are not valid.');

    DBMS_OUTPUT.PUT_LINE(
        'Integrated state passed: 600 facilities, 554 mapped coordinates, ' ||
        '27 missing names, 73 open reviews and no invalid schema objects.'
    );
END;
/
