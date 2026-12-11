-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Prove that the package leaves COMMIT and final ROLLBACK to its caller.
-- Connect as: RHFF_OWNER after Phase 6 installation.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_facility_id facility.facility_id%TYPE;
    v_review_id   listing_review.review_id%TYPE;
    v_audit_before PLS_INTEGER;
    v_audit_after  PLS_INTEGER;
    v_count        PLS_INTEGER;
BEGIN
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

    SELECT COUNT(*) INTO v_audit_before FROM audit_log;
    SAVEPOINT caller_transaction_test;

    pkg_facility_directory.open_review(
        v_facility_id,
        'OTHER_DATA_ISSUE',
        'Caller-controlled transaction test.',
        v_review_id
    );

    ROLLBACK TO caller_transaction_test;

    SELECT COUNT(*) INTO v_count
      FROM listing_review
     WHERE review_id = v_review_id;
    IF v_count <> 0 THEN
        RAISE_APPLICATION_ERROR(-20640, 'Package committed a review unexpectedly.');
    END IF;

    SELECT COUNT(*) INTO v_audit_after FROM audit_log;
    IF v_audit_after <> v_audit_before THEN
        RAISE_APPLICATION_ERROR(-20641, 'Allowed audit row ignored the caller rollback.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Caller-controlled transaction test passed.');
END;
/
