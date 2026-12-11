-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Implement review workflow, typed corrections, audit and PL/SQL features.
-- Connect as: RHFF_OWNER after the package specification exists.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE PACKAGE BODY pkg_facility_directory AS
    PROCEDURE write_allowed_audit(
        p_action_name IN audit_log.action_name%TYPE,
        p_object_name IN audit_log.object_name%TYPE,
        p_record_key  IN audit_log.record_key%TYPE,
        p_reason_text IN audit_log.reason_text%TYPE,
        p_old_values  IN CLOB DEFAULT NULL,
        p_new_values  IN CLOB DEFAULT NULL
    ) IS
    BEGIN
        INSERT INTO audit_log (
            audit_id,
            event_timestamp,
            db_username,
            action_name,
            object_name,
            record_key,
            outcome,
            reason_text,
            old_values,
            new_values
        ) VALUES (
            seq_audit_log.NEXTVAL,
            SYSTIMESTAMP,
            SYS_CONTEXT('USERENV', 'SESSION_USER'),
            p_action_name,
            p_object_name,
            p_record_key,
            'ALLOWED',
            p_reason_text,
            p_old_values,
            p_new_values
        );
    END write_allowed_audit;

    FUNCTION require_open_review(
        p_review_id IN listing_review.review_id%TYPE
    ) RETURN facility.facility_id%TYPE IS
        v_facility_id facility.facility_id%TYPE;
    BEGIN
        SELECT facility_id
          INTO v_facility_id
          FROM listing_review
         WHERE review_id = p_review_id
           AND review_status = 'OPEN'
           FOR UPDATE;
        RETURN v_facility_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(
                -20510,
                'The review does not exist or is no longer open.'
            );
    END require_open_review;

    PROCEDURE open_review(
        p_facility_id IN facility.facility_id%TYPE,
        p_reason_code IN review_reason.reason_code%TYPE,
        p_review_note IN listing_review.review_note%TYPE,
        p_review_id   OUT listing_review.review_id%TYPE
    ) IS
        v_exists           PLS_INTEGER;
        v_review_reason_id review_reason.review_reason_id%TYPE;
        v_reason_code      review_reason.reason_code%TYPE;
        v_note             listing_review.review_note%TYPE;
    BEGIN
        SAVEPOINT open_review_start;

        v_note := TRIM(p_review_note);
        IF v_note IS NULL OR LENGTH(v_note) > 500 THEN
            RAISE_APPLICATION_ERROR(-20501, 'A review note from 1 to 500 characters is required.');
        END IF;

        SELECT COUNT(*)
          INTO v_exists
          FROM facility
         WHERE facility_id = p_facility_id;
        IF v_exists = 0 THEN
            RAISE_APPLICATION_ERROR(-20502, 'The selected facility does not exist.');
        END IF;

        v_reason_code := UPPER(TRIM(p_reason_code));
        BEGIN
            SELECT review_reason_id
              INTO v_review_reason_id
              FROM review_reason
             WHERE reason_code = v_reason_code
               AND is_active = 'Y';
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20503, 'The selected review reason is not active.');
        END;

        p_review_id := seq_listing_review.NEXTVAL;
        INSERT INTO listing_review (
            review_id,
            facility_id,
            review_reason_id,
            review_status,
            review_note,
            opened_by,
            opened_at
        ) VALUES (
            p_review_id,
            p_facility_id,
            v_review_reason_id,
            'OPEN',
            v_note,
            SYS_CONTEXT('USERENV', 'SESSION_USER'),
            SYSTIMESTAMP
        );

        write_allowed_audit(
            p_action_name => 'OPEN_REVIEW',
            p_object_name => 'LISTING_REVIEW',
            p_record_key  => TO_CHAR(p_review_id),
            p_reason_text => 'A controlled review was opened.',
            p_new_values  => TO_CLOB(
                'facility_id=' || p_facility_id ||
                ';reason_code=' || v_reason_code ||
                ';status=OPEN'
            )
        );
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            ROLLBACK TO open_review_start;
            RAISE_APPLICATION_ERROR(
                -20504,
                'An open review already exists for this facility and reason.'
            );
        WHEN OTHERS THEN
            ROLLBACK TO open_review_start;
            RAISE;
    END open_review;

    PROCEDURE correct_facility_name(
        p_review_id IN listing_review.review_id%TYPE,
        p_new_name  IN facility.facility_name%TYPE
    ) IS
        v_facility_id facility.facility_id%TYPE;
        v_old_name    facility.facility_name%TYPE;
        v_new_name    facility.facility_name%TYPE;
    BEGIN
        SAVEPOINT correct_name_start;

        v_new_name := TRIM(p_new_name);
        IF v_new_name IS NULL OR LENGTH(v_new_name) > 200 THEN
            RAISE_APPLICATION_ERROR(-20511, 'A facility name from 1 to 200 characters is required.');
        END IF;

        v_facility_id := require_open_review(p_review_id);
        SELECT facility_name
          INTO v_old_name
          FROM facility
         WHERE facility_id = v_facility_id
         FOR UPDATE;

        UPDATE facility
           SET facility_name = v_new_name
         WHERE facility_id = v_facility_id;

        write_allowed_audit(
            p_action_name => 'CORRECT_NAME',
            p_object_name => 'FACILITY',
            p_record_key  => TO_CHAR(v_facility_id),
            p_reason_text => 'Facility name corrected through review ' || p_review_id || '.',
            p_old_values  => TO_CLOB('facility_name=' || NVL(v_old_name, '<NULL>')),
            p_new_values  => TO_CLOB('facility_name=' || v_new_name)
        );
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK TO correct_name_start;
            RAISE;
    END correct_facility_name;

    PROCEDURE correct_facility_type(
        p_review_id     IN listing_review.review_id%TYPE,
        p_new_type_code IN facility_type.type_code%TYPE
    ) IS
        v_facility_id     facility.facility_id%TYPE;
        v_new_type_id     facility_type.facility_type_id%TYPE;
        v_new_type_code   facility_type.type_code%TYPE;
        v_old_type_code   facility_type.type_code%TYPE;
    BEGIN
        SAVEPOINT correct_type_start;

        v_new_type_code := UPPER(TRIM(p_new_type_code));
        BEGIN
            SELECT facility_type_id
              INTO v_new_type_id
              FROM facility_type
             WHERE type_code = v_new_type_code
               AND is_active = 'Y';
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20512, 'The selected facility type is not active.');
        END;

        v_facility_id := require_open_review(p_review_id);
        SELECT facility_type.type_code
          INTO v_old_type_code
          FROM facility
          JOIN facility_type
            ON facility_type.facility_type_id = facility.facility_type_id
         WHERE facility.facility_id = v_facility_id;

        UPDATE facility
           SET facility_type_id = v_new_type_id
         WHERE facility_id = v_facility_id;

        write_allowed_audit(
            p_action_name => 'CORRECT_TYPE',
            p_object_name => 'FACILITY',
            p_record_key  => TO_CHAR(v_facility_id),
            p_reason_text => 'Facility type corrected through review ' || p_review_id || '.',
            p_old_values  => TO_CLOB('type_code=' || v_old_type_code),
            p_new_values  => TO_CLOB('type_code=' || v_new_type_code)
        );
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK TO correct_type_start;
            RAISE;
    END correct_facility_type;

    PROCEDURE correct_facility_location(
        p_review_id            IN listing_review.review_id%TYPE,
        p_longitude            IN facility.longitude%TYPE,
        p_latitude             IN facility.latitude%TYPE,
        p_district_boundary_id IN district.boundary_id%TYPE DEFAULT NULL
    ) IS
        v_facility_id      facility.facility_id%TYPE;
        v_district_id      district.district_id%TYPE;
        v_old_district_id  district.district_id%TYPE;
        v_old_boundary_id  district.boundary_id%TYPE;
        v_new_boundary_id  district.boundary_id%TYPE;
        v_old_longitude    facility.longitude%TYPE;
        v_old_latitude     facility.latitude%TYPE;
    BEGIN
        SAVEPOINT correct_location_start;

        IF (p_longitude IS NULL AND p_latitude IS NOT NULL)
           OR (p_longitude IS NOT NULL AND p_latitude IS NULL) THEN
            RAISE_APPLICATION_ERROR(-20513, 'Longitude and latitude must be supplied together.');
        END IF;
        IF p_longitude IS NOT NULL
           AND (p_longitude < -180 OR p_longitude > 180
                OR p_latitude < -90 OR p_latitude > 90) THEN
            RAISE_APPLICATION_ERROR(-20514, 'Coordinates are outside the permitted ranges.');
        END IF;
        IF p_longitude IS NULL AND TRIM(p_district_boundary_id) IS NOT NULL THEN
            RAISE_APPLICATION_ERROR(-20515, 'A district cannot be assigned without coordinates.');
        END IF;

        v_new_boundary_id := TRIM(p_district_boundary_id);
        IF v_new_boundary_id IS NOT NULL THEN
            BEGIN
                SELECT district_id
                  INTO v_district_id
                  FROM district
                 WHERE boundary_id = v_new_boundary_id;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    RAISE_APPLICATION_ERROR(-20516, 'The selected district boundary does not exist.');
            END;
        ELSE
            v_district_id := NULL;
        END IF;

        v_facility_id := require_open_review(p_review_id);
        SELECT longitude, latitude, district_id
          INTO v_old_longitude, v_old_latitude, v_old_district_id
          FROM facility
         WHERE facility_id = v_facility_id
         FOR UPDATE;

        IF v_old_district_id IS NOT NULL THEN
            SELECT boundary_id
              INTO v_old_boundary_id
              FROM district
             WHERE district_id = v_old_district_id;
        END IF;

        UPDATE facility
           SET longitude = p_longitude,
               latitude = p_latitude,
               district_id = v_district_id
         WHERE facility_id = v_facility_id;

        write_allowed_audit(
            p_action_name => 'CORRECT_LOCATION',
            p_object_name => 'FACILITY',
            p_record_key  => TO_CHAR(v_facility_id),
            p_reason_text => 'Facility location corrected through review ' || p_review_id || '.',
            p_old_values  => TO_CLOB(
                'longitude=' || NVL(TO_CHAR(v_old_longitude), '<NULL>') ||
                ';latitude=' || NVL(TO_CHAR(v_old_latitude), '<NULL>') ||
                ';boundary_id=' || NVL(v_old_boundary_id, '<NULL>')
            ),
            p_new_values  => TO_CLOB(
                'longitude=' || NVL(TO_CHAR(p_longitude), '<NULL>') ||
                ';latitude=' || NVL(TO_CHAR(p_latitude), '<NULL>') ||
                ';boundary_id=' || NVL(v_new_boundary_id, '<NULL>')
            )
        );
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK TO correct_location_start;
            RAISE;
    END correct_facility_location;

    PROCEDURE close_review(
        p_review_id       IN listing_review.review_id%TYPE,
        p_new_status      IN listing_review.review_status%TYPE,
        p_resolution_note IN listing_review.resolution_note%TYPE
    ) IS
        v_facility_id    facility.facility_id%TYPE;
        v_current_status listing_review.review_status%TYPE;
        v_new_status     listing_review.review_status%TYPE;
        v_note           listing_review.resolution_note%TYPE;
    BEGIN
        SAVEPOINT close_review_start;

        v_new_status := UPPER(TRIM(p_new_status));
        IF v_new_status IS NULL OR v_new_status NOT IN ('RESOLVED', 'DISMISSED') THEN
            RAISE_APPLICATION_ERROR(-20517, 'A review may close only as RESOLVED or DISMISSED.');
        END IF;
        v_note := TRIM(p_resolution_note);
        IF v_note IS NULL OR LENGTH(v_note) > 500 THEN
            RAISE_APPLICATION_ERROR(-20518, 'A resolution note from 1 to 500 characters is required.');
        END IF;

        BEGIN
            SELECT facility_id, review_status
              INTO v_facility_id, v_current_status
              FROM listing_review
             WHERE review_id = p_review_id
             FOR UPDATE;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20519, 'The selected review does not exist.');
        END;

        IF v_current_status <> 'OPEN' THEN
            RAISE_APPLICATION_ERROR(-20520, 'A closed review cannot be changed again.');
        END IF;

        UPDATE listing_review
           SET review_status = v_new_status,
               resolution_note = v_note,
               closed_by = SYS_CONTEXT('USERENV', 'SESSION_USER'),
               closed_at = SYSTIMESTAMP
         WHERE review_id = p_review_id;

        write_allowed_audit(
            p_action_name => 'CLOSE_REVIEW',
            p_object_name => 'LISTING_REVIEW',
            p_record_key  => TO_CHAR(p_review_id),
            p_reason_text => 'Review closed for facility ' || v_facility_id || '.',
            p_old_values  => TO_CLOB('status=OPEN'),
            p_new_values  => TO_CLOB('status=' || v_new_status || ';note=' || v_note)
        );
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK TO close_review_start;
            RAISE;
    END close_review;

    FUNCTION get_facility_display_name(
        p_facility_id IN facility.facility_id%TYPE
    ) RETURN VARCHAR2 IS
        v_name facility.facility_name%TYPE;
    BEGIN
        SELECT NVL(facility_name, 'Name missing')
          INTO v_name
          FROM facility
         WHERE facility_id = p_facility_id;
        RETURN v_name;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20521, 'The selected facility does not exist.');
    END get_facility_display_name;

    FUNCTION get_open_review_count(
        p_facility_id IN facility.facility_id%TYPE DEFAULT NULL
    ) RETURN NUMBER IS
        v_count PLS_INTEGER;
    BEGIN
        SELECT COUNT(*)
          INTO v_count
          FROM listing_review
         WHERE review_status = 'OPEN'
           AND (p_facility_id IS NULL OR facility_id = p_facility_id);
        RETURN v_count;
    END get_open_review_count;

    PROCEDURE print_open_reviews(
        p_max_rows IN PLS_INTEGER DEFAULT 10
    ) IS
        CURSOR c_open_reviews(p_limit PLS_INTEGER) IS
            SELECT review_id, facility_name, reason_code, opened_at
              FROM (
                  SELECT review.review_id,
                         NVL(facility.facility_name, 'Name missing') AS facility_name,
                         reason.reason_code,
                         review.opened_at
                    FROM listing_review review
                    JOIN facility
                      ON facility.facility_id = review.facility_id
                    JOIN review_reason reason
                      ON reason.review_reason_id = review.review_reason_id
                   WHERE review.review_status = 'OPEN'
                   ORDER BY review.opened_at, review.review_id
              )
             WHERE ROWNUM <= p_limit;
    BEGIN
        IF p_max_rows IS NULL OR p_max_rows NOT BETWEEN 1 AND 100 THEN
            RAISE_APPLICATION_ERROR(-20522, 'Cursor output limit must be from 1 to 100.');
        END IF;

        FOR review_row IN c_open_reviews(p_max_rows) LOOP
            DBMS_OUTPUT.PUT_LINE(
                'Review ' || review_row.review_id ||
                ' | ' || review_row.facility_name ||
                ' | ' || review_row.reason_code ||
                ' | ' || TO_CHAR(review_row.opened_at, 'YYYY-MM-DD HH24:MI')
            );
        END LOOP;
    END print_open_reviews;

    PROCEDURE sync_missing_data_reviews(
        p_created_count OUT PLS_INTEGER
    ) IS
        TYPE number_list IS TABLE OF NUMBER INDEX BY PLS_INTEGER;
        TYPE note_list IS TABLE OF listing_review.review_note%TYPE INDEX BY PLS_INTEGER;
        v_facility_ids number_list;
        v_reason_ids   number_list;
        v_notes        note_list;
    BEGIN
        SAVEPOINT sync_reviews_start;
        p_created_count := 0;

        SELECT facility_id, review_reason_id, review_note
          BULK COLLECT INTO v_facility_ids, v_reason_ids, v_notes
          FROM (
              SELECT facility.facility_id,
                     reason.review_reason_id,
                     'Facility name is missing and requires verification.' AS review_note
                FROM facility
                JOIN review_reason reason
                  ON reason.reason_code = 'MISSING_NAME'
                 AND reason.is_active = 'Y'
                 AND reason.automatic_candidate = 'Y'
               WHERE facility.facility_name IS NULL
                 AND NOT EXISTS (
                     SELECT 1
                       FROM listing_review existing_review
                      WHERE existing_review.facility_id = facility.facility_id
                        AND existing_review.review_reason_id = reason.review_reason_id
                 )
              UNION ALL
              SELECT facility.facility_id,
                     reason.review_reason_id,
                     'Facility coordinates are missing and require verification.'
                FROM facility
                JOIN review_reason reason
                  ON reason.reason_code = 'MISSING_COORDINATES'
                 AND reason.is_active = 'Y'
                 AND reason.automatic_candidate = 'Y'
               WHERE facility.longitude IS NULL
                 AND facility.latitude IS NULL
                 AND NOT EXISTS (
                     SELECT 1
                       FROM listing_review existing_review
                      WHERE existing_review.facility_id = facility.facility_id
                        AND existing_review.review_reason_id = reason.review_reason_id
                 )
          );

        p_created_count := v_facility_ids.COUNT;
        IF p_created_count > 0 THEN
            FORALL item_index IN 1 .. v_facility_ids.COUNT
                INSERT INTO listing_review (
                    review_id,
                    facility_id,
                    review_reason_id,
                    review_status,
                    review_note,
                    opened_by,
                    opened_at
                ) VALUES (
                    seq_listing_review.NEXTVAL,
                    v_facility_ids(item_index),
                    v_reason_ids(item_index),
                    'OPEN',
                    v_notes(item_index),
                    SYS_CONTEXT('USERENV', 'SESSION_USER'),
                    SYSTIMESTAMP
                );

            write_allowed_audit(
                p_action_name => 'SYNC_REVIEWS',
                p_object_name => 'LISTING_REVIEW',
                p_record_key  => 'BATCH',
                p_reason_text => 'Missing-data review candidates synchronized in bulk.',
                p_new_values  => TO_CLOB('created_count=' || p_created_count)
            );
        END IF;
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            ROLLBACK TO sync_reviews_start;
            RAISE_APPLICATION_ERROR(-20523, 'A concurrent review prevented the bulk synchronization.');
        WHEN OTHERS THEN
            ROLLBACK TO sync_reviews_start;
            RAISE;
    END sync_missing_data_reviews;
END pkg_facility_directory;
/

SHOW ERRORS PACKAGE BODY pkg_facility_directory

GRANT EXECUTE ON pkg_facility_directory TO rhff_editor_role;

PROMPT PKG_FACILITY_DIRECTORY body created and granted to RHFF_EDITOR_ROLE.
