-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Map valid staging rows into the normalized FACILITY table.
-- Connect as: RHFF_OWNER to the project PDB.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

MERGE INTO facility target
USING (
    SELECT LOWER(TRIM(mapped.source_uuid)) AS source_uuid,
           TO_NUMBER(mapped.osm_id_text) AS osm_id,
           UPPER(TRIM(mapped.osm_type_text)) AS osm_type,
           TRIM(mapped.facility_name) AS facility_name,
           facility_type.facility_type_id,
           district.district_id,
           TO_NUMBER(mapped.longitude_text) AS longitude,
           TO_NUMBER(mapped.latitude_text) AS latitude,
           TO_NUMBER(mapped.completeness_text) AS completeness_score,
           TO_TIMESTAMP_TZ(
               mapped.source_updated_text,
               'YYYY/MM/DD HH24:MI:SSTZH'
           ) AS source_updated_at
      FROM (
          SELECT staging.*,
                 CASE
                     WHEN LOWER(TRIM(source_amenity)) = 'hospital'
                          OR (source_amenity IS NULL
                              AND LOWER(TRIM(source_healthcare)) = 'hospital')
                         THEN 'HOSPITAL'
                     WHEN LOWER(TRIM(source_amenity)) IN ('pharmacy', 'drugstore')
                          OR (source_amenity IS NULL
                              AND LOWER(TRIM(source_healthcare)) = 'pharmacy')
                         THEN 'PHARMACY'
                     WHEN LOWER(TRIM(source_amenity)) = 'clinic'
                          OR (source_amenity IS NULL
                              AND LOWER(TRIM(source_healthcare)) IN ('clinic', 'centre'))
                         THEN 'CLINIC'
                     WHEN LOWER(TRIM(source_amenity)) = 'doctors'
                          OR (source_amenity IS NULL
                              AND LOWER(TRIM(source_healthcare)) = 'doctor')
                         THEN 'DOCTOR'
                     WHEN LOWER(TRIM(source_amenity)) = 'dentist'
                          OR (source_amenity IS NULL
                              AND LOWER(TRIM(source_healthcare)) = 'dentist')
                         THEN 'DENTIST'
                     WHEN source_amenity IS NULL
                          AND LOWER(TRIM(source_healthcare)) = 'laboratory'
                         THEN 'LABORATORY'
                     WHEN source_amenity IS NULL
                          AND LOWER(TRIM(source_healthcare)) = 'alternative'
                         THEN 'ALTERNATIVE_CARE'
                     WHEN source_amenity IS NULL
                          AND LOWER(TRIM(source_healthcare)) = 'physiotherapist'
                         THEN 'PHYSIOTHERAPY'
                     ELSE 'OTHER'
                 END AS mapped_type_code
            FROM stg_facility_import staging
           WHERE load_status = 'VALID'
      ) mapped
      JOIN facility_type
        ON facility_type.type_code = mapped.mapped_type_code
       AND facility_type.is_active = 'Y'
      LEFT JOIN district
        ON district.boundary_id = TRIM(mapped.district_boundary_id)
) source
ON (target.source_uuid = source.source_uuid)
WHEN MATCHED THEN UPDATE SET
    target.osm_id = source.osm_id,
    target.osm_type = source.osm_type,
    target.facility_name = source.facility_name,
    target.facility_type_id = source.facility_type_id,
    target.district_id = source.district_id,
    target.longitude = source.longitude,
    target.latitude = source.latitude,
    target.completeness_score = source.completeness_score,
    target.source_updated_at = source.source_updated_at
WHEN NOT MATCHED THEN INSERT (
    facility_id,
    source_uuid,
    osm_id,
    osm_type,
    facility_name,
    facility_type_id,
    district_id,
    longitude,
    latitude,
    completeness_score,
    source_updated_at
) VALUES (
    seq_facility.NEXTVAL,
    source.source_uuid,
    source.osm_id,
    source.osm_type,
    source.facility_name,
    source.facility_type_id,
    source.district_id,
    source.longitude,
    source.latitude,
    source.completeness_score,
    source.source_updated_at
);

UPDATE stg_facility_import staging
   SET load_status = 'LOADED',
       processed_at = SYSTIMESTAMP
 WHERE load_status = 'VALID'
   AND EXISTS (
       SELECT 1
         FROM facility
        WHERE facility.source_uuid = LOWER(TRIM(staging.source_uuid))
   );

COMMIT;

PROMPT Valid facility rows loaded or refreshed.
