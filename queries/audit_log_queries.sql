-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Final demonstration queries for approved audit evidence.

SET LINESIZE 220
SET PAGESIZE 100

SELECT audit_id,
       event_timestamp,
       db_username,
       action_name,
       object_name,
       record_key,
       outcome,
       reason_text
  FROM rhff_owner.vw_audit_activity
 ORDER BY audit_id DESC
 FETCH FIRST 20 ROWS ONLY;

SELECT outcome, COUNT(*) AS event_count
  FROM rhff_owner.vw_audit_activity
 GROUP BY outcome
 ORDER BY outcome;
