-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Make the secure facade the application's only modifying API.
-- Connect as: RHFF_OWNER after all Phase 7 code objects exist.

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_count PLS_INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_count
      FROM user_tab_privs_made
     WHERE table_name = 'PKG_FACILITY_DIRECTORY'
       AND grantee = 'RHFF_EDITOR_ROLE'
       AND privilege = 'EXECUTE';
    IF v_count = 1 THEN
        EXECUTE IMMEDIATE
            'REVOKE EXECUTE ON pkg_facility_directory FROM rhff_editor_role';
    END IF;
END;
/

GRANT EXECUTE ON pkg_secure_facility_api TO rhff_editor_role;
GRANT SELECT ON vw_audit_activity TO rhff_editor_role;

PROMPT Editor role now uses only PKG_SECURE_FACILITY_API for modifications.
