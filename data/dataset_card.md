# Lecturer-facing dataset card

The project uses the public Rwanda Healthsites CSV from the Humanitarian Data
Exchange: <https://data.humdata.org/dataset/rwanda-healthsites>.

- Publisher shown by HDX: Open Healthsite Consulting
- Licence shown by HDX: Open Database Licence (ODbL)
- Verified full download: 1,359 rows, 35 columns, 247,283 bytes
- Examination extract: exactly 600 real rows, 108,544 bytes
- Selection method: deterministic SHA-256 ranking by source UUID
- Synthetic facility rows: none
- Coordinate-bearing selected rows: 554
- Selected rows without coordinates: 46
- Selected rows without a facility name: 27

The project also uses Rwanda ADM1 and ADM2 geoBoundaries reference files to
assign coordinate-bearing records to 5 provinces and 30 districts. A record
without source coordinates receives no guessed location.

The complete provenance, checksums, field profile, limitations and appropriate
use statement are in [the complete dataset card](../docs/02_dataset/dataset_card.md).
The reproducible selection evidence is in
[`selection_manifest.json`](raw/selection_manifest.json).
