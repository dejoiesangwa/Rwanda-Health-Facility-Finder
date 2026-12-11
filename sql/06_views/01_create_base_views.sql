-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Create the Phase 5 directory, review, summary and load views.
-- Connect as: RHFF_OWNER to the project PDB.

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE VIEW vw_facility_directory AS
SELECT facility.facility_id,
       facility.source_uuid,
       facility.facility_name,
       facility_type.type_code,
       facility_type.type_name,
       province.province_name,
       district.district_name,
       facility.longitude,
       facility.latitude,
       facility.completeness_score,
       facility.source_updated_at,
       (
           SELECT COUNT(*)
             FROM listing_review review
            WHERE review.facility_id = facility.facility_id
              AND review.review_status = 'OPEN'
       ) AS open_review_count
  FROM facility
  JOIN facility_type
    ON facility_type.facility_type_id = facility.facility_type_id
  LEFT JOIN district
    ON district.district_id = facility.district_id
  LEFT JOIN province
    ON province.province_id = district.province_id;

CREATE OR REPLACE VIEW vw_review_queue AS
SELECT review.review_id,
       review.review_status,
       reason.reason_code,
       reason.reason_name,
       review.review_note,
       review.opened_by,
       review.opened_at,
       facility.facility_id,
       facility.facility_name,
       facility_type.type_name,
       province.province_name,
       district.district_name
  FROM listing_review review
  JOIN review_reason reason
    ON reason.review_reason_id = review.review_reason_id
  JOIN facility
    ON facility.facility_id = review.facility_id
  JOIN facility_type
    ON facility_type.facility_type_id = facility.facility_type_id
  LEFT JOIN district
    ON district.district_id = facility.district_id
  LEFT JOIN province
    ON province.province_id = district.province_id;

CREATE OR REPLACE VIEW vw_facility_type_summary AS
SELECT facility_type.type_code,
       facility_type.type_name,
       COUNT(facility.facility_id) AS facility_count,
       SUM(CASE
               WHEN facility.facility_id IS NOT NULL
                AND facility.longitude IS NULL THEN 1
               ELSE 0
           END)
           AS missing_coordinate_count
  FROM facility_type
  LEFT JOIN facility
    ON facility.facility_type_id = facility_type.facility_type_id
 GROUP BY facility_type.type_code, facility_type.type_name;

CREATE OR REPLACE VIEW vw_load_reconciliation AS
SELECT (SELECT COUNT(*) FROM stg_facility_import) AS staged_total,
       (SELECT COUNT(*) FROM stg_facility_import WHERE load_status = 'LOADED')
           AS staged_loaded,
       (SELECT COUNT(*) FROM stg_facility_import WHERE load_status = 'REJECTED')
           AS staged_rejected,
       (SELECT COUNT(*) FROM facility) AS facility_total,
       (SELECT COUNT(*) FROM province) AS province_total,
       (SELECT COUNT(*) FROM district) AS district_total,
       (SELECT COUNT(*) FROM listing_review WHERE review_status = 'OPEN')
           AS open_review_total
  FROM dual;

GRANT SELECT ON vw_facility_directory TO rhff_read_role;
GRANT SELECT ON vw_review_queue TO rhff_read_role;
GRANT SELECT ON vw_facility_type_summary TO rhff_read_role;
GRANT SELECT ON vw_load_reconciliation TO rhff_read_role;

PROMPT Four base reporting views created and granted to RHFF_READ_ROLE.
