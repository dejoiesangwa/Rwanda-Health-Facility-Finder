-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Verify append-only audit history and compound holiday auditing.
-- Connect as: RHFF_OWNER after the denied-audit test.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_audit_id audit_log.audit_id%TYPE;
BEGIN
    SELECT MAX(audit_id)
      INTO v_audit_id
      FROM audit_log
     WHERE outcome = 'DENIED';
    IF v_audit_id IS NULL THEN
        RAISE_APPLICATION_ERROR(-20820, 'No denied audit row is available for trigger testing.');
    END IF;

    BEGIN
        UPDATE audit_log
           SET reason_text = 'Tampering must fail'
         WHERE audit_id = v_audit_id;
        RAISE_APPLICATION_ERROR(-20821, 'An audit row was updated.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE <> -20710 THEN
                RAISE;
            END IF;
    END;

    BEGIN
        DELETE FROM audit_log WHERE audit_id = v_audit_id;
        RAISE_APPLICATION_ERROR(-20822, 'An audit row was deleted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE <> -20710 THEN
                RAISE;
            END IF;
    END;

    DBMS_OUTPUT.PUT_LINE('Simple append-only audit trigger passed.');
END;
/

DECLARE
    v_first_id  holiday.holiday_id%TYPE;
    v_second_id holiday.holiday_id%TYPE;
    v_count     PLS_INTEGER;
BEGIN
    SAVEPOINT phase7_compound_trigger_test;
    v_first_id := seq_holiday.NEXTVAL;
    v_second_id := seq_holiday.NEXTVAL;

    INSERT ALL
        INTO holiday (holiday_id, holiday_date, holiday_name, is_active)
        VALUES (v_first_id, DATE '2099-02-01', 'Phase 7 Trigger Test A', 'Y')
        INTO holiday (holiday_id, holiday_date, holiday_name, is_active)
        VALUES (v_second_id, DATE '2099-02-02', 'Phase 7 Trigger Test B', 'Y')
    SELECT 1 FROM dual;

    SELECT COUNT(*) INTO v_count
      FROM audit_log
     WHERE action_name = 'HOLIDAY_INSERT'
       AND record_key IN (TO_CHAR(v_first_id), TO_CHAR(v_second_id))
       AND outcome = 'ALLOWED';
    IF v_count <> 2 THEN
        RAISE_APPLICATION_ERROR(-20823, 'Compound trigger did not audit both holiday rows.');
    END IF;

    ROLLBACK TO phase7_compound_trigger_test;

    SELECT COUNT(*) INTO v_count
      FROM audit_log
     WHERE action_name = 'HOLIDAY_INSERT'
       AND record_key IN (TO_CHAR(v_first_id), TO_CHAR(v_second_id));
    IF v_count <> 0 THEN
        RAISE_APPLICATION_ERROR(-20824, 'Transactional holiday audit rows survived rollback.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Compound holiday-audit trigger passed and was rolled back.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO phase7_compound_trigger_test;
        RAISE;
END;
/
