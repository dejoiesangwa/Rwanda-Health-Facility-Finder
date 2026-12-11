-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Test allowed hours, weekends and active-holiday restrictions.
-- Connect as: RHFF_OWNER after Phase 7 installation.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_allowed CHAR(1);
    v_reason  VARCHAR2(500);
    v_holiday_id holiday.holiday_id%TYPE;
BEGIN
    SAVEPOINT phase7_holiday_rule_test;

    v_allowed := pkg_rhff_security.is_editing_allowed(
        TO_TIMESTAMP_TZ(
            '2026-12-07 10:00:00 Africa/Kigali',
            'YYYY-MM-DD HH24:MI:SS TZR'
        )
    );
    IF v_allowed <> 'Y' THEN
        RAISE_APPLICATION_ERROR(-20800, 'A Monday at 10:00 was not allowed.');
    END IF;

    v_allowed := pkg_rhff_security.is_editing_allowed(
        TO_TIMESTAMP_TZ(
            '2026-12-06 10:00:00 Africa/Kigali',
            'YYYY-MM-DD HH24:MI:SS TZR'
        )
    );
    IF v_allowed <> 'N' THEN
        RAISE_APPLICATION_ERROR(-20801, 'A Sunday was not denied.');
    END IF;

    v_reason := pkg_rhff_security.get_restriction_reason(
        TO_TIMESTAMP_TZ(
            '2026-12-07 07:59:00 Africa/Kigali',
            'YYYY-MM-DD HH24:MI:SS TZR'
        )
    );
    IF v_reason NOT LIKE '%08:00 to 17:00%' THEN
        RAISE_APPLICATION_ERROR(-20802, 'The early-hour restriction reason is incorrect.');
    END IF;

    v_holiday_id := seq_holiday.NEXTVAL;
    INSERT INTO holiday (
        holiday_id, holiday_date, holiday_name, is_active
    ) VALUES (
        v_holiday_id, DATE '2099-01-05', 'Phase 7 Rollback Test Holiday', 'Y'
    );

    v_reason := pkg_rhff_security.get_restriction_reason(
        TO_TIMESTAMP_TZ(
            '2099-01-05 10:00:00 Africa/Kigali',
            'YYYY-MM-DD HH24:MI:SS TZR'
        )
    );
    IF v_reason NOT LIKE '%Phase 7 Rollback Test Holiday%' THEN
        RAISE_APPLICATION_ERROR(-20803, 'The active-holiday restriction was not applied.');
    END IF;
    ROLLBACK TO phase7_holiday_rule_test;

    pkg_rhff_security.set_test_clock(
        TO_TIMESTAMP_TZ(
            '2026-12-07 10:00:00 Africa/Kigali',
            'YYYY-MM-DD HH24:MI:SS TZR'
        )
    );
    pkg_rhff_security.assert_editing_allowed(
        'TEST_ALLOWED', 'SECURITY_TEST', 'ALLOWED_CLOCK'
    );
    pkg_rhff_security.clear_test_clock;

    DBMS_OUTPUT.PUT_LINE('Weekday, hour and active-holiday security rules passed.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO phase7_holiday_rule_test;
        pkg_rhff_security.clear_test_clock;
        RAISE;
END;
/
