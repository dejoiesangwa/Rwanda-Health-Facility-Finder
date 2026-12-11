-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- DESTRUCTIVE: Drop project users, roles and tablespaces from the current PDB.
-- Connect as: SYS AS SYSDBA to the project PDB.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

ACCEPT p_cleanup_confirmation CHAR PROMPT 'Type DROP_RHFF_ENVIRONMENT to continue: '

DECLARE
    v_confirmation VARCHAR2(40) := q'~&p_cleanup_confirmation~';
    v_count        PLS_INTEGER;

    PROCEDURE drop_user_if_present(p_username IN VARCHAR2) IS
    BEGIN
        SELECT COUNT(*) INTO v_count FROM dba_users WHERE username = p_username;
        IF v_count = 1 THEN
            EXECUTE IMMEDIATE 'DROP USER ' || DBMS_ASSERT.SIMPLE_SQL_NAME(p_username) || ' CASCADE';
            DBMS_OUTPUT.PUT_LINE('Dropped user ' || p_username || '.');
        END IF;
    END drop_user_if_present;

    PROCEDURE drop_role_if_present(p_role_name IN VARCHAR2) IS
    BEGIN
        SELECT COUNT(*) INTO v_count FROM dba_roles WHERE role = p_role_name;
        IF v_count = 1 THEN
            EXECUTE IMMEDIATE 'DROP ROLE ' || DBMS_ASSERT.SIMPLE_SQL_NAME(p_role_name);
            DBMS_OUTPUT.PUT_LINE('Dropped role ' || p_role_name || '.');
        END IF;
    END drop_role_if_present;

    PROCEDURE drop_tablespace_if_present(p_tablespace_name IN VARCHAR2) IS
    BEGIN
        SELECT COUNT(*)
          INTO v_count
          FROM dba_tablespaces
         WHERE tablespace_name = p_tablespace_name;
        IF v_count = 1 THEN
            EXECUTE IMMEDIATE
                'DROP TABLESPACE ' || DBMS_ASSERT.SIMPLE_SQL_NAME(p_tablespace_name) ||
                ' INCLUDING CONTENTS AND DATAFILES';
            DBMS_OUTPUT.PUT_LINE('Dropped tablespace ' || p_tablespace_name || '.');
        END IF;
    END drop_tablespace_if_present;
BEGIN
    IF SYS_CONTEXT('USERENV', 'CON_NAME') = 'CDB$ROOT' THEN
        RAISE_APPLICATION_ERROR(-20080, 'Cleanup must run inside the project PDB.');
    END IF;

    IF v_confirmation <> 'DROP_RHFF_ENVIRONMENT' THEN
        RAISE_APPLICATION_ERROR(-20081, 'Cleanup cancelled: confirmation text did not match.');
    END IF;

    drop_user_if_present('RHFF_APP');
    drop_user_if_present('RHFF_OWNER');
    drop_role_if_present('RHFF_EDITOR_ROLE');
    drop_role_if_present('RHFF_READ_ROLE');
    drop_tablespace_if_present('RHFF_INDEX');
    drop_tablespace_if_present('RHFF_DATA');
END;
/

UNDEFINE p_cleanup_confirmation

PROMPT Project users, roles and tablespaces were removed from the current PDB.
