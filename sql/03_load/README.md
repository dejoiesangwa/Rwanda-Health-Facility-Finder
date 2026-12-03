# Validation, normalization and load

Run these scripts only after the Python utility has inserted exactly 600 rows
into `STG_FACILITY_IMPORT`.

The ordered load:

1. seeds controlled facility types and review reasons;
2. validates text fields and records rejection messages;
3. normalizes five provinces and thirty districts;
4. maps and merges all valid facilities;
5. creates transparent reviews for approved quality flags;
6. creates the base reporting views;
7. gathers optimizer statistics; and
8. fails unless every documented count reconciles.

The current verified extract is expected to load 600 facilities with zero
rejections. Missing names and coordinates are valid nullable conditions, not
load errors.
