# Raw data

`rwanda.csv` is the project's deterministic extract of exactly 600 real rows
from the Rwanda Healthsites CSV downloaded from HDX on 2 December 2026. No
facility row was invented. `selection_manifest.json` records the full download
checksum, its 1,359-row count, the selected source lines and the 600-row output
checksum. `hdx_package_metadata.json` is the matching HDX package API response.

The `reference/` directory contains unchanged simplified Rwanda ADM1 and ADM2
boundary resources and their HDX metadata. Source URLs, identifiers, dates,
licences and verified checksums are recorded in
`docs/02_dataset/source_manifest.json`.

Use `python/select_project_records.py` to reproduce the 600-row extract from a
fresh copy of the full source. Do not edit the extract manually. Regenerate
derived outputs with `python/profile_dataset.py`.
