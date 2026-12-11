-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Verify friendly failures for invalid and duplicate operations.
-- Connect as: RHFF_OWNER after Phase 6 installation.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_facility_id facility.facility_id%TYPE;
    v_review_id   listing_review.review_id%TYPE;
    v_other_id    listing_review.review_id%TYPE;
BEGIN
    SAVEPOINT phase6_negative_test;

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

    BEGIN
        pkg_facility_directory.open_review(
            v_facility_id, 'OTHER_DATA_ISSUE', '   ', v_other_id
        );
        RAISE_APPLICATION_ERROR(-20620, 'A blank review note was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE <> -20501 THEN
                RAISE;
            END IF;
    END;

    pkg_facility_directory.open_review(
        v_facility_id,
        'OTHER_DATA_ISSUE',
        'Create one review for duplicate and validation tests.',
        v_review_id
    );

    BEGIN
        pkg_facility_directory.open_review(
            v_facility_id,
            'OTHER_DATA_ISSUE',
            'This duplicate review must be rejected.',
            v_other_id
        );
        RAISE_APPLICATION_ERROR(-20621, 'A duplicate open review was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE <> -20504 THEN
                RAISE;
            END IF;
    END;

    BEGIN
        pkg_facility_directory.close_review(
            v_review_id, 'REOPENED', 'Invalid status test.'
        );
        RAISE_APPLICATION_ERROR(-20622, 'An invalid review status was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE <> -20517 THEN
                RAISE;
            END IF;
    END;

    BEGIN
        pkg_facility_directory.correct_facility_location(
            v_review_id, 181, -2, NULL
        );
        RAISE_APPLICATION_ERROR(-20623, 'An invalid longitude was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE <> -20514 THEN
                RAISE;
            END IF;
    END;

    pkg_facility_directory.close_review(
        v_review_id, 'DISMISSED', 'Close the rollback-only negative test review.'
    );

    BEGIN
        pkg_facility_directory.correct_facility_name(
            v_review_id, 'A closed review must not permit this change'
        );
        RAISE_APPLICATION_ERROR(-20624, 'A correction used a closed review.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE <> -20510 THEN
                RAISE;
            END IF;
    END;

    ROLLBACK TO phase6_negative_test;
    DBMS_OUTPUT.PUT_LINE('Negative package tests passed and were rolled back.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO phase6_negative_test;
        RAISE;
END;
/
