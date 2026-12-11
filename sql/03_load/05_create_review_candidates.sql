-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Create transparent automatic reviews from approved quality flags.
-- Connect as: RHFF_OWNER to the project PDB.

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

INSERT INTO listing_review (
    review_id, facility_id, review_reason_id, review_status,
    review_note, opened_by, opened_at
)
SELECT seq_listing_review.NEXTVAL,
       facility.facility_id,
       reason.review_reason_id,
       'OPEN',
       'Source record has no facility name; verify before correction.',
       SYS_CONTEXT('USERENV', 'SESSION_USER'),
       SYSTIMESTAMP
  FROM stg_facility_import staging
  JOIN facility
    ON facility.source_uuid = LOWER(TRIM(staging.source_uuid))
  JOIN review_reason reason
    ON reason.reason_code = 'MISSING_NAME'
 WHERE staging.load_status = 'LOADED'
   AND INSTR(';' || staging.quality_flags || ';', ';MISSING_DIRECTORY_NAME;') > 0
   AND NOT EXISTS (
       SELECT 1
         FROM listing_review existing_review
        WHERE existing_review.facility_id = facility.facility_id
          AND existing_review.review_reason_id = reason.review_reason_id
   );

INSERT INTO listing_review (
    review_id, facility_id, review_reason_id, review_status,
    review_note, opened_by, opened_at
)
SELECT seq_listing_review.NEXTVAL,
       facility.facility_id,
       reason.review_reason_id,
       'OPEN',
       'Source record has no coordinates; the facility is excluded from the map.',
       SYS_CONTEXT('USERENV', 'SESSION_USER'),
       SYSTIMESTAMP
  FROM stg_facility_import staging
  JOIN facility
    ON facility.source_uuid = LOWER(TRIM(staging.source_uuid))
  JOIN review_reason reason
    ON reason.reason_code = 'MISSING_COORDINATES'
 WHERE staging.load_status = 'LOADED'
   AND INSTR(';' || staging.quality_flags || ';', ';MISSING_COORDINATES;') > 0
   AND NOT EXISTS (
       SELECT 1
         FROM listing_review existing_review
        WHERE existing_review.facility_id = facility.facility_id
          AND existing_review.review_reason_id = reason.review_reason_id
   );

INSERT INTO listing_review (
    review_id, facility_id, review_reason_id, review_status,
    review_note, opened_by, opened_at
)
SELECT seq_listing_review.NEXTVAL,
       facility.facility_id,
       reason.review_reason_id,
       'OPEN',
       'Source type was missing or unknown and was mapped to OTHER.',
       SYS_CONTEXT('USERENV', 'SESSION_USER'),
       SYSTIMESTAMP
  FROM stg_facility_import staging
  JOIN facility
    ON facility.source_uuid = LOWER(TRIM(staging.source_uuid))
  JOIN review_reason reason
    ON reason.reason_code = 'MISSING_TYPE'
 WHERE staging.load_status = 'LOADED'
   AND INSTR(';' || staging.quality_flags || ';', ';MISSING_FACILITY_TYPE;') > 0
   AND NOT EXISTS (
       SELECT 1
         FROM listing_review existing_review
        WHERE existing_review.facility_id = facility.facility_id
          AND existing_review.review_reason_id = reason.review_reason_id
   );

INSERT INTO listing_review (
    review_id, facility_id, review_reason_id, review_status,
    review_note, opened_by, opened_at
)
SELECT seq_listing_review.NEXTVAL,
       facility.facility_id,
       reason.review_reason_id,
       'OPEN',
       'Source coordinates did not match the downloaded Rwanda boundaries.',
       SYS_CONTEXT('USERENV', 'SESSION_USER'),
       SYSTIMESTAMP
  FROM stg_facility_import staging
  JOIN facility
    ON facility.source_uuid = LOWER(TRIM(staging.source_uuid))
  JOIN review_reason reason
    ON reason.reason_code = 'OUTSIDE_BOUNDARY'
 WHERE staging.load_status = 'LOADED'
   AND INSTR(
       ';' || staging.quality_flags || ';',
       ';COORDINATE_OUTSIDE_REFERENCE_BOUNDARY;'
   ) > 0
   AND NOT EXISTS (
       SELECT 1
         FROM listing_review existing_review
        WHERE existing_review.facility_id = facility.facility_id
          AND existing_review.review_reason_id = reason.review_reason_id
   );

COMMIT;

PROMPT Automatic source-quality review candidates created.
