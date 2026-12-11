-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Create the local schema owner and application/demo user.
-- Connect as: SYS AS SYSDBA to the chosen project PDB.
-- Passwords are prompted with HIDE, are not echoed, and are never stored in Git.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

PROMPT Allowed password characters: letters, digits, ! # % * + , . : = ? @ ^ _ -
ACCEPT p_owner_password CHAR PROMPT 'New RHFF_OWNER password: ' HIDE
ACCEPT p_app_password CHAR PROMPT 'New RHFF_APP password: ' HIDE

DECLARE
    v_owner_password VARCHAR2(128) := q'~&p_owner_password~';
    v_app_password   VARCHAR2(128) := q'~&p_app_password~';
    v_temp_ts        VARCHAR2(128);
    v_count          PLS_INTEGER;

    PROCEDURE assert_safe_new_password(p_password IN VARCHAR2) IS
    BEGIN
        IF NOT REGEXP_LIKE(
            p_password,
            '^[A-Za-z][A-Za-z0-9!#%*+,.:=?@^_-]{11,63}$'
        ) THEN
            RAISE_APPLICATION_ERROR(
                -20031,
                'New passwords must be 12-64 safe characters, begin with a letter, and contain no quotes or spaces.'
            );
        END IF;
    END assert_safe_new_password;

    PROCEDURE ensure_user(
        p_username      IN VARCHAR2,
        p_password      IN VARCHAR2,
        p_data_quota    IN VARCHAR2,
        p_index_quota   IN VARCHAR2
    ) IS
        v_username VARCHAR2(128) := DBMS_ASSERT.SIMPLE_SQL_NAME(p_username);
        v_temp     VARCHAR2(128) := DBMS_ASSERT.SIMPLE_SQL_NAME(v_temp_ts);
    BEGIN
        SELECT COUNT(*)
          INTO v_count
          FROM dba_users
         WHERE username = p_username;

        IF v_count = 0 THEN
            assert_safe_new_password(p_password);
            EXECUTE IMMEDIATE
                'CREATE USER ' || v_username ||
                ' IDENTIFIED BY "' || p_password || '"' ||
                ' DEFAULT TABLESPACE RHFF_DATA' ||
                ' TEMPORARY TABLESPACE ' || v_temp;
            DBMS_OUTPUT.PUT_LINE('Created user ' || p_username || '.');
        ELSE
            DBMS_OUTPUT.PUT_LINE(
                'User ' || p_username || ' already exists; password was not changed.'
            );
        END IF;

        EXECUTE IMMEDIATE
            'ALTER USER ' || v_username ||
            ' DEFAULT TABLESPACE RHFF_DATA TEMPORARY TABLESPACE ' || v_temp;
        EXECUTE IMMEDIATE
            'ALTER USER ' || v_username || ' QUOTA ' || p_data_quota || ' ON RHFF_DATA';
        EXECUTE IMMEDIATE
            'ALTER USER ' || v_username || ' QUOTA ' || p_index_quota || ' ON RHFF_INDEX';
        EXECUTE IMMEDIATE 'ALTER USER ' || v_username || ' ACCOUNT UNLOCK';
    END ensure_user;
BEGIN
    IF SYS_CONTEXT('USERENV', 'CON_NAME') = 'CDB$ROOT' THEN
        RAISE_APPLICATION_ERROR(-20030, 'Run this script inside the project PDB.');
    END IF;

    SELECT property_value
      INTO v_temp_ts
      FROM database_properties
     WHERE property_name = 'DEFAULT_TEMP_TABLESPACE';

    ensure_user('RHFF_OWNER', v_owner_password, '500M', '250M');
    ensure_user('RHFF_APP', v_app_password, '0', '0');
END;
/

UNDEFINE p_owner_password
UNDEFINE p_app_password
