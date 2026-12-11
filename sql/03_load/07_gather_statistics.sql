-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Gather optimizer statistics after the 600-row load.
-- Connect as: RHFF_OWNER to the project PDB.

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

BEGIN
    FOR table_record IN (
        SELECT table_name
          FROM user_tables
         WHERE table_name IN (
             'PROVINCE', 'DISTRICT', 'FACILITY_TYPE', 'FACILITY',
             'REVIEW_REASON', 'LISTING_REVIEW', 'HOLIDAY', 'AUDIT_LOG',
             'STG_FACILITY_IMPORT'
         )
    ) LOOP
        DBMS_STATS.GATHER_TABLE_STATS(
            ownname => USER,
            tabname => table_record.table_name,
            cascade => TRUE
        );
    END LOOP;
END;
/

PROMPT Optimizer statistics gathered.
