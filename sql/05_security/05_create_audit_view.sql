-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Expose approved audit evidence without granting table access.
-- Connect as: RHFF_OWNER.

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE VIEW vw_audit_activity AS
SELECT audit_id,
       event_timestamp,
       db_username,
       action_name,
       object_name,
       record_key,
       outcome,
       reason_text,
       old_values,
       new_values
  FROM audit_log;

PROMPT VW_AUDIT_ACTIVITY created.
