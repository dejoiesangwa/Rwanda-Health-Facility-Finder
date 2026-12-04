# PL/SQL business logic

Build Phase 6 provides one explainable package rather than many disconnected
programs. Run `install_plsql.sql` as `RHFF_OWNER` after the Phase 5 load.

## Public API

- `open_review` validates a facility, active reason and note.
- `correct_facility_name`, `correct_facility_type` and
  `correct_facility_location` are typed correction procedures.
- `close_review` permits only `OPEN` to `RESOLVED` or `DISMISSED`.
- `get_facility_display_name` and `get_open_review_count` are reusable
  functions.
- `print_open_reviews` demonstrates a parameterized explicit cursor.
- `sync_missing_data_reviews` demonstrates `BULK COLLECT` and `FORALL`.

The package uses definer rights, contains no dynamic SQL and grants execution
only to `RHFF_EDITOR_ROLE`. It writes allowed audit rows in the caller's
transaction. It deliberately does not commit: APEX or the demonstration script
decides whether to commit or roll back.

Phase 7 will add editing-hour/public-holiday restrictions, denied-attempt
autonomous logging and DML triggers. Phase 6 does not claim those controls yet.

`VW_FACILITY_ANALYTICS` demonstrates `COUNT`, `AVG` and `DENSE_RANK` window
functions without storing summary values.
