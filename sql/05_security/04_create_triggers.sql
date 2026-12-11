-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Protect audit history and audit holiday configuration with triggers.
-- Connect as: RHFF_OWNER after PKG_RHFF_SECURITY exists.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE TRIGGER trg_audit_log_immutable
    BEFORE UPDATE OR DELETE ON audit_log
    FOR EACH ROW
BEGIN
    RAISE_APPLICATION_ERROR(
        -20710,
        'AUDIT_LOG is append-only; existing audit rows cannot be updated or deleted.'
    );
END trg_audit_log_immutable;
/

SHOW ERRORS TRIGGER trg_audit_log_immutable

CREATE OR REPLACE TRIGGER trg_holiday_audit
    FOR INSERT OR UPDATE OR DELETE ON holiday
    COMPOUND TRIGGER

    TYPE action_list IS TABLE OF VARCHAR2(30) INDEX BY PLS_INTEGER;
    TYPE key_list IS TABLE OF VARCHAR2(100) INDEX BY PLS_INTEGER;
    TYPE value_list IS TABLE OF VARCHAR2(1000) INDEX BY PLS_INTEGER;

    g_actions    action_list;
    g_record_keys key_list;
    g_old_values value_list;
    g_new_values value_list;
    g_count       PLS_INTEGER := 0;

    BEFORE EACH ROW IS
    BEGIN
        g_count := g_count + 1;

        IF INSERTING THEN
            g_actions(g_count) := 'HOLIDAY_INSERT';
            g_record_keys(g_count) := TO_CHAR(:NEW.holiday_id);
            g_old_values(g_count) := NULL;
            g_new_values(g_count) :=
                'date=' || TO_CHAR(:NEW.holiday_date, 'YYYY-MM-DD') ||
                ';name=' || :NEW.holiday_name ||
                ';active=' || :NEW.is_active;
        ELSIF UPDATING THEN
            g_actions(g_count) := 'HOLIDAY_UPDATE';
            g_record_keys(g_count) := TO_CHAR(:NEW.holiday_id);
            g_old_values(g_count) :=
                'date=' || TO_CHAR(:OLD.holiday_date, 'YYYY-MM-DD') ||
                ';name=' || :OLD.holiday_name ||
                ';active=' || :OLD.is_active;
            g_new_values(g_count) :=
                'date=' || TO_CHAR(:NEW.holiday_date, 'YYYY-MM-DD') ||
                ';name=' || :NEW.holiday_name ||
                ';active=' || :NEW.is_active;
        ELSE
            g_actions(g_count) := 'HOLIDAY_DELETE';
            g_record_keys(g_count) := TO_CHAR(:OLD.holiday_id);
            g_old_values(g_count) :=
                'date=' || TO_CHAR(:OLD.holiday_date, 'YYYY-MM-DD') ||
                ';name=' || :OLD.holiday_name ||
                ';active=' || :OLD.is_active;
            g_new_values(g_count) := NULL;
        END IF;
    END BEFORE EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        IF g_count > 0 THEN
            FORALL item_index IN 1 .. g_count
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
                    g_actions(item_index),
                    'HOLIDAY',
                    g_record_keys(item_index),
                    'ALLOWED',
                    'Holiday configuration changed by the schema owner.',
                    g_old_values(item_index),
                    g_new_values(item_index)
                );
        END IF;
    END AFTER STATEMENT;
END trg_holiday_audit;
/

SHOW ERRORS TRIGGER trg_holiday_audit

PROMPT Simple immutable-audit trigger and compound holiday-audit trigger created.
