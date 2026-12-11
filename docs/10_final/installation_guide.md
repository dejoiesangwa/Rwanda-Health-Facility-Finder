# Installation guide

1. Install Oracle XE 21c, Oracle APEX 24.2 and ORDS 26.3.1.
2. Confirm that `XEPDB1` is open and run `sql/00_environment/install_existing_pdb.sql` as a DBA.
3. Connect as `RHFF_OWNER` and run `sql/install_phase5_structure.sql`.
4. Install `python/requirements-oracle.txt`, set credentials outside Git and run `python/load_oracle.py` against the prepared CSV.
5. Run `sql/run_phase5_load.sql`, `sql/04_plsql/install_plsql.sql`, `sql/05_security/install_security.sql` and `sql/install_phase8_apex_support.sql`.
6. Run the Phase 9 owner and application test suites.
7. Import the APEX export from `innovation/source/` and associate it with `RHFF_APP`.

Passwords, cookies and wallet files must remain outside the repository.
