-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- APEX page 5 process: CLOSE_REVIEW
-- Point: After Submit; Server-side condition: Request = CLOSE_REVIEW
-- Authorization scheme: IS_EDITOR
BEGIN
    rhff_owner.pkg_secure_facility_api.close_review(
        p_review_id       => :P5_REVIEW_ID,
        p_new_status      => :P5_NEW_STATUS,
        p_resolution_note => :P5_RESOLUTION_NOTE
    );
END;
