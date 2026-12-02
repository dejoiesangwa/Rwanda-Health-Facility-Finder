# Decision log

| ID | Date | Decision | Reason | Status |
|---|---|---|---|---|
| D-001 | 2026-12-02 | Use the title **Rwanda Health Facility Finder** | This is the topic submitted for lecturer approval | Locked |
| D-002 | 2026-12-02 | Keep the system to directory search and listing verification | Clear purpose and manageable examination scope | Locked |
| D-003 | 2026-12-02 | Use the HDX Rwanda Healthsites source proposed by the student | Public Rwanda-focused dataset with more than the required minimum reported | Verify in Build Phase 2 |
| D-004 | 2026-12-02 | Use Oracle Database, SQL and PL/SQL as the core | Required course technology and assessment focus | Locked |
| D-005 | 2026-12-02 | Use Oracle APEX for the interface | Direct Oracle integration and a simpler demo than a separate web stack | Locked |
| D-006 | 2026-12-02 | Use Python only if it materially helps profile or load data | Keeps PL/SQL central and avoids unnecessary technology | Locked |
| D-007 | 2026-12-02 | Never infer missing facility facts | Protects data accuracy and makes cleaning rules defensible | Locked |
| D-008 | 2026-12-02 | Preserve the raw download unchanged and load through staging | Supports reproducibility and auditability | Locked |
| D-009 | 2026-12-02 | Push one verified milestone after every internal build phase | Keeps the submitted repository reviewable and recoverable | Locked |

## Open decisions

- Final PDB, schema and application-user names, subject to Oracle limits and
  lecturer naming rules
- Exact locality model, subject to verified dataset fields
- Coordinate validation boundaries and duplicate rules
- Whether the APEX map is reliable enough to include in the final demo
- Exact status values and permitted review-state transitions
