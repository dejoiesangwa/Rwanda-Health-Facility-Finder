-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Prove quote/comment payloads are stored as values, not executed as SQL.
-- Connect as: RHFF_OWNER after Phase 7 installation.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_facility_id facility.facility_id%TYPE;
    v_review_id   listing_review.review_id%TYPE;
    v_name        facility.facility_name%TYPE := q'[Clinic ' OR '1'='1]';
    v_note        listing_review.review_note%TYPE := q'[Injection text: ' OR 1=1 --]';
    v_count       PLS_INTEGER;
BEGIN
    SAVEPOINT phase7_injection_test;
    pkg_rhff_security.set_test_clock(
        TO_TIMESTAMP_TZ(
            '2026-12-07 10:00:00 Africa/Kigali',
            'YYYY-MM-DD HH24:MI:SS TZR'
        )
    );

    SELECT facility_id
      INTO v_facility_id
      FROM facility candidate
     WHERE NOT EXISTS (
           SELECT 1
             FROM listing_review review
             JOIN review_reason reason
               ON reason.review_reason_id = review.review_reason_id
            WHERE review.facility_id = candidate.facility_id
              AND reason.reason_code = 'OTHER_DATA_ISSUE'
       )
       AND ROWNUM = 1;

    pkg_secure_facility_api.open_review(
        v_facility_id, 'OTHER_DATA_ISSUE', v_note, v_review_id
    );
    pkg_secure_facility_api.correct_facility_name(v_review_id, v_name);

    SELECT COUNT(*) INTO v_count
      FROM listing_review
     WHERE review_id = v_review_id
       AND review_note = v_note;
    IF v_count <> 1 THEN
        RAISE_APPLICATION_ERROR(-20830, 'The quoted review note was not stored literally.');
    END IF;

    SELECT COUNT(*) INTO v_count
      FROM facility
     WHERE facility_id = v_facility_id
       AND facility_name = v_name;
    IF v_count <> 1 THEN
        RAISE_APPLICATION_ERROR(-20831, 'The quoted facility name was not stored literally.');
    END IF;

    SELECT COUNT(*) INTO v_count FROM facility;
    IF v_count <> 600 THEN
        RAISE_APPLICATION_ERROR(-20832, 'The injection test changed the facility row count.');
    END IF;

    ROLLBACK TO phase7_injection_test;
    pkg_rhff_security.clear_test_clock;
    DBMS_OUTPUT.PUT_LINE('SQL injection-value test passed and was rolled back.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO phase7_injection_test;
        pkg_rhff_security.clear_test_clock;
        RAISE;
END;
/
