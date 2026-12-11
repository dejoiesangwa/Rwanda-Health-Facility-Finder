-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Disable trace immediately after the controlled demonstration.
-- Connect as: The same user/session that enabled trace.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

BEGIN
    DBMS_SESSION.SESSION_TRACE_DISABLE;
    DBMS_OUTPUT.PUT_LINE('Session trace disabled.');
END;
/
