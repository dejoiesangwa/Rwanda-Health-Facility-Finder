# Business rules

## Source and loading

| ID | Rule |
|---|---|
| BR-01 | Source metadata, checksums and the deterministic raw project extract are immutable evidence and are never updated by Oracle or APEX. |
| BR-02 | `source_uuid` uniquely identifies a source facility record. |
| BR-03 | The pair `osm_type` and `osm_id` must also be unique. |
| BR-04 | A load must reconcile source, staged, accepted and rejected counts. |
| BR-05 | Surrounding whitespace may be removed, but source spelling and capitalization are not silently corrected. |
| BR-06 | Unknown source type values map to `OTHER` and create a review candidate; they do not stop the whole load. |

## Facility data

| ID | Rule |
|---|---|
| BR-07 | Every facility has one active facility type. |
| BR-08 | A facility name may be null; a null name creates a missing-name review candidate. |
| BR-09 | Longitude and latitude are either both null or both present. |
| BR-10 | Longitude must be between -180 and 180 and latitude between -90 and 90. |
| BR-11 | A facility has zero or one district. A null district is permitted when coordinates are missing or cannot be matched. |
| BR-12 | Province is obtained through district and is not repeated in the facility table. |
| BR-13 | Source completeness is stored as a value from 0 through 100; it does not prove real-world verification. |
| BR-14 | A source changeset timestamp records mapping activity, not confirmed facility operation. |
| BR-15 | Repeated names or coordinates are review signals, not automatic duplicates. |

## Review workflow

| ID | Rule |
|---|---|
| BR-16 | A review belongs to exactly one facility and one active review reason. |
| BR-17 | Only one `OPEN` review may exist for the same facility and reason. |
| BR-18 | A new review requires a nonblank note explaining what must be checked. |
| BR-19 | Valid review statuses are `OPEN`, `RESOLVED` and `DISMISSED`. |
| BR-20 | The only permitted transitions are `OPEN` to `RESOLVED` and `OPEN` to `DISMISSED`. |
| BR-21 | A closed review requires `resolution_note`, `closed_by` and `closed_at`. |
| BR-22 | A closed review cannot be reopened or edited through the ordinary application workflow. |
| BR-23 | Missing street address is available as a manual reason but is not automatically opened for 589 records. |
| BR-24 | A verified correction must reference an open review and pass field-specific validation before the facility changes. |

## Security and audit

| ID | Rule |
|---|---|
| BR-25 | Visitors have read-only access through approved views. |
| BR-26 | Editors call package procedures; they do not receive direct update or delete privileges on core tables. |
| BR-27 | Restricted modifications are allowed Monday–Friday from 08:00 inclusive to 17:00 exclusive in `Africa/Kigali`, and denied on an active public holiday. |
| BR-28 | Allowed and denied attempts record timestamp, database user, action, object, record key, outcome and reason. |
| BR-29 | Denied-attempt logging survives the rejected business transaction using the required autonomous transaction design. |
| BR-30 | Facility deletion is not part of the ordinary interface. Referential delete behavior is demonstrated in controlled tests. |

## Referential actions planned for Phase 5

- Province to district: no action.
- District to facility: `ON DELETE SET NULL`.
- Facility type to facility: no action.
- Facility to listing review: `ON DELETE CASCADE`.
- Review reason to listing review: no action.

These relationships provide the required referential-action examples without
making deletion a normal user operation.
