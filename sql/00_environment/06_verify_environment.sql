-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Fail unless the Phase 4 tablespaces, users, roles and grants are correct.
-- Connect as: SYS AS SYSDBA to the chosen project PDB.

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
                -20050,
                p_message || ' Expected ' || p_expected || ', found ' || p_actual || '.'
            );
        END IF;
    END assert_count;
BEGIN
    IF SYS_CONTEXT('USERENV', 'CON_NAME') = 'CDB$ROOT' THEN
        RAISE_APPLICATION_ERROR(-20051, 'Verify inside the project PDB, not CDB$ROOT.');
    END IF;

    SELECT COUNT(*)
      INTO v_count
      FROM dba_tablespaces
     WHERE tablespace_name IN ('RHFF_DATA', 'RHFF_INDEX')
       AND status = 'ONLINE';
    assert_count(v_count, 2, 'Required online tablespaces are missing.');

    SELECT COUNT(*)
      INTO v_count
      FROM dba_roles
     WHERE role IN ('RHFF_READ_ROLE', 'RHFF_EDITOR_ROLE');
    assert_count(v_count, 2, 'Required roles are missing.');

    SELECT COUNT(*)
      INTO v_count
      FROM dba_users
     WHERE username IN ('RHFF_OWNER', 'RHFF_APP')
       AND account_status = 'OPEN';
    assert_count(v_count, 2, 'Required users are missing or not open.');

    SELECT COUNT(*)
      INTO v_count
      FROM (
          SELECT 'CREATE SESSION' AS privilege FROM dual
          UNION ALL SELECT 'CREATE TABLE' FROM dual
          UNION ALL SELECT 'CREATE VIEW' FROM dual
          UNION ALL SELECT 'CREATE SEQUENCE' FROM dual
          UNION ALL SELECT 'CREATE PROCEDURE' FROM dual
          UNION ALL SELECT 'CREATE TRIGGER' FROM dual
          MINUS
          SELECT privilege
            FROM dba_sys_privs
           WHERE grantee = 'RHFF_OWNER'
      );
    assert_count(v_count, 0, 'RHFF_OWNER is missing a required system privilege.');

    SELECT COUNT(*)
      INTO v_count
      FROM dba_sys_privs
     WHERE grantee = 'RHFF_APP'
       AND privilege = 'CREATE SESSION';
    assert_count(v_count, 1, 'RHFF_APP is missing CREATE SESSION.');

    SELECT COUNT(*)
      INTO v_count
      FROM dba_role_privs
     WHERE grantee = 'RHFF_EDITOR_ROLE'
       AND granted_role = 'RHFF_READ_ROLE';
    assert_count(v_count, 1, 'RHFF_EDITOR_ROLE must inherit RHFF_READ_ROLE.');

    SELECT COUNT(*)
      INTO v_count
      FROM dba_role_privs
     WHERE grantee = 'RHFF_APP'
       AND granted_role = 'RHFF_EDITOR_ROLE';
    assert_count(v_count, 1, 'RHFF_APP must receive RHFF_EDITOR_ROLE.');

    SELECT COUNT(*)
      INTO v_count
      FROM dba_ts_quotas
     WHERE username = 'RHFF_OWNER'
       AND ((tablespace_name = 'RHFF_DATA' AND max_bytes = 524288000)
         OR (tablespace_name = 'RHFF_INDEX' AND max_bytes = 262144000));
    assert_count(v_count, 2, 'RHFF_OWNER tablespace quotas are incorrect.');

    SELECT COUNT(*)
      INTO v_count
      FROM dba_sys_privs
     WHERE grantee IN ('RHFF_OWNER', 'RHFF_APP')
       AND (privilege = 'UNLIMITED TABLESPACE' OR privilege LIKE '% ANY %');
    assert_count(v_count, 0, 'A project user has a forbidden broad system privilege.');

    SELECT COUNT(*)
      INTO v_count
      FROM dba_role_privs
     WHERE grantee IN ('RHFF_OWNER', 'RHFF_APP')
       AND granted_role IN ('DBA', 'RESOURCE', 'CONNECT');
    assert_count(v_count, 0, 'A project user has a forbidden legacy or DBA role.');

    DBMS_OUTPUT.PUT_LINE('Environment assertions passed in ' ||
                         SYS_CONTEXT('USERENV', 'CON_NAME') || '.');
END;
/

COLUMN tablespace_name FORMAT A20
COLUMN status FORMAT A10
COLUMN username FORMAT A20
COLUMN account_status FORMAT A24
COLUMN default_tablespace FORMAT A20
COLUMN granted_role FORMAT A24
COLUMN grantee FORMAT A24

PROMPT === Tablespaces ===
SELECT tablespace_name, status
  FROM dba_tablespaces
 WHERE tablespace_name IN ('RHFF_DATA', 'RHFF_INDEX')
 ORDER BY tablespace_name;

PROMPT === Users ===
SELECT username, account_status, default_tablespace
  FROM dba_users
 WHERE username IN ('RHFF_OWNER', 'RHFF_APP')
 ORDER BY username;

PROMPT === Role grants ===
SELECT grantee, granted_role
  FROM dba_role_privs
 WHERE grantee IN ('RHFF_APP', 'RHFF_EDITOR_ROLE')
   AND granted_role IN ('RHFF_EDITOR_ROLE', 'RHFF_READ_ROLE')
 ORDER BY grantee, granted_role;

PROMPT Phase 4 database verification passed.
