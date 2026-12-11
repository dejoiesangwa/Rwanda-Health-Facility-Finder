-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Test Phase 5 referential actions and selected negative constraints.
-- Connect as: RHFF_OWNER after the complete Phase 5 load.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_province_id      province.province_id%TYPE;
    v_district_id      district.district_id%TYPE;
    v_type_id          facility_type.facility_type_id%TYPE;
    v_facility_id      facility.facility_id%TYPE;
    v_reason_id        review_reason.review_reason_id%TYPE;
    v_review_id        listing_review.review_id%TYPE;
    v_count            PLS_INTEGER;
    v_facility_district facility.district_id%TYPE;
BEGIN
    SAVEPOINT referential_action_test;

    SELECT facility_type_id INTO v_type_id
      FROM facility_type WHERE type_code = 'HOSPITAL';

    v_province_id := seq_province.NEXTVAL;
    v_district_id := seq_district.NEXTVAL;
    v_facility_id := seq_facility.NEXTVAL;
    v_reason_id := seq_review_reason.NEXTVAL;
    v_review_id := seq_listing_review.NEXTVAL;

    INSERT INTO province VALUES (v_province_id, 'TEST-00', 'Test Province');
    INSERT INTO district VALUES (v_district_id, v_province_id, 'Test District', 'TEST-BOUNDARY');
    INSERT INTO facility (
        facility_id, source_uuid, osm_id, osm_type, facility_name,
        facility_type_id, district_id, longitude, latitude,
        completeness_score, source_updated_at
    ) VALUES (
        v_facility_id, '00000000000000000000000000000000',
        99999999999999999999, 'NODE', 'Rollback Test Facility',
        v_type_id, v_district_id, 30, -2, 50, SYSTIMESTAMP
    );
    INSERT INTO review_reason VALUES (
        v_reason_id, 'ROLLBACK_TEST', 'Rollback-only test reason', 'N', 'Y'
    );
    INSERT INTO listing_review (
        review_id, facility_id, review_reason_id, review_status,
        review_note, opened_by
    ) VALUES (
        v_review_id, v_facility_id, v_reason_id, 'OPEN',
        'Test referential actions and roll back.', USER
    );

    DELETE FROM district WHERE district_id = v_district_id;
    SELECT district_id INTO v_facility_district
      FROM facility WHERE facility_id = v_facility_id;
    IF v_facility_district IS NOT NULL THEN
        RAISE_APPLICATION_ERROR(-20300, 'ON DELETE SET NULL test failed.');
    END IF;

    DELETE FROM facility WHERE facility_id = v_facility_id;
    SELECT COUNT(*) INTO v_count
      FROM listing_review WHERE review_id = v_review_id;
    IF v_count <> 0 THEN
        RAISE_APPLICATION_ERROR(-20301, 'ON DELETE CASCADE test failed.');
    END IF;

    ROLLBACK TO referential_action_test;
    DBMS_OUTPUT.PUT_LINE('Referential-action tests passed and were rolled back.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO referential_action_test;
        RAISE;
END;
/

DECLARE
    v_type_id facility_type.facility_type_id%TYPE;
BEGIN
    SELECT facility_type_id INTO v_type_id
      FROM facility_type WHERE type_code = 'HOSPITAL';

    SAVEPOINT invalid_coordinate_test;
    BEGIN
        INSERT INTO facility (
            facility_id, source_uuid, osm_id, osm_type, facility_name,
            facility_type_id, longitude, latitude,
            completeness_score, source_updated_at
        ) VALUES (
            seq_facility.NEXTVAL, '11111111111111111111111111111111',
            99999999999999999998, 'NODE', 'Invalid Coordinate Test',
            v_type_id, 181, -2, 50, SYSTIMESTAMP
        );
        RAISE_APPLICATION_ERROR(-20302, 'Invalid longitude was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE <> -2290 THEN
                RAISE;
            END IF;
    END;
    ROLLBACK TO invalid_coordinate_test;
    DBMS_OUTPUT.PUT_LINE('Invalid-coordinate rejection test passed.');
END;
/

DECLARE
    v_facility_id facility.facility_id%TYPE;
    v_reason_id review_reason.review_reason_id%TYPE;
BEGIN
    SELECT facility_id, review_reason_id
      INTO v_facility_id, v_reason_id
      FROM listing_review
     WHERE review_status = 'OPEN'
       AND ROWNUM = 1;

    SAVEPOINT duplicate_open_review_test;
    BEGIN
        INSERT INTO listing_review (
            review_id, facility_id, review_reason_id, review_status,
            review_note, opened_by
        ) VALUES (
            seq_listing_review.NEXTVAL, v_facility_id, v_reason_id, 'OPEN',
            'This duplicate open review must be rejected.', USER
        );
        RAISE_APPLICATION_ERROR(-20303, 'Duplicate open review was accepted.');
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN NULL;
    END;
    ROLLBACK TO duplicate_open_review_test;
    DBMS_OUTPUT.PUT_LINE('Duplicate-open-review rejection test passed.');
END;
/
