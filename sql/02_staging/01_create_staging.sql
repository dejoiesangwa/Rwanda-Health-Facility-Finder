-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Create the text-first facility import staging contract.
-- Connect as: RHFF_OWNER to the project PDB.

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE TABLE stg_facility_import (
    staging_id             NUMBER(10)                    NOT NULL,
    source_row_number      VARCHAR2(10 CHAR)             NOT NULL,
    source_uuid            VARCHAR2(40 CHAR)             NOT NULL,
    osm_id_text            VARCHAR2(30 CHAR)             NOT NULL,
    osm_type_text          VARCHAR2(20 CHAR)             NOT NULL,
    facility_name          VARCHAR2(400 CHAR),
    source_amenity         VARCHAR2(100 CHAR),
    source_healthcare      VARCHAR2(100 CHAR),
    longitude_text         VARCHAR2(50 CHAR),
    latitude_text          VARCHAR2(50 CHAR),
    completeness_text      VARCHAR2(30 CHAR)             NOT NULL,
    source_updated_text    VARCHAR2(50 CHAR)             NOT NULL,
    province_name          VARCHAR2(100 CHAR),
    province_code          VARCHAR2(20 CHAR),
    district_name          VARCHAR2(100 CHAR),
    district_boundary_id   VARCHAR2(60 CHAR),
    location_method        VARCHAR2(40 CHAR),
    quality_flags          VARCHAR2(500 CHAR),
    load_status            VARCHAR2(10 CHAR) DEFAULT 'PENDING' NOT NULL,
    validation_message     VARCHAR2(1000 CHAR),
    processed_at           TIMESTAMP WITH TIME ZONE,
    CONSTRAINT pk_stg_facility_import PRIMARY KEY (staging_id)
        USING INDEX TABLESPACE rhff_index,
    CONSTRAINT ck_stg_facility_status CHECK (
        load_status IN ('PENDING', 'VALID', 'REJECTED', 'LOADED')
    )
) TABLESPACE rhff_data;

CREATE SEQUENCE seq_stg_facility_import
    START WITH 1 INCREMENT BY 1 NOCYCLE CACHE 100;

CREATE INDEX idx_stg_facility_uuid
    ON stg_facility_import (source_uuid)
    TABLESPACE rhff_index;

CREATE INDEX idx_stg_facility_status
    ON stg_facility_import (load_status)
    TABLESPACE rhff_index;

PROMPT Facility staging table and sequence created.
