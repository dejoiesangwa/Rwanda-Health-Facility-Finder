# Executable Oracle tests

After the complete Phase 5 load:

1. connect as `RHFF_OWNER` and run `01_test_constraints.sql`;
2. connect as `RHFF_APP` and run `02_test_app_view_access.sql`; and
3. reconnect as `RHFF_OWNER` and run `03_test_load_counts.sql`.

The constraint tests create clearly labelled test rows only inside a
transaction and roll them back. The 600 real facility rows remain unchanged.

After Phase 6 installation:

1. connect as `RHFF_OWNER` and run `sql/run_phase6_owner_tests.sql`; then
2. connect as `RHFF_APP` and run `08_test_app_package_access.sql`.

The Phase 6 owner tests also use savepoints and caller rollbacks. They cover a
successful workflow, invalid operations, bulk processing, the explicit cursor,
window analytics and transaction ownership without changing the 600-row load.

After Phase 7 installation:

1. connect as `RHFF_OWNER` and run `sql/run_phase7_owner_tests.sql`; then
2. connect as `RHFF_APP` and run `13_test_app_security_access.sql`.

The denied-operation test intentionally leaves one autonomous `DENIED` audit
row. Other Phase 7 test data is rolled back.
