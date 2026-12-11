-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Optionally create the dedicated RHFFPDB from PDB$SEED using OMF.
-- Connect as: SYS AS SYSDBA to CDB$ROOT.
-- Skip this script when an existing lecturer-approved PDB will be used.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

ACCEPT p_pdb_admin_password CHAR PROMPT 'New RHFF_PDB_ADMIN password: ' HIDE

DECLARE
    v_container_name  VARCHAR2(128) := SYS_CONTEXT('USERENV', 'CON_NAME');
    v_cdb             VARCHAR2(3);
    v_omf_destination VARCHAR2(4000);
    v_pdb_count       PLS_INTEGER;
    v_password        VARCHAR2(128) := q'~&p_pdb_admin_password~';
BEGIN
    SELECT cdb
      INTO v_cdb
      FROM v$database;

    IF v_cdb <> 'YES' OR v_container_name <> 'CDB$ROOT' THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'Connect as SYSDBA to CDB$ROOT before creating RHFFPDB.'
        );
    END IF;

    SELECT COUNT(*)
      INTO v_pdb_count
      FROM v$pdbs
     WHERE name = 'RHFFPDB';

    IF v_pdb_count = 0 THEN
        SELECT value
          INTO v_omf_destination
          FROM v$parameter
         WHERE name = 'db_create_file_dest';

        IF v_omf_destination IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20002,
                'DB_CREATE_FILE_DEST is not set. Use an existing PDB or ask the DBA to configure Oracle Managed Files.'
            );
        END IF;

        IF NOT REGEXP_LIKE(
            v_password,
            '^[A-Za-z][A-Za-z0-9!#%*+,.:=?@^_-]{11,63}$'
        ) THEN
            RAISE_APPLICATION_ERROR(
                -20003,
                'Password must be 12-64 safe characters, begin with a letter, and contain no quotes or spaces.'
            );
        END IF;

        EXECUTE IMMEDIATE
            'CREATE PLUGGABLE DATABASE RHFFPDB ' ||
            'ADMIN USER RHFF_PDB_ADMIN IDENTIFIED BY "' || v_password || '"';
        DBMS_OUTPUT.PUT_LINE('Created RHFFPDB.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('RHFFPDB already exists; creation skipped.');
    END IF;
END;
/

ALTER PLUGGABLE DATABASE RHFFPDB OPEN READ WRITE;
ALTER PLUGGABLE DATABASE RHFFPDB SAVE STATE;

UNDEFINE p_pdb_admin_password

PROMPT RHFFPDB is open. Connect SYSDBA to its service before running install_existing_pdb.sql.
