# Decision log

| ID | Date | Decision | Reason | Status |
|---|---|---|---|---|
| D-001 | 2026-12-02 | Use the title **Rwanda Health Facility Finder** | This is the topic submitted for lecturer approval | Locked |
| D-002 | 2026-12-02 | Keep the system to directory search and listing verification | Clear purpose and manageable examination scope | Locked |
| D-003 | 2026-12-02 | Use the HDX Rwanda Healthsites source proposed by the student | Verified public Rwanda-focused CSV with 1,359 records and ODbL metadata | Verified |
| D-004 | 2026-12-02 | Use Oracle Database, SQL and PL/SQL as the core | Required course technology and assessment focus | Locked |
| D-005 | 2026-12-02 | Use Oracle APEX for the interface | Direct Oracle integration and a simpler demo than a separate web stack | Locked |
| D-006 | 2026-12-02 | Use Python only if it materially helps profile or load data | Keeps PL/SQL central and avoids unnecessary technology | Locked |
| D-007 | 2026-12-02 | Never infer missing facility facts | Protects data accuracy and makes cleaning rules defensible | Locked |
| D-008 | 2026-12-02 | Preserve the raw download unchanged and load through staging | Supports reproducibility and auditability | Locked |
| D-009 | 2026-12-02 | Push one verified milestone after every internal build phase | Keeps the submitted repository reviewable and recoverable | Locked |
| D-010 | 2026-12-02 | Use verified geoBoundaries ADM1 and ADM2 files for location enrichment | The primary CSV has usable coordinates but almost no locality text | Locked |
| D-011 | 2026-12-02 | Keep all source rows and flag incomplete listings instead of deleting them | Incomplete records are central to the listing-review workflow | Locked |
| D-012 | 2026-12-02 | Leave the 105 records without coordinates geographically unassigned | Assigning a district without source evidence would invent data | Locked |

## Open decisions

- Final PDB, schema and application-user names, subject to Oracle limits and
  lecturer naming rules
- Exact normalized locality relationships, using the verified province and district enrichment
- Coordinate validation boundaries and duplicate rules
- Whether the APEX map is reliable enough to include in the final demo
- Exact status values and permitted review-state transitions
