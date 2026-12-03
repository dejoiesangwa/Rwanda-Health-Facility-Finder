# Normalized schema

Run `install_schema.sql` as `RHFF_OWNER` in a clean project schema. It creates
the eight application tables approved in Phase 3, eight explicit surrogate-key
sequences, named constraints and search/relationship indexes.

The schema deliberately implements only two cascading referential actions:

- deleting a district sets `FACILITY.district_id` to null; and
- deleting a facility cascades to its `LISTING_REVIEW` rows.

Application deletion is not an ordinary user workflow. Those actions will be
tested in a controlled transaction and rolled back.

The schema installer is intentionally not destructive or silently idempotent.
If a clean reinstall is required, use the separately guarded Phase 5 cleanup
script from the repository root, then rerun the installer.
