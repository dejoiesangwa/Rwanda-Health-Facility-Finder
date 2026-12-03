# Executable Oracle tests

After the complete Phase 5 load:

1. connect as `RHFF_OWNER` and run `01_test_constraints.sql`;
2. connect as `RHFF_APP` and run `02_test_app_view_access.sql`; and
3. reconnect as `RHFF_OWNER` and run `03_test_load_counts.sql`.

The constraint tests create clearly labelled test rows only inside a
transaction and roll them back. The 600 real facility rows remain unchanged.
