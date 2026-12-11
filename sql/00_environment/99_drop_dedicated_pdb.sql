-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- DESTRUCTIVE: Drop RHFFPDB and all of its data files.
-- Connect as: SYS AS SYSDBA to CDB$ROOT.
-- Never run this for a lecturer-provided or shared PDB.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

ACCEPT p_drop_confirmation CHAR PROMPT 'Type DROP_RHFF_PDB to continue: '

DECLARE
    v_confirmation VARCHAR2(40) := q'~&p_drop_confirmation~';
    v_open_mode    VARCHAR2(20);
    v_count        PLS_INTEGER;
BEGIN
    IF SYS_CONTEXT('USERENV', 'CON_NAME') <> 'CDB$ROOT' THEN
        RAISE_APPLICATION_ERROR(-20090, 'Connect to CDB$ROOT before dropping RHFFPDB.');
    END IF;

    IF v_confirmation <> 'DROP_RHFF_PDB' THEN
        RAISE_APPLICATION_ERROR(-20091, 'PDB cleanup cancelled: confirmation text did not match.');
    END IF;

    SELECT COUNT(*)
      INTO v_count
      FROM v$pdbs
     WHERE name = 'RHFFPDB';

    IF v_count = 1 THEN
        SELECT open_mode
          INTO v_open_mode
          FROM v$pdbs
         WHERE name = 'RHFFPDB';

        IF v_open_mode <> 'MOUNTED' THEN
            EXECUTE IMMEDIATE 'ALTER PLUGGABLE DATABASE RHFFPDB CLOSE IMMEDIATE';
        END IF;

        EXECUTE IMMEDIATE 'DROP PLUGGABLE DATABASE RHFFPDB INCLUDING DATAFILES';
        DBMS_OUTPUT.PUT_LINE('Dropped RHFFPDB including data files.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('RHFFPDB does not exist; nothing was dropped.');
    END IF;
END;
/

UNDEFINE p_drop_confirmation
