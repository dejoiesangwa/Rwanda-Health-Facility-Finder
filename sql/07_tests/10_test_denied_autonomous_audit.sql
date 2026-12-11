-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Prove a denied edit is logged after its business transaction rolls back.
-- Connect as: RHFF_OWNER after Phase 7 installation.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_facility_id facility.facility_id%TYPE;
    v_review_id   listing_review.review_id%TYPE;
    v_count_before PLS_INTEGER;
    v_count_after  PLS_INTEGER;
    v_audit_count  PLS_INTEGER;
    v_started      TIMESTAMP WITH TIME ZONE := SYSTIMESTAMP;
BEGIN
    SAVEPOINT phase7_denied_audit_test;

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

    SELECT COUNT(*) INTO v_count_before
      FROM listing_review review
      JOIN review_reason reason
        ON reason.review_reason_id = review.review_reason_id
     WHERE review.facility_id = v_facility_id
       AND reason.reason_code = 'OTHER_DATA_ISSUE';

    pkg_rhff_security.set_test_clock(
        TO_TIMESTAMP_TZ(
            '2026-12-06 10:00:00 Africa/Kigali',
            'YYYY-MM-DD HH24:MI:SS TZR'
        )
    );

    BEGIN
        pkg_secure_facility_api.open_review(
            v_facility_id,
            'OTHER_DATA_ISSUE',
            'This Sunday edit must be denied and audited.',
            v_review_id
        );
        RAISE_APPLICATION_ERROR(-20810, 'A Sunday modification was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE <> -20701 THEN
                RAISE;
            END IF;
    END;

    ROLLBACK TO phase7_denied_audit_test;
    pkg_rhff_security.clear_test_clock;

    SELECT COUNT(*) INTO v_count_after
      FROM listing_review review
      JOIN review_reason reason
        ON reason.review_reason_id = review.review_reason_id
     WHERE review.facility_id = v_facility_id
       AND reason.reason_code = 'OTHER_DATA_ISSUE';
    IF v_count_after <> v_count_before THEN
        RAISE_APPLICATION_ERROR(-20811, 'The denied review changed business data.');
    END IF;

    SELECT COUNT(*) INTO v_audit_count
      FROM audit_log
     WHERE event_timestamp >= v_started
       AND action_name = 'OPEN_REVIEW'
       AND object_name = 'LISTING_REVIEW'
       AND record_key = TO_CHAR(v_facility_id)
       AND outcome = 'DENIED'
       AND reason_text LIKE '%-20701%';
    IF v_audit_count <> 1 THEN
        RAISE_APPLICATION_ERROR(-20812, 'The autonomous denied audit row did not survive.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Denied autonomous audit test passed; one evidence row remains.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO phase7_denied_audit_test;
        pkg_rhff_security.clear_test_clock;
        RAISE;
END;
/
