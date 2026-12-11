-- Student: Sangwa De Joie (20251SEN209), Group C
-- Project: Rwanda Health Facility Finder
-- Purpose: Validate, normalize, load, report and reconcile the staged data.
-- Connect as: RHFF_OWNER after the Python loader has staged exactly 600 rows.

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

PROMPT === Phase 5 normalized data load ===

@@03_load/01_seed_lookup_data.sql
@@03_load/02_validate_staging.sql
@@03_load/03_load_locations.sql
@@03_load/04_load_facilities.sql
@@03_load/05_create_review_candidates.sql
@@06_views/install_base_views.sql
@@03_load/06_reconcile_load.sql
@@03_load/07_gather_statistics.sql

PROMPT Phase 5 load and reconciliation completed.
