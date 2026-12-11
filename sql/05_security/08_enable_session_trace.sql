-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Enable a short, bind-safe trace for the current demonstration session.
-- Connect as: RHFF_OWNER or RHFF_APP only for the controlled trace run.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

ALTER SESSION SET tracefile_identifier = 'RHFF_PHASE7';

BEGIN
    DBMS_SESSION.SESSION_TRACE_ENABLE(
        waits => TRUE,
        binds => FALSE,
        plan_stat => 'ALL_EXECUTIONS'
    );
    DBMS_OUTPUT.PUT_LINE('Session trace enabled without bind capture.');
END;
/
