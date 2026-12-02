# Dataset verification and preparation

Build Phase 2 verifies the real source files, preserves them unchanged and
creates reproducible profiling and preparation outputs.

## Main artifacts

- `dataset_card.md` — provenance, licensing, intended use and limitations
- `source_manifest.json` — download URLs, resource identifiers and checksums
- `profile_summary.json` — machine-readable profile and quality statistics
- `column_profile.csv` — completeness and cardinality by source column
- `category_frequencies.csv` — frequencies for selected categorical fields
- `quality_flag_summary.csv` — counts of deterministic review flags
- `data_quality_report.md` — plain-language interpretation of the profile
- `cleaning_plan.md` — approved transformations and prohibited assumptions

## Reproduce the outputs

From the repository root, run:

```powershell
python python/profile_dataset.py `
  --input data/raw/rwanda.csv `
  --adm1 data/raw/reference/geoBoundaries-RWA-ADM1_simplified.geojson `
  --adm2 data/raw/reference/geoBoundaries-RWA-ADM2_simplified.geojson `
  --report-dir docs/02_dataset `
  --prepared-output data/processed/rwanda_healthsites_prepared.csv
```

The script uses only the Python standard library. It validates the expected
source schema before writing outputs. It does not modify the raw source files.

Run the verification suite after regeneration:

```powershell
python -m unittest tests/test_profile_dataset.py
python tests/verify_phase2.py
```
