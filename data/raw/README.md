# Raw data

`rwanda.csv` is the unchanged Rwanda Healthsites CSV downloaded from HDX on
2 December 2026. `hdx_package_metadata.json` is the matching HDX package API
response captured on the same date.

The `reference/` directory contains unchanged simplified Rwanda ADM1 and ADM2
boundary resources and their HDX metadata. Source URLs, identifiers, dates,
licences and verified checksums are recorded in
`docs/02_dataset/source_manifest.json`.

Do not edit these files. Regenerate derived outputs with
`python/profile_dataset.py`.
