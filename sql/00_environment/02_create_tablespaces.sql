-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Create the project data and index tablespaces with bounded growth.
-- Connect as: SYS AS SYSDBA to the chosen project PDB.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_container_name  VARCHAR2(128) := SYS_CONTEXT('USERENV', 'CON_NAME');
    v_open_mode       VARCHAR2(20);
    v_omf_destination VARCHAR2(4000);
    v_count           PLS_INTEGER;

    PROCEDURE create_tablespace_if_missing(
        p_tablespace_name IN VARCHAR2,
        p_create_sql      IN VARCHAR2
    ) IS
    BEGIN
        SELECT COUNT(*)
          INTO v_count
          FROM dba_tablespaces
         WHERE tablespace_name = p_tablespace_name;

        IF v_count = 0 THEN
            EXECUTE IMMEDIATE p_create_sql;
            DBMS_OUTPUT.PUT_LINE('Created tablespace ' || p_tablespace_name || '.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('Tablespace ' || p_tablespace_name || ' already exists; skipped.');
        END IF;
    END create_tablespace_if_missing;
BEGIN
    IF v_container_name = 'CDB$ROOT' THEN
        RAISE_APPLICATION_ERROR(-20010, 'Run this script inside the project PDB, not CDB$ROOT.');
    END IF;

    SELECT open_mode
      INTO v_open_mode
      FROM v$containers
     WHERE con_id = SYS_CONTEXT('USERENV', 'CON_ID');

    IF v_open_mode <> 'READ WRITE' THEN
        RAISE_APPLICATION_ERROR(-20011, 'The project PDB must be open READ WRITE.');
    END IF;

    SELECT value
      INTO v_omf_destination
      FROM v$parameter
     WHERE name = 'db_create_file_dest';

    IF v_omf_destination IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20012,
            'DB_CREATE_FILE_DEST is not set. Ask the DBA to configure OMF before creating portable tablespaces.'
        );
    END IF;

    create_tablespace_if_missing(
        'RHFF_DATA',
        'CREATE TABLESPACE RHFF_DATA ' ||
        'DATAFILE SIZE 100M AUTOEXTEND ON NEXT 20M MAXSIZE 1G ' ||
        'EXTENT MANAGEMENT LOCAL SEGMENT SPACE MANAGEMENT AUTO'
    );

    create_tablespace_if_missing(
        'RHFF_INDEX',
        'CREATE TABLESPACE RHFF_INDEX ' ||
        'DATAFILE SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M ' ||
        'EXTENT MANAGEMENT LOCAL SEGMENT SPACE MANAGEMENT AUTO'
    );
END;
/
