-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Display the Oracle container and storage settings before installation.
-- Connect as: SYS AS SYSDBA, either to CDB$ROOT or to the intended project PDB.

SET ECHO OFF
SET FEEDBACK ON
SET HEADING ON
SET LINESIZE 180
SET PAGESIZE 100
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

COLUMN session_user FORMAT A20
COLUMN container_name FORMAT A20
COLUMN database_name FORMAT A20
COLUMN cdb FORMAT A3
COLUMN open_mode FORMAT A12
COLUMN restricted FORMAT A10
COLUMN parameter_name FORMAT A24
COLUMN parameter_value FORMAT A80

PROMPT === Current Oracle connection ===

SELECT SYS_CONTEXT('USERENV', 'SESSION_USER') AS session_user,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS container_name
  FROM dual;

SELECT name AS database_name,
       cdb,
       open_mode
  FROM v$database;

PROMPT === Available containers ===

SELECT con_id,
       name AS container_name,
       open_mode,
       restricted
  FROM v$containers
 ORDER BY con_id;

PROMPT === Oracle Managed Files setting ===

SELECT name AS parameter_name,
       NVL(value, '(not set)') AS parameter_value
  FROM v$parameter
 WHERE name = 'db_create_file_dest';

PROMPT Inspection completed. No database object was changed.
