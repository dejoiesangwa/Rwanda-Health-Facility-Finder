# Open Database Licence notice

The data files in this directory include information from the following open
databases:

1. **Rwanda Healthsites**, published through the Humanitarian Data Exchange by
   Open Healthsite Consulting and identified by HDX as available under the Open
   Database Licence (ODbL).
2. **Rwanda - Subnational Administrative Boundaries**, published by
   geoBoundaries through the Humanitarian Data Exchange and identified by HDX
   as available under the Open Database Licence (ODbL).

Licence text: <https://opendatacommons.org/licenses/odbl/1-0/>

Source pages:

- <https://data.humdata.org/dataset/rwanda-healthsites>
- <https://data.humdata.org/dataset/geoboundaries-admin-boundaries-for-rwanda>

The project preserves the downloaded source files and metadata. The prepared
derivative trims surrounding whitespace, adds traceable quality flags and uses
a documented point-in-polygon algorithm to attach province and district names
to facility coordinates. The transformation method is published in
`python/profile_dataset.py` and `docs/02_dataset/cleaning_plan.md`.

This notice is provided for attribution and licence compliance. It is not legal
advice.
