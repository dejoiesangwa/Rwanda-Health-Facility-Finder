# Repository conventions

## File and object naming

- Repository folders and documentation use lowercase `snake_case` where
  practical.
- Oracle objects use uppercase singular names in documentation and unquoted
  identifiers in SQL.
- Ordered SQL filenames begin with a two-digit execution number, for example
  `01_create_tables.sql`.
- Primary keys use `<entity>_id`; foreign keys repeat the referenced key name.
- Constraints receive explicit names with `pk_`, `fk_`, `uq_` or `ck_`
  prefixes.

Final object names are approved during database design before DDL is written.

## SQL script rules

- Scripts state the intended connected user.
- Installation scripts avoid embedding passwords.
- Destructive cleanup is isolated from installation and clearly labelled.
- DDL, data loading, PL/SQL, security and tests remain in separate ordered
  directories.
- Tests include expected success or expected failure descriptions.

## Data rules

- `data/raw/` contains the immutable, attributable 600-record project extract,
  full-source checksum evidence and selection manifest.
- `data/processed/` contains reproducible derived data only.
- Every transformation is documented; no missing facility fact is invented.
- Dataset counts, rejected records and load counts must reconcile.

## Git rules

- Every internal build phase ends in a reviewed milestone commit and push.
- Commit messages use the form `phase N: concise outcome`.
- Generated secrets, credentials, Oracle wallets and environment files are
  never committed.
- Force-pushing the submitted branch is not part of the workflow.
- Unrelated files are not included in phase commits.

## Documentation rules

- Claims distinguish proposed, implemented and verified behavior.
- Screenshots and test results name the script or workflow that produced them.
- The requirements traceability matrix is updated whenever evidence changes.
- External data and documentation receive source and licence attribution.
