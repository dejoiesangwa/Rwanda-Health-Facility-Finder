-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Implement Rwanda-time editing policy and autonomous denied auditing.
-- Connect as: RHFF_OWNER after Phase 6 installation.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE PACKAGE pkg_rhff_security AUTHID DEFINER AS
    FUNCTION is_editing_allowed(
        p_at IN TIMESTAMP WITH TIME ZONE DEFAULT NULL
    ) RETURN CHAR;

    FUNCTION get_restriction_reason(
        p_at IN TIMESTAMP WITH TIME ZONE DEFAULT NULL
    ) RETURN VARCHAR2;

    PROCEDURE assert_editing_allowed(
        p_action_name IN audit_log.action_name%TYPE,
        p_object_name IN audit_log.object_name%TYPE,
        p_record_key  IN audit_log.record_key%TYPE
    );

    PROCEDURE log_denied_attempt(
        p_action_name     IN audit_log.action_name%TYPE,
        p_object_name     IN audit_log.object_name%TYPE,
        p_record_key      IN audit_log.record_key%TYPE,
        p_error_code      IN NUMBER,
        p_reason_text     IN VARCHAR2,
        p_attempted_values IN CLOB DEFAULT NULL
    );

    PROCEDURE set_test_clock(
        p_at IN TIMESTAMP WITH TIME ZONE
    );

    PROCEDURE clear_test_clock;
END pkg_rhff_security;
/

SHOW ERRORS PACKAGE pkg_rhff_security

CREATE OR REPLACE PACKAGE BODY pkg_rhff_security AS
    g_test_timestamp TIMESTAMP WITH TIME ZONE;

    FUNCTION to_rwanda_time(
        p_value IN TIMESTAMP WITH TIME ZONE
    ) RETURN TIMESTAMP WITH TIME ZONE IS
        v_result TIMESTAMP WITH TIME ZONE;
    BEGIN
        SELECT p_value AT TIME ZONE 'Africa/Kigali'
          INTO v_result
          FROM dual;
        RETURN v_result;
    END to_rwanda_time;

    FUNCTION effective_timestamp(
        p_at IN TIMESTAMP WITH TIME ZONE
    ) RETURN TIMESTAMP WITH TIME ZONE IS
    BEGIN
        IF p_at IS NOT NULL THEN
            RETURN to_rwanda_time(p_at);
        END IF;
        IF g_test_timestamp IS NOT NULL
           AND SYS_CONTEXT('USERENV', 'SESSION_USER') = 'RHFF_OWNER' THEN
            RETURN to_rwanda_time(g_test_timestamp);
        END IF;
        RETURN to_rwanda_time(SYSTIMESTAMP);
    END effective_timestamp;

    FUNCTION get_restriction_reason(
        p_at IN TIMESTAMP WITH TIME ZONE DEFAULT NULL
    ) RETURN VARCHAR2 IS
        v_local_time   TIMESTAMP WITH TIME ZONE;
        v_local_date   DATE;
        v_day_name     VARCHAR2(3);
        v_hour_minute  PLS_INTEGER;
        v_holiday_name holiday.holiday_name%TYPE;
    BEGIN
        v_local_time := effective_timestamp(p_at);
        v_local_date := TRUNC(CAST(v_local_time AS DATE));

        BEGIN
            SELECT holiday_name
              INTO v_holiday_name
              FROM holiday
             WHERE holiday_date = v_local_date
               AND is_active = 'Y';
            RETURN 'Editing is disabled for public holiday: ' || v_holiday_name || '.';
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                NULL;
        END;

        v_day_name := TO_CHAR(
            v_local_time,
            'DY',
            'NLS_DATE_LANGUAGE=ENGLISH'
        );
        IF v_day_name NOT IN ('MON', 'TUE', 'WED', 'THU', 'FRI') THEN
            RETURN 'Editing is allowed only Monday to Friday.';
        END IF;

        v_hour_minute := TO_NUMBER(TO_CHAR(v_local_time, 'HH24MI'));
        IF v_hour_minute < 800 OR v_hour_minute >= 1700 THEN
            RETURN 'Editing is allowed only from 08:00 to 17:00 Africa/Kigali time.';
        END IF;

        RETURN NULL;
    END get_restriction_reason;

    FUNCTION is_editing_allowed(
        p_at IN TIMESTAMP WITH TIME ZONE DEFAULT NULL
    ) RETURN CHAR IS
    BEGIN
        IF get_restriction_reason(p_at) IS NULL THEN
            RETURN 'Y';
        END IF;
        RETURN 'N';
    END is_editing_allowed;

    PROCEDURE assert_editing_allowed(
        p_action_name IN audit_log.action_name%TYPE,
        p_object_name IN audit_log.object_name%TYPE,
        p_record_key  IN audit_log.record_key%TYPE
    ) IS
        v_reason VARCHAR2(500);
    BEGIN
        v_reason := get_restriction_reason();
        IF v_reason IS NOT NULL THEN
            RAISE_APPLICATION_ERROR(
                -20701,
                SUBSTR(
                    v_reason || ' Action=' || p_action_name ||
                    ', object=' || p_object_name ||
                    ', key=' || NVL(p_record_key, '<NULL>') || '.',
                    1,
                    500
                )
            );
        END IF;
    END assert_editing_allowed;

    PROCEDURE log_denied_attempt(
        p_action_name      IN audit_log.action_name%TYPE,
        p_object_name      IN audit_log.object_name%TYPE,
        p_record_key       IN audit_log.record_key%TYPE,
        p_error_code       IN NUMBER,
        p_reason_text      IN VARCHAR2,
        p_attempted_values IN CLOB DEFAULT NULL
    ) IS
        PRAGMA AUTONOMOUS_TRANSACTION;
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
            SUBSTR(UPPER(TRIM(p_action_name)), 1, 30),
            SUBSTR(UPPER(TRIM(p_object_name)), 1, 30),
            SUBSTR(p_record_key, 1, 100),
            'DENIED',
            SUBSTR(
                'Error ' || NVL(TO_CHAR(p_error_code), '<NULL>') || ': ' ||
                NVL(p_reason_text, 'No reason supplied.'),
                1,
                500
            ),
            NULL,
            p_attempted_values
        );
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END log_denied_attempt;

    PROCEDURE set_test_clock(
        p_at IN TIMESTAMP WITH TIME ZONE
    ) IS
    BEGIN
        IF SYS_CONTEXT('USERENV', 'SESSION_USER') <> 'RHFF_OWNER' THEN
            RAISE_APPLICATION_ERROR(-20702, 'Only RHFF_OWNER may set the session test clock.');
        END IF;
        IF p_at IS NULL THEN
            RAISE_APPLICATION_ERROR(-20703, 'The test timestamp cannot be null.');
        END IF;
        g_test_timestamp := p_at;
    END set_test_clock;

    PROCEDURE clear_test_clock IS
    BEGIN
        IF SYS_CONTEXT('USERENV', 'SESSION_USER') <> 'RHFF_OWNER' THEN
            RAISE_APPLICATION_ERROR(-20702, 'Only RHFF_OWNER may clear the session test clock.');
        END IF;
        g_test_timestamp := NULL;
    END clear_test_clock;
END pkg_rhff_security;
/

SHOW ERRORS PACKAGE BODY pkg_rhff_security

PROMPT PKG_RHFF_SECURITY created; no application role receives direct execution.
