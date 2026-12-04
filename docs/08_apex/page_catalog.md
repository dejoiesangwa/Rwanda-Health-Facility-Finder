# APEX page catalog

| Page | Audience | Main purpose | Database contract |
|---:|---|---|---|
| 1 Overview | Visitor and editor | KPI cards and three summaries | KPI, directory and review views |
| 2 Facility Directory | Visitor and editor | Search 600 listings | Directory and LOV views |
| 3 Facility Details | Visitor; editor action | Inspect one listing and flag an issue | Directory/review views; secure `OPEN_REVIEW` |
| 4 Map | Visitor and editor | Plot 554 coordinate-ready listings | Directory view only |
| 5 Review Queue | Editor | Correct and close reviews | Review/LOV views; four secure API procedures |

The app has one role-specific authorization scheme, `IS_EDITOR`. It does not
own tables, issue direct DML, run dynamic SQL or store credentials.
