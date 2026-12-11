-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Add foreign-key, search, review and audit indexes.
-- Connect as: RHFF_OWNER to the project PDB.

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE INDEX idx_district_province
    ON district (province_id)
    TABLESPACE rhff_index;

CREATE INDEX idx_facility_name_upper
    ON facility (UPPER(facility_name))
    TABLESPACE rhff_index;

CREATE INDEX idx_facility_type
    ON facility (facility_type_id)
    TABLESPACE rhff_index;

CREATE INDEX idx_facility_district
    ON facility (district_id)
    TABLESPACE rhff_index;

CREATE INDEX idx_review_facility
    ON listing_review (facility_id, review_status)
    TABLESPACE rhff_index;

CREATE INDEX idx_review_reason
    ON listing_review (review_reason_id)
    TABLESPACE rhff_index;

CREATE UNIQUE INDEX uq_listing_review_open
    ON listing_review (
        CASE WHEN review_status = 'OPEN' THEN facility_id END,
        CASE WHEN review_status = 'OPEN' THEN review_reason_id END
    )
    TABLESPACE rhff_index;

CREATE INDEX idx_audit_event_time
    ON audit_log (event_timestamp)
    TABLESPACE rhff_index;

CREATE INDEX idx_audit_user_outcome
    ON audit_log (db_username, outcome)
    TABLESPACE rhff_index;

PROMPT Search and relationship indexes created.
