-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Assert the approved eight-table schema, sequences and indexes.
-- Connect as: RHFF_OWNER to the project PDB.

SET ECHO OFF
SET FEEDBACK ON
SET HEADING ON
SET LINESIZE 180
SET PAGESIZE 100
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_count PLS_INTEGER;

    PROCEDURE assert_count(
        p_actual   IN PLS_INTEGER,
        p_expected IN PLS_INTEGER,
        p_message  IN VARCHAR2
    ) IS
    BEGIN
        IF p_actual <> p_expected THEN
            RAISE_APPLICATION_ERROR(
                -20110,
                p_message || ' Expected ' || p_expected || ', found ' || p_actual || '.'
            );
        END IF;
    END assert_count;
BEGIN
    SELECT COUNT(*)
      INTO v_count
      FROM user_tables
     WHERE table_name IN (
         'PROVINCE', 'DISTRICT', 'FACILITY_TYPE', 'FACILITY',
         'REVIEW_REASON', 'LISTING_REVIEW', 'HOLIDAY', 'AUDIT_LOG'
     );
    assert_count(v_count, 8, 'Application table count is incorrect.');

    SELECT COUNT(*)
      INTO v_count
      FROM user_tables
     WHERE table_name IN (
         'PROVINCE', 'DISTRICT', 'FACILITY_TYPE', 'FACILITY',
         'REVIEW_REASON', 'LISTING_REVIEW', 'HOLIDAY', 'AUDIT_LOG'
     )
       AND tablespace_name = 'RHFF_DATA';
    assert_count(v_count, 8, 'An application table is outside RHFF_DATA.');

    SELECT COUNT(*)
      INTO v_count
      FROM user_sequences
     WHERE sequence_name IN (
         'SEQ_PROVINCE', 'SEQ_DISTRICT', 'SEQ_FACILITY_TYPE', 'SEQ_FACILITY',
         'SEQ_REVIEW_REASON', 'SEQ_LISTING_REVIEW', 'SEQ_HOLIDAY', 'SEQ_AUDIT_LOG'
     );
    assert_count(v_count, 8, 'Application sequence count is incorrect.');

    SELECT COUNT(*)
      INTO v_count
      FROM user_constraints
     WHERE table_name IN (
         'PROVINCE', 'DISTRICT', 'FACILITY_TYPE', 'FACILITY',
         'REVIEW_REASON', 'LISTING_REVIEW', 'HOLIDAY', 'AUDIT_LOG'
     )
       AND status <> 'ENABLED';
    assert_count(v_count, 0, 'A schema constraint is disabled.');

    SELECT COUNT(*)
      INTO v_count
      FROM user_constraints
     WHERE constraint_name = 'FK_FACILITY_DISTRICT'
       AND delete_rule = 'SET NULL';
    assert_count(v_count, 1, 'District-to-facility delete rule is incorrect.');

    SELECT COUNT(*)
      INTO v_count
      FROM user_constraints
     WHERE constraint_name = 'FK_REVIEW_FACILITY'
       AND delete_rule = 'CASCADE';
    assert_count(v_count, 1, 'Facility-to-review delete rule is incorrect.');

    SELECT COUNT(*)
      INTO v_count
      FROM user_indexes
     WHERE index_name = 'UQ_LISTING_REVIEW_OPEN'
       AND uniqueness = 'UNIQUE'
       AND status = 'VALID';
    assert_count(v_count, 1, 'Open-review uniqueness index is missing or invalid.');

    SELECT COUNT(*)
      INTO v_count
      FROM user_indexes
     WHERE status <> 'VALID';
    assert_count(v_count, 0, 'A schema index is invalid.');

    DBMS_OUTPUT.PUT_LINE('Schema verification passed.');
END;
/

COLUMN table_name FORMAT A24
COLUMN tablespace_name FORMAT A20
COLUMN num_rows FORMAT 999999

SELECT table_name, tablespace_name, num_rows
  FROM user_tables
 WHERE table_name IN (
     'PROVINCE', 'DISTRICT', 'FACILITY_TYPE', 'FACILITY',
     'REVIEW_REASON', 'LISTING_REVIEW', 'HOLIDAY', 'AUDIT_LOG'
 )
 ORDER BY table_name;
