-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- APEX page 5 process: CORRECT_LOCATION
-- Point: After Submit; Server-side condition: Request = CORRECT_LOCATION
-- Authorization scheme: IS_EDITOR
BEGIN
    rhff_owner.pkg_secure_facility_api.correct_facility_location(
        p_review_id            => :P5_REVIEW_ID,
        p_longitude            => :P5_LONGITUDE,
        p_latitude             => :P5_LATITUDE,
        p_district_boundary_id => :P5_DISTRICT_BOUNDARY_ID
    );
END;
