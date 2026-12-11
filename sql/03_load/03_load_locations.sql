-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Normalize the verified province and district enrichment values.
-- Connect as: RHFF_OWNER to the project PDB.

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

MERGE INTO province target
USING (
    SELECT DISTINCT
           TRIM(province_code) AS province_code,
           TRIM(province_name) AS province_name
      FROM stg_facility_import
     WHERE load_status = 'VALID'
       AND location_method = 'COORDINATE_SPATIAL_JOIN'
) source
ON (target.province_code = source.province_code)
WHEN MATCHED THEN UPDATE SET
    target.province_name = source.province_name
WHEN NOT MATCHED THEN INSERT (
    province_id, province_code, province_name
) VALUES (
    seq_province.NEXTVAL, source.province_code, source.province_name
);

MERGE INTO district target
USING (
    SELECT DISTINCT
           province.province_id,
           TRIM(staging.district_name) AS district_name,
           TRIM(staging.district_boundary_id) AS boundary_id
      FROM stg_facility_import staging
      JOIN province
        ON province.province_code = TRIM(staging.province_code)
     WHERE staging.load_status = 'VALID'
       AND staging.location_method = 'COORDINATE_SPATIAL_JOIN'
) source
ON (target.boundary_id = source.boundary_id)
WHEN MATCHED THEN UPDATE SET
    target.province_id = source.province_id,
    target.district_name = source.district_name
WHEN NOT MATCHED THEN INSERT (
    district_id, province_id, district_name, boundary_id
) VALUES (
    seq_district.NEXTVAL,
    source.province_id,
    source.district_name,
    source.boundary_id
);

COMMIT;

PROMPT Province and district data loaded.
