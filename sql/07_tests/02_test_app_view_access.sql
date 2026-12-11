-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Confirm RHFF_APP can query approved views but not owner tables.
-- Connect as: RHFF_APP to the project PDB.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_count PLS_INTEGER;
BEGIN
    EXECUTE IMMEDIATE
        'SELECT COUNT(*) FROM RHFF_OWNER.VW_FACILITY_DIRECTORY'
        INTO v_count;
    IF v_count <> 600 THEN
        RAISE_APPLICATION_ERROR(-20310, 'Application directory view count is incorrect.');
    END IF;

    BEGIN
        EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM RHFF_OWNER.FACILITY' INTO v_count;
        RAISE_APPLICATION_ERROR(-20311, 'RHFF_APP unexpectedly queried the core table.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE NOT IN (-942, -1031) THEN
                RAISE;
            END IF;
    END;

    DBMS_OUTPUT.PUT_LINE('RHFF_APP view access and table denial tests passed.');
END;
/
