-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- DESTRUCTIVE: Remove Phase 5 views, staging and application schema objects.
-- Connect as: RHFF_OWNER to the project PDB.
-- Phase 4 users, roles and tablespaces are deliberately preserved.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

ACCEPT p_cleanup_confirmation CHAR PROMPT 'Type DROP_RHFF_PHASE5 to continue: '

DECLARE
    v_confirmation VARCHAR2(40) := q'~&p_cleanup_confirmation~';
    v_count        PLS_INTEGER;

    PROCEDURE drop_view_if_present(p_view_name IN VARCHAR2) IS
    BEGIN
        SELECT COUNT(*) INTO v_count FROM user_views WHERE view_name = p_view_name;
        IF v_count = 1 THEN
            EXECUTE IMMEDIATE 'DROP VIEW ' || DBMS_ASSERT.SIMPLE_SQL_NAME(p_view_name);
        END IF;
    END drop_view_if_present;

    PROCEDURE drop_table_if_present(p_table_name IN VARCHAR2) IS
    BEGIN
        SELECT COUNT(*) INTO v_count FROM user_tables WHERE table_name = p_table_name;
        IF v_count = 1 THEN
            EXECUTE IMMEDIATE
                'DROP TABLE ' || DBMS_ASSERT.SIMPLE_SQL_NAME(p_table_name) ||
                ' CASCADE CONSTRAINTS PURGE';
        END IF;
    END drop_table_if_present;

    PROCEDURE drop_sequence_if_present(p_sequence_name IN VARCHAR2) IS
    BEGIN
        SELECT COUNT(*)
          INTO v_count
          FROM user_sequences
         WHERE sequence_name = p_sequence_name;
        IF v_count = 1 THEN
            EXECUTE IMMEDIATE
                'DROP SEQUENCE ' || DBMS_ASSERT.SIMPLE_SQL_NAME(p_sequence_name);
        END IF;
    END drop_sequence_if_present;
BEGIN
    IF SYS_CONTEXT('USERENV', 'SESSION_USER') <> 'RHFF_OWNER' THEN
        RAISE_APPLICATION_ERROR(-20290, 'Run Phase 5 cleanup as RHFF_OWNER.');
    END IF;

    IF v_confirmation <> 'DROP_RHFF_PHASE5' THEN
        RAISE_APPLICATION_ERROR(-20291, 'Cleanup cancelled: confirmation text did not match.');
    END IF;

    drop_view_if_present('VW_LOAD_RECONCILIATION');
    drop_view_if_present('VW_FACILITY_TYPE_SUMMARY');
    drop_view_if_present('VW_REVIEW_QUEUE');
    drop_view_if_present('VW_FACILITY_DIRECTORY');

    drop_table_if_present('STG_FACILITY_IMPORT');
    drop_table_if_present('LISTING_REVIEW');
    drop_table_if_present('AUDIT_LOG');
    drop_table_if_present('HOLIDAY');
    drop_table_if_present('FACILITY');
    drop_table_if_present('REVIEW_REASON');
    drop_table_if_present('DISTRICT');
    drop_table_if_present('FACILITY_TYPE');
    drop_table_if_present('PROVINCE');

    drop_sequence_if_present('SEQ_STG_FACILITY_IMPORT');
    drop_sequence_if_present('SEQ_LISTING_REVIEW');
    drop_sequence_if_present('SEQ_AUDIT_LOG');
    drop_sequence_if_present('SEQ_HOLIDAY');
    drop_sequence_if_present('SEQ_FACILITY');
    drop_sequence_if_present('SEQ_REVIEW_REASON');
    drop_sequence_if_present('SEQ_FACILITY_TYPE');
    drop_sequence_if_present('SEQ_DISTRICT');
    drop_sequence_if_present('SEQ_PROVINCE');

    DBMS_OUTPUT.PUT_LINE('Phase 5 schema objects removed; Phase 4 environment preserved.');
END;
/

UNDEFINE p_cleanup_confirmation
