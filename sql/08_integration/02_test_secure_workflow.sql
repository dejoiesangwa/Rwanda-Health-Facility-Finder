-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Exercise the secure open/correct/close workflow as one rollback-only test.
-- Connect as: RHFF_OWNER after Phase 7 security and Phase 8 views are installed.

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
    v_new_type_code     facility_type.type_code%TYPE;
    v_longitude         facility.longitude%TYPE;
    v_latitude          facility.latitude%TYPE;
    v_boundary_id       district.boundary_id%TYPE;
    v_review_status     listing_review.review_status%TYPE;
    v_count             PLS_INTEGER;
    v_open_before       PLS_INTEGER;
    v_audit_before      PLS_INTEGER;
    v_started_at        TIMESTAMP WITH TIME ZONE := SYSTIMESTAMP;
BEGIN
    SAVEPOINT phase9_secure_workflow;

    SELECT candidate.facility_id,
           candidate.facility_name,
           candidate.facility_type_id,
           candidate.longitude,
           candidate.latitude,
           district.boundary_id
      INTO v_facility_id,
           v_original_name,
           v_original_type_id,
           v_longitude,
           v_latitude,
           v_boundary_id
      FROM facility candidate
      JOIN district
        ON district.district_id = candidate.district_id
     WHERE candidate.facility_name IS NOT NULL
       AND candidate.longitude IS NOT NULL
       AND NOT EXISTS (
           SELECT 1
             FROM listing_review review
             JOIN review_reason reason
               ON reason.review_reason_id = review.review_reason_id
            WHERE review.facility_id = candidate.facility_id
              AND review.review_status = 'OPEN'
              AND reason.reason_code = 'OTHER_DATA_ISSUE'
       )
       AND ROWNUM = 1;

    SELECT type_code
      INTO v_new_type_code
      FROM facility_type
     WHERE is_active = 'Y'
       AND facility_type_id <> v_original_type_id
       AND ROWNUM = 1;

    SELECT COUNT(*) INTO v_open_before
      FROM listing_review
     WHERE review_status = 'OPEN';
    SELECT COUNT(*) INTO v_audit_before FROM audit_log;

    pkg_rhff_security.set_test_clock(
        TO_TIMESTAMP_TZ(
            '2026-12-07 10:00:00 Africa/Kigali',
            'YYYY-MM-DD HH24:MI:SS TZR'
        )
    );

    pkg_secure_facility_api.open_review(
        p_facility_id => v_facility_id,
        p_reason_code => 'OTHER_DATA_ISSUE',
        p_review_note => 'Phase 9 rollback-only secure workflow test.',
        p_review_id   => v_review_id
    );

    SELECT open_reviews INTO v_count FROM vw_apex_dashboard_kpi;
    IF v_count <> v_open_before + 1 THEN
        RAISE_APPLICATION_ERROR(-20910, 'Opening a review did not update the APEX KPI.');
    END IF;

    pkg_secure_facility_api.correct_facility_name(
        p_review_id => v_review_id,
        p_new_name  => SUBSTR(v_original_name || ' (verified)', 1, 200)
    );
    pkg_secure_facility_api.correct_facility_type(
        p_review_id     => v_review_id,
        p_new_type_code => v_new_type_code
    );
    pkg_secure_facility_api.correct_facility_location(
        p_review_id            => v_review_id,
        p_longitude            => v_longitude,
        p_latitude             => v_latitude,
        p_district_boundary_id => v_boundary_id
    );
    pkg_secure_facility_api.close_review(
        p_review_id       => v_review_id,
        p_new_status      => 'RESOLVED',
        p_resolution_note => 'Phase 9 workflow completed and will be rolled back.'
    );

    SELECT review_status INTO v_review_status
      FROM listing_review
     WHERE review_id = v_review_id;
    IF v_review_status <> 'RESOLVED' THEN
        RAISE_APPLICATION_ERROR(-20911, 'The secure workflow did not resolve the review.');
    END IF;

    SELECT COUNT(*) INTO v_count
      FROM audit_log
     WHERE event_timestamp >= v_started_at
       AND outcome = 'ALLOWED'
       AND action_name IN (
           'OPEN_REVIEW', 'CORRECT_NAME', 'CORRECT_TYPE',
           'CORRECT_LOCATION', 'CLOSE_REVIEW'
       );
    IF v_count < 5 THEN
        RAISE_APPLICATION_ERROR(-20912, 'The secure workflow did not create all allowed audit events.');
    END IF;

    ROLLBACK TO phase9_secure_workflow;
    pkg_rhff_security.clear_test_clock;

    SELECT COUNT(*) INTO v_count
      FROM listing_review
     WHERE review_id = v_review_id;
    IF v_count <> 0 THEN
        RAISE_APPLICATION_ERROR(-20913, 'The workflow review survived caller rollback.');
    END IF;
    SELECT COUNT(*) INTO v_count
      FROM listing_review
     WHERE review_status = 'OPEN';
    IF v_count <> v_open_before THEN
        RAISE_APPLICATION_ERROR(-20914, 'Open-review count was not restored.');
    END IF;
    SELECT COUNT(*) INTO v_count FROM audit_log;
    IF v_count <> v_audit_before THEN
        RAISE_APPLICATION_ERROR(-20915, 'Allowed audit events survived caller rollback.');
    END IF;
    SELECT COUNT(*) INTO v_count
      FROM facility
     WHERE facility_id = v_facility_id
       AND facility_name = v_original_name
       AND facility_type_id = v_original_type_id;
    IF v_count <> 1 THEN
        RAISE_APPLICATION_ERROR(-20916, 'Facility values were not restored by rollback.');
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'Secure workflow passed: open, KPI refresh, three corrections, close, ' ||
        'audit and caller rollback.'
    );
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO phase9_secure_workflow;
        pkg_rhff_security.clear_test_clock;
        RAISE;
END;
/
