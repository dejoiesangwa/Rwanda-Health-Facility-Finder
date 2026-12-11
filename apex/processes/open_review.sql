-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- APEX page 3 process: OPEN_REVIEW
-- Point: After Submit; Server-side condition: Request = OPEN_REVIEW
-- Authorization scheme: IS_EDITOR
DECLARE
    l_review_id NUMBER;
BEGIN
    rhff_owner.pkg_secure_facility_api.open_review(
        p_facility_id => :P3_FACILITY_ID,
        p_reason_code => :P3_REASON_CODE,
        p_review_note => :P3_REVIEW_NOTE,
        p_review_id   => l_review_id
    );
    :P3_NEW_REVIEW_ID := l_review_id;
END;
