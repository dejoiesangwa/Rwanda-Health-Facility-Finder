-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Verify the staging table, sequence and processing columns.
-- Connect as: RHFF_OWNER to the project PDB.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_count PLS_INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_count
      FROM user_tables
     WHERE table_name = 'STG_FACILITY_IMPORT'
       AND tablespace_name = 'RHFF_DATA';
    IF v_count <> 1 THEN
        RAISE_APPLICATION_ERROR(-20120, 'Staging table is missing or in the wrong tablespace.');
    END IF;

    SELECT COUNT(*) INTO v_count
      FROM user_tab_columns
     WHERE table_name = 'STG_FACILITY_IMPORT';
    IF v_count <> 21 THEN
        RAISE_APPLICATION_ERROR(-20121, 'Staging column count must be 21.');
    END IF;

    SELECT COUNT(*) INTO v_count
      FROM user_sequences
     WHERE sequence_name = 'SEQ_STG_FACILITY_IMPORT';
    IF v_count <> 1 THEN
        RAISE_APPLICATION_ERROR(-20122, 'Staging sequence is missing.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Staging verification passed.');
END;
/
