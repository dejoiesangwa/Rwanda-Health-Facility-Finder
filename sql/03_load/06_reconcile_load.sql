-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Fail unless all 600 prepared records reconcile exactly.
-- Connect as: RHFF_OWNER to the project PDB.

SET ECHO OFF
SET FEEDBACK ON
SET HEADING ON
SET LINESIZE 180
SET PAGESIZE 100
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_count PLS_INTEGER;

    PROCEDURE assert_count(
        p_query_count IN PLS_INTEGER,
        p_expected    IN PLS_INTEGER,
        p_message     IN VARCHAR2
    ) IS
    BEGIN
        IF p_query_count <> p_expected THEN
            RAISE_APPLICATION_ERROR(
                -20240,
                p_message || ' Expected ' || p_expected || ', found ' || p_query_count || '.'
            );
        END IF;
    END assert_count;
BEGIN
    SELECT COUNT(*) INTO v_count FROM stg_facility_import;
    assert_count(v_count, 600, 'Staged row count mismatch.');

    SELECT COUNT(*) INTO v_count
      FROM stg_facility_import
     WHERE load_status = 'LOADED';
    assert_count(v_count, 600, 'Loaded staging row count mismatch.');

    SELECT COUNT(*) INTO v_count
      FROM stg_facility_import
     WHERE load_status = 'REJECTED';
    assert_count(v_count, 0, 'Rejected staging row count mismatch.');

    SELECT COUNT(*) INTO v_count FROM facility;
    assert_count(v_count, 600, 'Facility row count mismatch.');

    SELECT COUNT(DISTINCT source_uuid) INTO v_count FROM facility;
    assert_count(v_count, 600, 'Distinct source UUID count mismatch.');

    SELECT COUNT(*) INTO v_count FROM province;
    assert_count(v_count, 5, 'Province row count mismatch.');

    SELECT COUNT(*) INTO v_count FROM district;
    assert_count(v_count, 30, 'District row count mismatch.');

    SELECT COUNT(*) INTO v_count
      FROM facility
     WHERE longitude IS NOT NULL AND latitude IS NOT NULL;
    assert_count(v_count, 554, 'Coordinate facility count mismatch.');

    SELECT COUNT(*) INTO v_count
      FROM facility
     WHERE district_id IS NOT NULL;
    assert_count(v_count, 554, 'District-assigned facility count mismatch.');

    SELECT COUNT(*) INTO v_count
      FROM facility
     WHERE facility_name IS NULL;
    assert_count(v_count, 27, 'Missing-name facility count mismatch.');

    SELECT COUNT(*) INTO v_count
      FROM facility facility_row
      JOIN facility_type type_row
        ON type_row.facility_type_id = facility_row.facility_type_id
     WHERE type_row.type_code = 'HOSPITAL';
    assert_count(v_count, 330, 'Hospital count mismatch.');

    SELECT COUNT(*) INTO v_count
      FROM facility facility_row
      JOIN facility_type type_row
        ON type_row.facility_type_id = facility_row.facility_type_id
     WHERE type_row.type_code = 'PHARMACY';
    assert_count(v_count, 220, 'Pharmacy count mismatch.');

    SELECT COUNT(*) INTO v_count
      FROM facility facility_row
      JOIN facility_type type_row
        ON type_row.facility_type_id = facility_row.facility_type_id
     WHERE type_row.type_code = 'CLINIC';
    assert_count(v_count, 42, 'Clinic count mismatch.');

    SELECT COUNT(*) INTO v_count
      FROM facility facility_row
      JOIN facility_type type_row
        ON type_row.facility_type_id = facility_row.facility_type_id
     WHERE type_row.type_code = 'DOCTOR';
    assert_count(v_count, 5, 'Doctor count mismatch.');

    SELECT COUNT(*) INTO v_count
      FROM facility facility_row
      JOIN facility_type type_row
        ON type_row.facility_type_id = facility_row.facility_type_id
     WHERE type_row.type_code = 'DENTIST';
    assert_count(v_count, 1, 'Dentist count mismatch.');

    SELECT COUNT(*) INTO v_count
      FROM facility facility_row
      JOIN facility_type type_row
        ON type_row.facility_type_id = facility_row.facility_type_id
     WHERE type_row.type_code = 'LABORATORY';
    assert_count(v_count, 2, 'Laboratory count mismatch.');

    SELECT COUNT(*) INTO v_count
      FROM listing_review review
      JOIN review_reason reason
        ON reason.review_reason_id = review.review_reason_id
     WHERE review.review_status = 'OPEN'
       AND reason.reason_code = 'MISSING_NAME';
    assert_count(v_count, 27, 'Missing-name review count mismatch.');

    SELECT COUNT(*) INTO v_count
      FROM listing_review review
      JOIN review_reason reason
        ON reason.review_reason_id = review.review_reason_id
     WHERE review.review_status = 'OPEN'
       AND reason.reason_code = 'MISSING_COORDINATES';
    assert_count(v_count, 46, 'Missing-coordinate review count mismatch.');

    SELECT COUNT(*) INTO v_count
      FROM listing_review
     WHERE review_status = 'OPEN';
    assert_count(v_count, 73, 'Total automatic open-review count mismatch.');

    SELECT COUNT(*) INTO v_count FROM vw_facility_directory;
    assert_count(v_count, 600, 'Directory view row count mismatch.');

    SELECT COUNT(*) INTO v_count
      FROM facility facility_row
     WHERE NOT EXISTS (
         SELECT 1 FROM facility_type
          WHERE facility_type.facility_type_id = facility_row.facility_type_id
     );
    assert_count(v_count, 0, 'Orphan facility type references found.');

    DBMS_OUTPUT.PUT_LINE('All Phase 5 reconciliation assertions passed.');
END;
/

SELECT * FROM vw_load_reconciliation;

SELECT type_code, facility_count, missing_coordinate_count
  FROM vw_facility_type_summary
 ORDER BY facility_count DESC, type_code;
