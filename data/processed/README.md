# Processed data

`rwanda_healthsites_prepared.csv` is a reproducible derivative created by
`python/profile_dataset.py`. It contains all 1,359 source rows, the original 35
fields with surrounding whitespace removed, source row numbers, derived
province and district fields, the location method and transparent quality
flags.

The transformation is documented in `docs/02_dataset/cleaning_plan.md`.
Missing facility facts are not invented, and the prepared file does not replace
the raw evidence.
