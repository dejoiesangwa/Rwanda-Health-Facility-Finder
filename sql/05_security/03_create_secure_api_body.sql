-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Enforce editing policy and preserve autonomous denial evidence.
-- Connect as: RHFF_OWNER after both supporting packages exist.

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE PACKAGE BODY pkg_secure_facility_api AS
    PROCEDURE record_denial(
        p_action_name      IN audit_log.action_name%TYPE,
        p_object_name      IN audit_log.object_name%TYPE,
        p_record_key       IN audit_log.record_key%TYPE,
        p_error_code       IN NUMBER,
        p_error_message    IN VARCHAR2,
        p_attempted_values IN CLOB DEFAULT NULL
    ) IS
    BEGIN
        pkg_rhff_security.log_denied_attempt(
            p_action_name      => p_action_name,
            p_object_name      => p_object_name,
            p_record_key       => p_record_key,
            p_error_code       => p_error_code,
            p_reason_text      => p_error_message,
            p_attempted_values => p_attempted_values
        );
    END record_denial;

    PROCEDURE open_review(
        p_facility_id IN facility.facility_id%TYPE,
        p_reason_code IN review_reason.reason_code%TYPE,
        p_review_note IN listing_review.review_note%TYPE,
        p_review_id   OUT listing_review.review_id%TYPE
    ) IS
        v_error_code    NUMBER;
        v_error_message VARCHAR2(500);
    BEGIN
        SAVEPOINT secure_open_review;
        pkg_rhff_security.assert_editing_allowed(
            'OPEN_REVIEW', 'LISTING_REVIEW', TO_CHAR(p_facility_id)
        );
        pkg_facility_directory.open_review(
            p_facility_id, p_reason_code, p_review_note, p_review_id
        );
    EXCEPTION
        WHEN OTHERS THEN
            v_error_code := SQLCODE;
            v_error_message := SQLERRM;
            ROLLBACK TO secure_open_review;
            record_denial(
                'OPEN_REVIEW',
                'LISTING_REVIEW',
                TO_CHAR(p_facility_id),
                v_error_code,
                v_error_message,
                TO_CLOB(
                    'reason_code=' || NVL(p_reason_code, '<NULL>') ||
                    ';note_length=' || NVL(TO_CHAR(LENGTH(p_review_note)), '0')
                )
            );
            RAISE;
    END open_review;

    PROCEDURE correct_facility_name(
        p_review_id IN listing_review.review_id%TYPE,
        p_new_name  IN facility.facility_name%TYPE
    ) IS
        v_error_code    NUMBER;
        v_error_message VARCHAR2(500);
    BEGIN
        SAVEPOINT secure_correct_name;
        pkg_rhff_security.assert_editing_allowed(
            'CORRECT_NAME', 'FACILITY', 'review_id=' || p_review_id
        );
        pkg_facility_directory.correct_facility_name(p_review_id, p_new_name);
    EXCEPTION
        WHEN OTHERS THEN
            v_error_code := SQLCODE;
            v_error_message := SQLERRM;
            ROLLBACK TO secure_correct_name;
            record_denial(
                'CORRECT_NAME',
                'FACILITY',
                'review_id=' || p_review_id,
                v_error_code,
                v_error_message,
                TO_CLOB('name_length=' || NVL(TO_CHAR(LENGTH(p_new_name)), '0'))
            );
            RAISE;
    END correct_facility_name;

    PROCEDURE correct_facility_type(
        p_review_id     IN listing_review.review_id%TYPE,
        p_new_type_code IN facility_type.type_code%TYPE
    ) IS
        v_error_code    NUMBER;
        v_error_message VARCHAR2(500);
    BEGIN
        SAVEPOINT secure_correct_type;
        pkg_rhff_security.assert_editing_allowed(
            'CORRECT_TYPE', 'FACILITY', 'review_id=' || p_review_id
        );
        pkg_facility_directory.correct_facility_type(p_review_id, p_new_type_code);
    EXCEPTION
        WHEN OTHERS THEN
            v_error_code := SQLCODE;
            v_error_message := SQLERRM;
            ROLLBACK TO secure_correct_type;
            record_denial(
                'CORRECT_TYPE',
                'FACILITY',
                'review_id=' || p_review_id,
                v_error_code,
                v_error_message,
                TO_CLOB('type_code=' || NVL(p_new_type_code, '<NULL>'))
            );
            RAISE;
    END correct_facility_type;

    PROCEDURE correct_facility_location(
        p_review_id            IN listing_review.review_id%TYPE,
        p_longitude            IN facility.longitude%TYPE,
        p_latitude             IN facility.latitude%TYPE,
        p_district_boundary_id IN district.boundary_id%TYPE DEFAULT NULL
    ) IS
        v_error_code    NUMBER;
        v_error_message VARCHAR2(500);
    BEGIN
        SAVEPOINT secure_correct_location;
        pkg_rhff_security.assert_editing_allowed(
            'CORRECT_LOCATION', 'FACILITY', 'review_id=' || p_review_id
        );
        pkg_facility_directory.correct_facility_location(
            p_review_id,
            p_longitude,
            p_latitude,
            p_district_boundary_id
        );
    EXCEPTION
        WHEN OTHERS THEN
            v_error_code := SQLCODE;
            v_error_message := SQLERRM;
            ROLLBACK TO secure_correct_location;
            record_denial(
                'CORRECT_LOCATION',
                'FACILITY',
                'review_id=' || p_review_id,
                v_error_code,
                v_error_message,
                TO_CLOB(
                    'longitude=' || NVL(TO_CHAR(p_longitude), '<NULL>') ||
                    ';latitude=' || NVL(TO_CHAR(p_latitude), '<NULL>') ||
                    ';boundary_id=' || NVL(p_district_boundary_id, '<NULL>')
                )
            );
            RAISE;
    END correct_facility_location;

    PROCEDURE close_review(
        p_review_id       IN listing_review.review_id%TYPE,
        p_new_status      IN listing_review.review_status%TYPE,
        p_resolution_note IN listing_review.resolution_note%TYPE
    ) IS
        v_error_code    NUMBER;
        v_error_message VARCHAR2(500);
    BEGIN
        SAVEPOINT secure_close_review;
        pkg_rhff_security.assert_editing_allowed(
            'CLOSE_REVIEW', 'LISTING_REVIEW', TO_CHAR(p_review_id)
        );
        pkg_facility_directory.close_review(
            p_review_id, p_new_status, p_resolution_note
        );
    EXCEPTION
        WHEN OTHERS THEN
            v_error_code := SQLCODE;
            v_error_message := SQLERRM;
            ROLLBACK TO secure_close_review;
            record_denial(
                'CLOSE_REVIEW',
                'LISTING_REVIEW',
                TO_CHAR(p_review_id),
                v_error_code,
                v_error_message,
                TO_CLOB(
                    'status=' || NVL(p_new_status, '<NULL>') ||
                    ';note_length=' || NVL(TO_CHAR(LENGTH(p_resolution_note)), '0')
                )
            );
            RAISE;
    END close_review;

    FUNCTION get_facility_display_name(
        p_facility_id IN facility.facility_id%TYPE
    ) RETURN VARCHAR2 IS
    BEGIN
        RETURN pkg_facility_directory.get_facility_display_name(p_facility_id);
    END get_facility_display_name;

    FUNCTION get_open_review_count(
        p_facility_id IN facility.facility_id%TYPE DEFAULT NULL
    ) RETURN NUMBER IS
    BEGIN
        RETURN pkg_facility_directory.get_open_review_count(p_facility_id);
    END get_open_review_count;
END pkg_secure_facility_api;
/

SHOW ERRORS PACKAGE BODY pkg_secure_facility_api

PROMPT PKG_SECURE_FACILITY_API body created.
