# Research log

| Date | Question | Source checked | Decision |
|---|---|---|---|
| 2 Dec 2026 | Is the dataset real and Rwanda-specific? | HDX Rwanda Healthsites page and API metadata | Use the verified HDX CSV as the primary source. |
| 2 Dec 2026 | How can the project remain manageable? | Full CSV profile and lecturer scope | Use a deterministic 600-row extract without generating fictional facilities. |
| 2 Dec 2026 | Can province and district filters be supported? | Source profile and geoBoundaries ADM1/ADM2 files | Spatially join only the 554 rows with coordinates. |
| 3 Dec 2026 | Which columns are required? | Data profile and problem objectives | Keep identifiers, name, type, location, coordinates, completeness and source timestamp in the core model. |
| 3 Dec 2026 | How should edits be controlled? | Lecturer PL/SQL and security requirements | Put all modifications behind typed PL/SQL packages with audit evidence. |
| 4 Dec 2026 | Does the full system work in Oracle? | Oracle XE 21c execution and regression tests | Record the 600 / 554 / 27 / 73 baseline and repair three Oracle-only defects. |
| 5 Dec 2026 | What is the final innovation? | Lecturer Phase VII brief and installed APEX 24.2 | Use a small live APEX directory that reads secured views and calls the secure PL/SQL facade. |

Full source details and limitations are maintained in the dataset card and
foundation decision log.
