-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Confirm RHFF_APP can execute the package and read its analytic view.
-- Connect as: RHFF_APP after Phase 6 installation.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_count NUMBER;
BEGIN
    v_count := rhff_owner.pkg_facility_directory.get_open_review_count;
    IF v_count < 0 THEN
        RAISE_APPLICATION_ERROR(-20650, 'Open-review function returned an invalid count.');
    END IF;

    SELECT COUNT(*) INTO v_count
      FROM rhff_owner.vw_facility_analytics;
    IF v_count <> 600 THEN
        RAISE_APPLICATION_ERROR(-20651, 'Application analytic-view count is not 600.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('RHFF_APP package execution and analytic-view access passed.');
END;
/
