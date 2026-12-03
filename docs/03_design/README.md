# Database analysis and design

Build Phase 3 converts the verified dataset findings into a small Oracle design
that is ready for implementation.

## Design artifacts

- `requirements_specification.md` — actors, use cases and requirements
- `business_rules.md` — enforceable data and workflow rules
- `review_workflow.md` — listing-review lifecycle and correction behavior
- `normalization.md` — UNF through third normal form analysis
- `data_dictionary.md` — planned Oracle tables, columns and constraints
- `source_to_target_mapping.md` — selected source fields and type mapping
- `dashboard_specification.md` — Oracle APEX pages, views and demonstration
- `erd.md` — rendered Mermaid ERD with design notes
- `erd.mmd` — standalone Mermaid source

The design deliberately separates three layers:

1. The unchanged raw files remain evidence in `data/raw/`.
2. A reduced staging contract imports only fields needed by the application.
3. Eight normalized application tables support search, review, restrictions
   and auditing.

No Oracle objects are created in this phase. Build Phase 4 will translate this
approved design into environment scripts, and Build Phase 5 will implement the
schema and loading pipeline.
