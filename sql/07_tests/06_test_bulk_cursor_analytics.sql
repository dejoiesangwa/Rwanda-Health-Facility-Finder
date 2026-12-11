-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Exercise bulk processing, explicit cursor output and window analytics.
-- Connect as: RHFF_OWNER after Phase 6 installation.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_facility_id  facility.facility_id%TYPE;
    v_type_id      facility_type.facility_type_id%TYPE;
    v_created      PLS_INTEGER;
    v_count        PLS_INTEGER;
BEGIN
    SAVEPOINT phase6_bulk_test;

    SELECT facility_type_id INTO v_type_id
      FROM facility_type
     WHERE type_code = 'HOSPITAL';

    v_facility_id := seq_facility.NEXTVAL;
    INSERT INTO facility (
        facility_id,
        source_uuid,
        osm_id,
        osm_type,
        facility_name,
        facility_type_id,
        district_id,
        longitude,
        latitude,
        completeness_score,
        source_updated_at
    ) VALUES (
        v_facility_id,
        '33333333333333333333333333333333',
        99999999999999999997,
        'NODE',
        NULL,
        v_type_id,
        NULL,
        NULL,
        NULL,
        0,
        SYSTIMESTAMP
    );

    pkg_facility_directory.sync_missing_data_reviews(v_created);
    IF v_created <> 2 THEN
        RAISE_APPLICATION_ERROR(-20630, 'Bulk synchronization did not create two reviews.');
    END IF;

    SELECT COUNT(*) INTO v_count
      FROM listing_review
     WHERE facility_id = v_facility_id
       AND review_status = 'OPEN';
    IF v_count <> 2 THEN
        RAISE_APPLICATION_ERROR(-20631, 'Bulk-created review rows are incomplete.');
    END IF;

    pkg_facility_directory.sync_missing_data_reviews(v_created);
    IF v_created <> 0 THEN
        RAISE_APPLICATION_ERROR(-20632, 'Bulk synchronization is not idempotent.');
    END IF;

    pkg_facility_directory.print_open_reviews(2);

    ROLLBACK TO phase6_bulk_test;
    DBMS_OUTPUT.PUT_LINE('Bulk and explicit-cursor tests passed and were rolled back.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO phase6_bulk_test;
        RAISE;
END;
/

DECLARE
    v_count        PLS_INTEGER;
    v_min_count    PLS_INTEGER;
    v_max_count    PLS_INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM vw_facility_analytics;
    IF v_count <> 600 THEN
        RAISE_APPLICATION_ERROR(-20633, 'Analytical view row count is not 600.');
    END IF;

    SELECT MIN(type_facility_count), MAX(type_facility_count)
      INTO v_min_count, v_max_count
      FROM vw_facility_analytics
     WHERE type_code = 'HOSPITAL';
    IF v_min_count <> 330 OR v_max_count <> 330 THEN
        RAISE_APPLICATION_ERROR(-20634, 'Hospital window count is not 330.');
    END IF;

    SELECT COUNT(*) INTO v_count
      FROM vw_facility_analytics
     WHERE type_average_completeness IS NULL
        OR completeness_rank_in_type < 1;
    IF v_count <> 0 THEN
        RAISE_APPLICATION_ERROR(-20635, 'Analytical window values are incomplete.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Analytical window-function tests passed.');
END;
/
