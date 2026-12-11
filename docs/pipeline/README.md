# Data pipeline

The Phase 10 diagram presents the complete project in eight stages:

1. Source: HDX links, ODbL licence, 1,359-row source and 600-row extract.
2. Quality and design: profiling, missing-value decisions, normalization, ERD and dictionary.
3. Oracle environment: `XEPDB1`, project users, roles and tablespaces.
4. Clean and load: Python CSV transport followed by Oracle validation and normalization.
5. PL/SQL logic: typed procedures, functions, packages, cursors, bulk processing and analytics.
6. Security and audit: schedule and holiday rules, triggers, roles and injection-safe values.
7. Innovation: live Oracle APEX pages over views and the secure PL/SQL facade.
8. Results: 600 facilities, 554 coordinates, 27 missing names, 73 open reviews and passing tests.

`data_pipeline.drawio` is the editable diagrams.net source.
`data_pipeline.png` is the published image used on presentation slide 9.
