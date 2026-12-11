-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Create the compact, least-privilege data contract used by APEX.
-- Connect as: RHFF_OWNER after Phase 7 installation.

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE VIEW vw_apex_dashboard_kpi AS
SELECT facility_totals.total_facilities,
       facility_totals.facilities_with_coordinates,
       facility_totals.facilities_missing_names,
       review_totals.open_reviews
  FROM (
      SELECT COUNT(*) AS total_facilities,
             SUM(
                 CASE
                     WHEN longitude IS NOT NULL AND latitude IS NOT NULL THEN 1
                     ELSE 0
                 END
             ) AS facilities_with_coordinates,
             SUM(CASE WHEN facility_name IS NULL THEN 1 ELSE 0 END)
                 AS facilities_missing_names
        FROM facility
  ) facility_totals
 CROSS JOIN (
      SELECT COUNT(*) AS open_reviews
        FROM listing_review
       WHERE review_status = 'OPEN'
  ) review_totals;

CREATE OR REPLACE VIEW vw_apex_facility_directory AS
SELECT facility.facility_id,
       facility.source_uuid,
       facility.osm_id,
       facility.osm_type,
       facility.facility_name,
       NVL(facility.facility_name, 'Name missing') AS display_name,
       facility_type.facility_type_id,
       facility_type.type_code,
       facility_type.type_name,
       province.province_id,
       province.province_name,
       district.district_id,
       district.district_name,
       district.boundary_id AS district_boundary_id,
       facility.longitude,
       facility.latitude,
       CASE
           WHEN facility.longitude IS NOT NULL AND facility.latitude IS NOT NULL
               THEN 'Available'
           ELSE 'Missing'
       END AS coordinate_status,
       facility.completeness_score,
       facility.source_updated_at,
       facility.created_at,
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

CREATE OR REPLACE VIEW vw_apex_review_queue AS
SELECT review.review_id,
       review.review_status,
       reason.reason_code,
       reason.reason_name,
       review.review_note,
       review.opened_by,
       review.opened_at,
       review.resolution_note,
       review.closed_by,
       review.closed_at,
       facility.facility_id,
       NVL(facility.facility_name, 'Name missing') AS facility_name,
       facility_type.type_code,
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

CREATE OR REPLACE VIEW vw_apex_type_lov AS
SELECT type_name AS display_value,
       type_code AS return_value
  FROM facility_type
 WHERE is_active = 'Y';

CREATE OR REPLACE VIEW vw_apex_reason_lov AS
SELECT reason_name AS display_value,
       reason_code AS return_value
  FROM review_reason
 WHERE is_active = 'Y';

CREATE OR REPLACE VIEW vw_apex_district_lov AS
SELECT province.province_name || ' — ' || district.district_name AS display_value,
       district.district_id AS district_id,
       district.district_name AS district_name,
       district.boundary_id AS boundary_id
  FROM district
  JOIN province
    ON province.province_id = district.province_id;

GRANT SELECT ON vw_apex_dashboard_kpi TO rhff_read_role;
GRANT SELECT ON vw_apex_facility_directory TO rhff_read_role;
GRANT SELECT ON vw_apex_type_lov TO rhff_read_role;
GRANT SELECT ON vw_apex_district_lov TO rhff_read_role;

GRANT SELECT ON vw_apex_review_queue TO rhff_editor_role;
GRANT SELECT ON vw_apex_reason_lov TO rhff_editor_role;

PROMPT Six APEX contract views created with least-privilege grants.
