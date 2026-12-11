-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Seed controlled facility types and review reasons.
-- Connect as: RHFF_OWNER to the project PDB.

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

MERGE INTO facility_type target
USING (
    SELECT 'HOSPITAL' type_code, 'Hospital' type_name FROM dual UNION ALL
    SELECT 'PHARMACY', 'Pharmacy' FROM dual UNION ALL
    SELECT 'CLINIC', 'Clinic' FROM dual UNION ALL
    SELECT 'DOCTOR', 'Doctor' FROM dual UNION ALL
    SELECT 'DENTIST', 'Dentist' FROM dual UNION ALL
    SELECT 'LABORATORY', 'Laboratory' FROM dual UNION ALL
    SELECT 'ALTERNATIVE_CARE', 'Alternative Care' FROM dual UNION ALL
    SELECT 'PHYSIOTHERAPY', 'Physiotherapy' FROM dual UNION ALL
    SELECT 'OTHER', 'Other / Needs Review' FROM dual
) source
ON (target.type_code = source.type_code)
WHEN MATCHED THEN UPDATE SET
    target.type_name = source.type_name,
    target.is_active = 'Y'
WHEN NOT MATCHED THEN INSERT (
    facility_type_id, type_code, type_name, is_active
) VALUES (
    seq_facility_type.NEXTVAL, source.type_code, source.type_name, 'Y'
);

MERGE INTO review_reason target
USING (
    SELECT 'MISSING_NAME' reason_code, 'Missing facility name' reason_name, 'Y' automatic_candidate FROM dual UNION ALL
    SELECT 'MISSING_COORDINATES', 'Missing coordinates', 'Y' FROM dual UNION ALL
    SELECT 'MISSING_TYPE', 'Missing or unknown facility type', 'Y' FROM dual UNION ALL
    SELECT 'OUTSIDE_BOUNDARY', 'Coordinates outside Rwanda boundary', 'Y' FROM dual UNION ALL
    SELECT 'INCOMPLETE_ADDRESS', 'Incomplete street address', 'N' FROM dual UNION ALL
    SELECT 'POSSIBLE_DUPLICATE', 'Possible duplicate listing', 'N' FROM dual UNION ALL
    SELECT 'INCORRECT_NAME', 'Possibly incorrect facility name', 'N' FROM dual UNION ALL
    SELECT 'INCORRECT_TYPE', 'Possibly incorrect facility type', 'N' FROM dual UNION ALL
    SELECT 'INCORRECT_LOCATION', 'Possibly incorrect location', 'N' FROM dual UNION ALL
    SELECT 'OTHER_DATA_ISSUE', 'Other data-quality issue', 'N' FROM dual
) source
ON (target.reason_code = source.reason_code)
WHEN MATCHED THEN UPDATE SET
    target.reason_name = source.reason_name,
    target.automatic_candidate = source.automatic_candidate,
    target.is_active = 'Y'
WHEN NOT MATCHED THEN INSERT (
    review_reason_id, reason_code, reason_name, automatic_candidate, is_active
) VALUES (
    seq_review_reason.NEXTVAL,
    source.reason_code,
    source.reason_name,
    source.automatic_candidate,
    'Y'
);

COMMIT;

PROMPT Controlled lookup data seeded.
