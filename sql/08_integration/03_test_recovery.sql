-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Prove a failed demonstration can be returned to its clean baseline.
-- Connect as: RHFF_OWNER after the integrated state verification passes.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_facilities_before PLS_INTEGER;
    v_reviews_before    PLS_INTEGER;
    v_audit_before      PLS_INTEGER;
    v_holiday_id        holiday.holiday_id%TYPE;
    v_count             PLS_INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_facilities_before FROM facility;
    SELECT COUNT(*) INTO v_reviews_before FROM listing_review;
    SELECT COUNT(*) INTO v_audit_before FROM audit_log;

    SAVEPOINT phase9_recovery_test;
    v_holiday_id := seq_holiday.NEXTVAL;
    INSERT INTO holiday (
        holiday_id, holiday_date, holiday_name, is_active
    ) VALUES (
        v_holiday_id, DATE '2098-02-03', 'Phase 9 rollback-only holiday', 'Y'
    );

    SELECT COUNT(*) INTO v_count
      FROM audit_log
     WHERE object_name = 'HOLIDAY'
       AND record_key = TO_CHAR(v_holiday_id)
       AND action_name = 'HOLIDAY_INSERT';
    IF v_count <> 1 THEN
        RAISE_APPLICATION_ERROR(-20920, 'Compound trigger did not audit the recovery test.');
    END IF;

    ROLLBACK TO phase9_recovery_test;

    SELECT COUNT(*) INTO v_count FROM holiday WHERE holiday_id = v_holiday_id;
    IF v_count <> 0 THEN
        RAISE_APPLICATION_ERROR(-20921, 'Rollback left the test holiday behind.');
    END IF;
    SELECT COUNT(*) INTO v_count FROM facility;
    IF v_count <> v_facilities_before OR v_count <> 600 THEN
        RAISE_APPLICATION_ERROR(-20922, 'Recovery changed the 600-facility baseline.');
    END IF;
    SELECT COUNT(*) INTO v_count FROM listing_review;
    IF v_count <> v_reviews_before THEN
        RAISE_APPLICATION_ERROR(-20923, 'Recovery changed review history.');
    END IF;
    SELECT COUNT(*) INTO v_count FROM audit_log;
    IF v_count <> v_audit_before THEN
        RAISE_APPLICATION_ERROR(-20924, 'Transactional trigger audit survived rollback.');
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'Recovery passed: savepoint rollback restored facilities, reviews, holiday and audit state.'
    );
END;
/
