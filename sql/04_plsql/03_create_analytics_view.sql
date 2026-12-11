-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Expose explainable analytic/window-function results for reporting.
-- Connect as: RHFF_OWNER after the complete Phase 5 load.

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE VIEW vw_facility_analytics AS
SELECT facility.facility_id,
       facility.facility_name,
       facility_type.type_code,
       facility_type.type_name,
       province.province_name,
       district.district_name,
       facility.completeness_score,
       COUNT(*) OVER (
           PARTITION BY facility_type.type_code
       ) AS type_facility_count,
       ROUND(
           AVG(facility.completeness_score) OVER (
               PARTITION BY facility_type.type_code
           ),
           2
       ) AS type_average_completeness,
       DENSE_RANK() OVER (
           PARTITION BY facility_type.type_code
           ORDER BY facility.completeness_score DESC
       ) AS completeness_rank_in_type
  FROM facility
  JOIN facility_type
    ON facility_type.facility_type_id = facility.facility_type_id
  LEFT JOIN district
    ON district.district_id = facility.district_id
  LEFT JOIN province
    ON province.province_id = district.province_id;

GRANT SELECT ON vw_facility_analytics TO rhff_read_role;

PROMPT VW_FACILITY_ANALYTICS created with COUNT, AVG and DENSE_RANK windows.
