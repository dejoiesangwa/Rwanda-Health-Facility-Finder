-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Validate all text staging values before Oracle conversion.
-- Connect as: RHFF_OWNER to the project PDB.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

DECLARE
    v_count PLS_INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM stg_facility_import;
    IF v_count <> 600 THEN
        RAISE_APPLICATION_ERROR(
            -20200,
            'Staging must contain exactly 600 rows before validation; found ' || v_count || '.'
        );
    END IF;
END;
/

UPDATE stg_facility_import
   SET load_status = 'VALID',
       validation_message = NULL,
       processed_at = NULL;

UPDATE stg_facility_import
   SET load_status = 'REJECTED',
       validation_message = NVL(validation_message, '') || 'INVALID_SOURCE_ROW;'
 WHERE TO_NUMBER(source_row_number DEFAULT NULL ON CONVERSION ERROR) IS NULL;

UPDATE stg_facility_import
   SET load_status = 'REJECTED',
       validation_message = NVL(validation_message, '') || 'INVALID_SOURCE_UUID;'
 WHERE NOT REGEXP_LIKE(source_uuid, '^[0-9A-Fa-f]{32}$');

UPDATE stg_facility_import
   SET load_status = 'REJECTED',
       validation_message = NVL(validation_message, '') || 'INVALID_OSM_ID;'
 WHERE TO_NUMBER(osm_id_text DEFAULT NULL ON CONVERSION ERROR) IS NULL
    OR TO_NUMBER(osm_id_text DEFAULT NULL ON CONVERSION ERROR) <= 0;

UPDATE stg_facility_import
   SET load_status = 'REJECTED',
       validation_message = NVL(validation_message, '') || 'INVALID_OSM_TYPE;'
 WHERE UPPER(TRIM(osm_type_text)) NOT IN ('NODE', 'WAY');

UPDATE stg_facility_import
   SET load_status = 'REJECTED',
       validation_message = NVL(validation_message, '') || 'INVALID_COMPLETENESS;'
 WHERE TO_NUMBER(completeness_text DEFAULT NULL ON CONVERSION ERROR) IS NULL
    OR TO_NUMBER(completeness_text DEFAULT NULL ON CONVERSION ERROR) NOT BETWEEN 0 AND 100;

UPDATE stg_facility_import
   SET load_status = 'REJECTED',
       validation_message = NVL(validation_message, '') || 'COORDINATE_PAIR_MISMATCH;'
 WHERE (longitude_text IS NULL AND latitude_text IS NOT NULL)
    OR (longitude_text IS NOT NULL AND latitude_text IS NULL);

UPDATE stg_facility_import
   SET load_status = 'REJECTED',
       validation_message = NVL(validation_message, '') || 'INVALID_COORDINATES;'
 WHERE longitude_text IS NOT NULL
   AND latitude_text IS NOT NULL
   AND (
       TO_NUMBER(longitude_text DEFAULT NULL ON CONVERSION ERROR) IS NULL
       OR TO_NUMBER(latitude_text DEFAULT NULL ON CONVERSION ERROR) IS NULL
       OR TO_NUMBER(longitude_text DEFAULT NULL ON CONVERSION ERROR) NOT BETWEEN -180 AND 180
       OR TO_NUMBER(latitude_text DEFAULT NULL ON CONVERSION ERROR) NOT BETWEEN -90 AND 90
   );

UPDATE stg_facility_import
   SET load_status = 'REJECTED',
       validation_message = NVL(validation_message, '') || 'INVALID_SOURCE_TIMESTAMP;'
 WHERE TO_TIMESTAMP_TZ(
           source_updated_text DEFAULT NULL ON CONVERSION ERROR,
           'YYYY/MM/DD HH24:MI:SSTZH'
       ) IS NULL;

UPDATE stg_facility_import
   SET load_status = 'REJECTED',
       validation_message = NVL(validation_message, '') || 'INVALID_LOCATION_EVIDENCE;'
 WHERE (location_method IS NOT NULL
        AND location_method <> 'COORDINATE_SPATIAL_JOIN')
    OR (location_method = 'COORDINATE_SPATIAL_JOIN'
        AND (province_name IS NULL
             OR province_code IS NULL
             OR district_name IS NULL
             OR district_boundary_id IS NULL))
    OR ((province_name IS NOT NULL
         OR province_code IS NOT NULL
         OR district_name IS NOT NULL
         OR district_boundary_id IS NOT NULL)
        AND NVL(location_method, 'NONE') <> 'COORDINATE_SPATIAL_JOIN')
    OR (longitude_text IS NULL
        AND (province_name IS NOT NULL
             OR province_code IS NOT NULL
             OR district_name IS NOT NULL
             OR district_boundary_id IS NOT NULL));

UPDATE stg_facility_import current_row
   SET load_status = 'REJECTED',
       validation_message = NVL(validation_message, '') || 'DUPLICATE_SOURCE_UUID;'
 WHERE EXISTS (
     SELECT 1
       FROM stg_facility_import other_row
      WHERE LOWER(TRIM(other_row.source_uuid)) = LOWER(TRIM(current_row.source_uuid))
        AND other_row.staging_id <> current_row.staging_id
 );

UPDATE stg_facility_import current_row
   SET load_status = 'REJECTED',
       validation_message = NVL(validation_message, '') || 'DUPLICATE_OSM_KEY;'
 WHERE EXISTS (
     SELECT 1
       FROM stg_facility_import other_row
      WHERE UPPER(TRIM(other_row.osm_type_text)) = UPPER(TRIM(current_row.osm_type_text))
        AND TO_NUMBER(other_row.osm_id_text DEFAULT NULL ON CONVERSION ERROR) =
            TO_NUMBER(current_row.osm_id_text DEFAULT NULL ON CONVERSION ERROR)
        AND other_row.staging_id <> current_row.staging_id
 );

UPDATE stg_facility_import
   SET processed_at = SYSTIMESTAMP;

COMMIT;

COLUMN load_status FORMAT A12
SELECT load_status, COUNT(*) AS record_count
  FROM stg_facility_import
 GROUP BY load_status
 ORDER BY load_status;

PROMPT Staging validation completed.
