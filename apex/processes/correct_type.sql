-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- APEX page 5 process: CORRECT_TYPE
-- Point: After Submit; Server-side condition: Request = CORRECT_TYPE
-- Authorization scheme: IS_EDITOR
BEGIN
    rhff_owner.pkg_secure_facility_api.correct_facility_type(
        p_review_id     => :P5_REVIEW_ID,
        p_new_type_code => :P5_NEW_TYPE_CODE
    );
END;
