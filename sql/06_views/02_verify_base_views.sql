-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Verify Phase 5 view validity and read-role grants.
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
      FROM user_views
     WHERE view_name IN (
         'VW_FACILITY_DIRECTORY',
         'VW_REVIEW_QUEUE',
         'VW_FACILITY_TYPE_SUMMARY',
         'VW_LOAD_RECONCILIATION'
     );
    IF v_count <> 4 THEN
        RAISE_APPLICATION_ERROR(-20230, 'Expected four Phase 5 views.');
    END IF;

    SELECT COUNT(*) INTO v_count
      FROM user_objects
     WHERE object_name IN (
         'VW_FACILITY_DIRECTORY',
         'VW_REVIEW_QUEUE',
         'VW_FACILITY_TYPE_SUMMARY',
         'VW_LOAD_RECONCILIATION'
     )
       AND status <> 'VALID';
    IF v_count <> 0 THEN
        RAISE_APPLICATION_ERROR(-20231, 'A Phase 5 view is invalid.');
    END IF;

    SELECT COUNT(*) INTO v_count
      FROM user_tab_privs_made
     WHERE grantee = 'RHFF_READ_ROLE'
       AND privilege = 'SELECT'
       AND table_name IN (
           'VW_FACILITY_DIRECTORY',
           'VW_REVIEW_QUEUE',
           'VW_FACILITY_TYPE_SUMMARY',
           'VW_LOAD_RECONCILIATION'
       );
    IF v_count <> 4 THEN
        RAISE_APPLICATION_ERROR(-20232, 'RHFF_READ_ROLE view grants are incomplete.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Base view verification passed.');
END;
/
