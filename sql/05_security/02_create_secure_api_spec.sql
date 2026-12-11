-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Publish the only modifying API granted to the application role.
-- Connect as: RHFF_OWNER after PKG_RHFF_SECURITY exists.

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE PACKAGE pkg_secure_facility_api AUTHID DEFINER AS
    PROCEDURE open_review(
        p_facility_id IN facility.facility_id%TYPE,
        p_reason_code IN review_reason.reason_code%TYPE,
        p_review_note IN listing_review.review_note%TYPE,
        p_review_id   OUT listing_review.review_id%TYPE
    );

    PROCEDURE correct_facility_name(
        p_review_id IN listing_review.review_id%TYPE,
        p_new_name  IN facility.facility_name%TYPE
    );

    PROCEDURE correct_facility_type(
        p_review_id     IN listing_review.review_id%TYPE,
        p_new_type_code IN facility_type.type_code%TYPE
    );

    PROCEDURE correct_facility_location(
        p_review_id            IN listing_review.review_id%TYPE,
        p_longitude            IN facility.longitude%TYPE,
        p_latitude             IN facility.latitude%TYPE,
        p_district_boundary_id IN district.boundary_id%TYPE DEFAULT NULL
    );

    PROCEDURE close_review(
        p_review_id       IN listing_review.review_id%TYPE,
        p_new_status      IN listing_review.review_status%TYPE,
        p_resolution_note IN listing_review.resolution_note%TYPE
    );

    FUNCTION get_facility_display_name(
        p_facility_id IN facility.facility_id%TYPE
    ) RETURN VARCHAR2;

    FUNCTION get_open_review_count(
        p_facility_id IN facility.facility_id%TYPE DEFAULT NULL
    ) RETURN NUMBER;
END pkg_secure_facility_api;
/

SHOW ERRORS PACKAGE pkg_secure_facility_api

PROMPT PKG_SECURE_FACILITY_API specification created.
