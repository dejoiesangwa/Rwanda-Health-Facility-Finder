-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Record a reproducible plan for the indexed facility-name search.
-- Connect as: RHFF_OWNER. This script changes no application data.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
SET PAGESIZE 100
SET LINESIZE 180
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_count PLS_INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_count
      FROM user_indexes
     WHERE index_name = 'IDX_FACILITY_NAME_UPPER'
       AND status = 'VALID';
    IF v_count <> 1 THEN
        RAISE_APPLICATION_ERROR(-20930, 'The facility-name search index is unavailable.');
    END IF;
END;
/

DELETE FROM plan_table WHERE statement_id = 'RHFF_PHASE9_NAME';

EXPLAIN PLAN SET STATEMENT_ID = 'RHFF_PHASE9_NAME' FOR
SELECT /*+ INDEX(facility idx_facility_name_upper) */
       facility_id,
       facility_name
  FROM facility
 WHERE UPPER(facility_name) LIKE 'K%'
 ORDER BY UPPER(facility_name);

SELECT plan_table_output
  FROM TABLE(
      DBMS_XPLAN.DISPLAY(
          'PLAN_TABLE',
          'RHFF_PHASE9_NAME',
          'BASIC +PREDICATE +ALIAS'
      )
  );

ROLLBACK;
PROMPT Performance-plan evidence displayed; PLAN_TABLE cleanup rolled back.
