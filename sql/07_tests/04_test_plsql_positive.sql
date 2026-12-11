-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Demonstrate the complete successful review/correction/close workflow.
-- Connect as: RHFF_OWNER after Phase 6 installation.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_facility_id       facility.facility_id%TYPE;
    v_review_id         listing_review.review_id%TYPE;
    v_original_name     facility.facility_name%TYPE;
    v_original_type_id  facility.facility_type_id%TYPE;
    v_original_longitude facility.longitude%TYPE;
    v_original_latitude  facility.latitude%TYPE;
    v_original_district  facility.district_id%TYPE;
    v_boundary_id       district.boundary_id%TYPE;
    v_new_type_code     facility_type.type_code%TYPE;
    v_expected_type_id  facility_type.facility_type_id%TYPE;
    v_after_type_id     facility.facility_type_id%TYPE;
    v_after_longitude   facility.longitude%TYPE;
    v_after_latitude    facility.latitude%TYPE;
    v_after_district    facility.district_id%TYPE;
    v_display_name      VARCHAR2(200);
    v_open_count_before PLS_INTEGER;
    v_open_count_after  PLS_INTEGER;
    v_count             PLS_INTEGER;
    v_test_started      TIMESTAMP WITH TIME ZONE := SYSTIMESTAMP;
BEGIN
    SAVEPOINT phase6_positive_test;

    SELECT candidate.facility_id,
           candidate.facility_name,
           candidate.facility_type_id,
           candidate.longitude,
           candidate.latitude,
           candidate.district_id,
           district.boundary_id
      INTO v_facility_id,
           v_original_name,
           v_original_type_id,
           v_original_longitude,
           v_original_latitude,
           v_original_district,
           v_boundary_id
      FROM facility candidate
      JOIN district
        ON district.district_id = candidate.district_id
     WHERE facility_name IS NOT NULL
       AND longitude IS NOT NULL
       AND NOT EXISTS (
           SELECT 1
             FROM listing_review review
             JOIN review_reason reason
               ON reason.review_reason_id = review.review_reason_id
            WHERE review.facility_id = candidate.facility_id
              AND reason.reason_code = 'OTHER_DATA_ISSUE'
       )
       AND ROWNUM = 1;

    v_open_count_before := pkg_facility_directory.get_open_review_count(v_facility_id);

    pkg_facility_directory.open_review(
        p_facility_id => v_facility_id,
        p_reason_code => 'OTHER_DATA_ISSUE',
        p_review_note => 'Phase 6 rollback-only positive workflow test.',
        p_review_id   => v_review_id
    );

    pkg_facility_directory.correct_facility_name(
        p_review_id => v_review_id,
        p_new_name  => 'Phase 6 Rollback Test Facility'
    );

    SELECT type_code, facility_type_id
      INTO v_new_type_code, v_expected_type_id
      FROM facility_type
     WHERE is_active = 'Y'
       AND facility_type_id <> v_original_type_id
       AND ROWNUM = 1;

    pkg_facility_directory.correct_facility_type(
        p_review_id     => v_review_id,
        p_new_type_code => v_new_type_code
    );

    pkg_facility_directory.correct_facility_location(
        p_review_id            => v_review_id,
        p_longitude            => v_original_longitude,
        p_latitude             => v_original_latitude,
        p_district_boundary_id => v_boundary_id
    );

    SELECT facility_type_id, longitude, latitude, district_id
      INTO v_after_type_id,
           v_after_longitude,
           v_after_latitude,
           v_after_district
      FROM facility
     WHERE facility_id = v_facility_id;
    IF v_after_type_id <> v_expected_type_id
       OR v_after_longitude <> v_original_longitude
       OR v_after_latitude <> v_original_latitude
       OR v_after_district <> v_original_district THEN
        RAISE_APPLICATION_ERROR(-20615, 'Typed correction procedures returned unexpected values.');
    END IF;

    v_display_name := pkg_facility_directory.get_facility_display_name(v_facility_id);
    IF v_display_name <> 'Phase 6 Rollback Test Facility' THEN
        RAISE_APPLICATION_ERROR(-20610, 'Facility display-name function returned the wrong value.');
    END IF;

    pkg_facility_directory.close_review(
        p_review_id       => v_review_id,
        p_new_status      => 'RESOLVED',
        p_resolution_note => 'Positive workflow verified; all changes will be rolled back.'
    );

    SELECT COUNT(*) INTO v_count
      FROM listing_review
     WHERE review_id = v_review_id
       AND review_status = 'RESOLVED'
       AND closed_by = SYS_CONTEXT('USERENV', 'SESSION_USER')
       AND closed_at IS NOT NULL;
    IF v_count <> 1 THEN
        RAISE_APPLICATION_ERROR(-20611, 'Review did not close correctly.');
    END IF;

    SELECT COUNT(*) INTO v_count
      FROM audit_log
     WHERE event_timestamp >= v_test_started
       AND (
           (action_name = 'OPEN_REVIEW' AND record_key = TO_CHAR(v_review_id))
           OR (action_name = 'CORRECT_NAME' AND record_key = TO_CHAR(v_facility_id))
           OR (action_name = 'CORRECT_TYPE' AND record_key = TO_CHAR(v_facility_id))
           OR (action_name = 'CORRECT_LOCATION' AND record_key = TO_CHAR(v_facility_id))
           OR (action_name = 'CLOSE_REVIEW' AND record_key = TO_CHAR(v_review_id))
       );
    IF v_count < 5 THEN
        RAISE_APPLICATION_ERROR(-20612, 'Allowed workflow audit evidence is incomplete.');
    END IF;

    v_open_count_after := pkg_facility_directory.get_open_review_count(v_facility_id);
    IF v_open_count_after <> v_open_count_before THEN
        RAISE_APPLICATION_ERROR(-20613, 'Open-review count did not return to its starting value.');
    END IF;

    ROLLBACK TO phase6_positive_test;

    SELECT facility_name, facility_type_id, longitude, latitude, district_id
      INTO v_display_name,
           v_after_type_id,
           v_after_longitude,
           v_after_latitude,
           v_after_district
      FROM facility
     WHERE facility_id = v_facility_id;
    IF v_display_name <> v_original_name
       OR v_after_type_id <> v_original_type_id
       OR v_after_longitude <> v_original_longitude
       OR v_after_latitude <> v_original_latitude
       OR v_after_district <> v_original_district THEN
        RAISE_APPLICATION_ERROR(-20614, 'Caller rollback did not restore the facility values.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Positive package workflow passed and was rolled back.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO phase6_positive_test;
        RAISE;
END;
/
