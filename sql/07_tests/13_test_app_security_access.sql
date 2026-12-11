-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Confirm RHFF_APP can use only the secure API and approved views.
-- Connect as: RHFF_APP after Phase 7 owner tests.

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
    v_count NUMBER;
BEGIN
    v_count := rhff_owner.pkg_secure_facility_api.get_open_review_count;
    IF v_count < 0 THEN
        RAISE_APPLICATION_ERROR(-20840, 'Secure API returned an invalid count.');
    END IF;

    SELECT COUNT(*) INTO v_count FROM rhff_owner.vw_audit_activity;
    IF v_count < 0 THEN
        RAISE_APPLICATION_ERROR(-20841, 'Approved audit view returned an invalid count.');
    END IF;

    BEGIN
        EXECUTE IMMEDIATE
            'BEGIN :result := rhff_owner.pkg_facility_directory.get_open_review_count; END;'
            USING OUT v_count;
        RAISE_APPLICATION_ERROR(-20842, 'RHFF_APP bypassed the secure facade.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE NOT IN (-6550, -1031, -942) THEN
                RAISE;
            END IF;
    END;

    BEGIN
        EXECUTE IMMEDIATE
            'BEGIN rhff_owner.pkg_rhff_security.clear_test_clock; END;';
        RAISE_APPLICATION_ERROR(-20843, 'RHFF_APP accessed security test controls.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE NOT IN (-6550, -1031, -942) THEN
                RAISE;
            END IF;
    END;

    BEGIN
        EXECUTE IMMEDIATE
            'UPDATE rhff_owner.facility SET facility_name = facility_name WHERE 1 = 0';
        RAISE_APPLICATION_ERROR(-20844, 'RHFF_APP received direct table update access.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE NOT IN (-1031, -942) THEN
                RAISE;
            END IF;
    END;

    BEGIN
        EXECUTE IMMEDIATE
            'SELECT COUNT(*) FROM rhff_owner.audit_log'
            INTO v_count;
        RAISE_APPLICATION_ERROR(-20845, 'RHFF_APP queried AUDIT_LOG directly.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE NOT IN (-1031, -942) THEN
                RAISE;
            END IF;
    END;

    DBMS_OUTPUT.PUT_LINE('RHFF_APP least-privilege and secure-facade tests passed.');
END;
/
