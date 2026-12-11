-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Create the eight approved normalized application tables.
-- Connect as: RHFF_OWNER to the project PDB.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

BEGIN
    IF SYS_CONTEXT('USERENV', 'SESSION_USER') <> 'RHFF_OWNER' THEN
        RAISE_APPLICATION_ERROR(-20100, 'Run the schema scripts as RHFF_OWNER.');
    END IF;
END;
/

CREATE TABLE province (
    province_id    NUMBER(2)         NOT NULL,
    province_code  VARCHAR2(10 CHAR) NOT NULL,
    province_name  VARCHAR2(50 CHAR) NOT NULL,
    CONSTRAINT pk_province PRIMARY KEY (province_id)
        USING INDEX TABLESPACE rhff_index,
    CONSTRAINT uq_province_code UNIQUE (province_code)
        USING INDEX TABLESPACE rhff_index,
    CONSTRAINT uq_province_name UNIQUE (province_name)
        USING INDEX TABLESPACE rhff_index
) TABLESPACE rhff_data;

CREATE TABLE district (
    district_id    NUMBER(3)         NOT NULL,
    province_id    NUMBER(2)         NOT NULL,
    district_name  VARCHAR2(60 CHAR) NOT NULL,
    boundary_id    VARCHAR2(40 CHAR) NOT NULL,
    CONSTRAINT pk_district PRIMARY KEY (district_id)
        USING INDEX TABLESPACE rhff_index,
    CONSTRAINT uq_district_boundary UNIQUE (boundary_id)
        USING INDEX TABLESPACE rhff_index,
    CONSTRAINT uq_district_name UNIQUE (province_id, district_name)
        USING INDEX TABLESPACE rhff_index,
    CONSTRAINT fk_district_province FOREIGN KEY (province_id)
        REFERENCES province (province_id)
) TABLESPACE rhff_data;

CREATE TABLE facility_type (
    facility_type_id  NUMBER(2)         NOT NULL,
    type_code         VARCHAR2(30 CHAR) NOT NULL,
    type_name         VARCHAR2(50 CHAR) NOT NULL,
    is_active         CHAR(1 CHAR) DEFAULT 'Y' NOT NULL,
    CONSTRAINT pk_facility_type PRIMARY KEY (facility_type_id)
        USING INDEX TABLESPACE rhff_index,
    CONSTRAINT uq_facility_type_code UNIQUE (type_code)
        USING INDEX TABLESPACE rhff_index,
    CONSTRAINT uq_facility_type_name UNIQUE (type_name)
        USING INDEX TABLESPACE rhff_index,
    CONSTRAINT ck_facility_type_active CHECK (is_active IN ('Y', 'N'))
) TABLESPACE rhff_data;

CREATE TABLE facility (
    facility_id         NUMBER(10)                   NOT NULL,
    source_uuid         VARCHAR2(32 CHAR)            NOT NULL,
    osm_id              NUMBER(20, 0)                NOT NULL,
    osm_type            VARCHAR2(10 CHAR)            NOT NULL,
    facility_name       VARCHAR2(200 CHAR),
    facility_type_id    NUMBER(2)                    NOT NULL,
    district_id         NUMBER(3),
    longitude           NUMBER(18, 15),
    latitude            NUMBER(18, 15),
    completeness_score  NUMBER(5, 2)                 NOT NULL,
    source_updated_at   TIMESTAMP WITH TIME ZONE     NOT NULL,
    created_at          TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT pk_facility PRIMARY KEY (facility_id)
        USING INDEX TABLESPACE rhff_index,
    CONSTRAINT uq_facility_uuid UNIQUE (source_uuid)
        USING INDEX TABLESPACE rhff_index,
    CONSTRAINT uq_facility_osm UNIQUE (osm_type, osm_id)
        USING INDEX TABLESPACE rhff_index,
    CONSTRAINT fk_facility_type FOREIGN KEY (facility_type_id)
        REFERENCES facility_type (facility_type_id),
    CONSTRAINT fk_facility_district FOREIGN KEY (district_id)
        REFERENCES district (district_id) ON DELETE SET NULL,
    CONSTRAINT ck_facility_uuid CHECK (
        REGEXP_LIKE(source_uuid, '^[0-9A-Fa-f]{32}$')
    ),
    CONSTRAINT ck_facility_osm_type CHECK (osm_type IN ('NODE', 'WAY')),
    CONSTRAINT ck_facility_coordinates CHECK (
        (longitude IS NULL AND latitude IS NULL)
        OR (longitude IS NOT NULL AND latitude IS NOT NULL)
    ),
    CONSTRAINT ck_facility_longitude CHECK (
        longitude IS NULL OR longitude BETWEEN -180 AND 180
    ),
    CONSTRAINT ck_facility_latitude CHECK (
        latitude IS NULL OR latitude BETWEEN -90 AND 90
    ),
    CONSTRAINT ck_facility_completeness CHECK (
        completeness_score BETWEEN 0 AND 100
    )
) TABLESPACE rhff_data;

CREATE TABLE review_reason (
    review_reason_id    NUMBER(2)          NOT NULL,
    reason_code         VARCHAR2(30 CHAR)  NOT NULL,
    reason_name         VARCHAR2(100 CHAR) NOT NULL,
    automatic_candidate CHAR(1 CHAR) DEFAULT 'N' NOT NULL,
    is_active           CHAR(1 CHAR) DEFAULT 'Y' NOT NULL,
    CONSTRAINT pk_review_reason PRIMARY KEY (review_reason_id)
        USING INDEX TABLESPACE rhff_index,
    CONSTRAINT uq_review_reason_code UNIQUE (reason_code)
        USING INDEX TABLESPACE rhff_index,
    CONSTRAINT uq_review_reason_name UNIQUE (reason_name)
        USING INDEX TABLESPACE rhff_index,
    CONSTRAINT ck_review_reason_auto CHECK (automatic_candidate IN ('Y', 'N')),
    CONSTRAINT ck_review_reason_active CHECK (is_active IN ('Y', 'N'))
) TABLESPACE rhff_data;

CREATE TABLE listing_review (
    review_id         NUMBER(10)                   NOT NULL,
    facility_id       NUMBER(10)                   NOT NULL,
    review_reason_id  NUMBER(2)                    NOT NULL,
    review_status     VARCHAR2(12 CHAR) DEFAULT 'OPEN' NOT NULL,
    review_note       VARCHAR2(500 CHAR)            NOT NULL,
    opened_by         VARCHAR2(128 CHAR)            NOT NULL,
    opened_at         TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
    resolution_note   VARCHAR2(500 CHAR),
    closed_by         VARCHAR2(128 CHAR),
    closed_at         TIMESTAMP WITH TIME ZONE,
    CONSTRAINT pk_listing_review PRIMARY KEY (review_id)
        USING INDEX TABLESPACE rhff_index,
    CONSTRAINT fk_review_facility FOREIGN KEY (facility_id)
        REFERENCES facility (facility_id) ON DELETE CASCADE,
    CONSTRAINT fk_review_reason FOREIGN KEY (review_reason_id)
        REFERENCES review_reason (review_reason_id),
    CONSTRAINT ck_review_status CHECK (
        review_status IN ('OPEN', 'RESOLVED', 'DISMISSED')
    ),
    CONSTRAINT ck_review_note CHECK (LENGTH(TRIM(review_note)) > 0),
    CONSTRAINT ck_review_closure CHECK (
        (review_status = 'OPEN'
         AND resolution_note IS NULL
         AND closed_by IS NULL
         AND closed_at IS NULL)
        OR
        (review_status IN ('RESOLVED', 'DISMISSED')
         AND resolution_note IS NOT NULL
         AND closed_by IS NOT NULL
         AND closed_at IS NOT NULL)
    )
) TABLESPACE rhff_data;

CREATE TABLE holiday (
    holiday_id    NUMBER(5)          NOT NULL,
    holiday_date  DATE               NOT NULL,
    holiday_name  VARCHAR2(100 CHAR) NOT NULL,
    is_active     CHAR(1 CHAR) DEFAULT 'Y' NOT NULL,
    CONSTRAINT pk_holiday PRIMARY KEY (holiday_id)
        USING INDEX TABLESPACE rhff_index,
    CONSTRAINT uq_holiday_date UNIQUE (holiday_date)
        USING INDEX TABLESPACE rhff_index,
    CONSTRAINT ck_holiday_date CHECK (holiday_date = TRUNC(holiday_date)),
    CONSTRAINT ck_holiday_active CHECK (is_active IN ('Y', 'N'))
) TABLESPACE rhff_data;

CREATE TABLE audit_log (
    audit_id         NUMBER(20)               NOT NULL,
    event_timestamp  TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
    db_username      VARCHAR2(128 CHAR)        NOT NULL,
    action_name      VARCHAR2(30 CHAR)         NOT NULL,
    object_name      VARCHAR2(30 CHAR)         NOT NULL,
    record_key       VARCHAR2(100 CHAR),
    outcome          VARCHAR2(10 CHAR)         NOT NULL,
    reason_text      VARCHAR2(500 CHAR),
    old_values       CLOB,
    new_values       CLOB,
    CONSTRAINT pk_audit_log PRIMARY KEY (audit_id)
        USING INDEX TABLESPACE rhff_index,
    CONSTRAINT ck_audit_outcome CHECK (outcome IN ('ALLOWED', 'DENIED'))
) TABLESPACE rhff_data;

PROMPT Eight normalized application tables created.
