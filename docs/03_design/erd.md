# Entity-relationship diagram

```mermaid
erDiagram
    direction LR

    PROVINCE ||--|{ DISTRICT : contains
    DISTRICT o|--o{ FACILITY : locates
    FACILITY_TYPE ||--o{ FACILITY : classifies
    FACILITY ||--o{ LISTING_REVIEW : receives
    REVIEW_REASON ||--o{ LISTING_REVIEW : explains

    PROVINCE {
        number province_id PK
        string province_code UK
        string province_name UK
    }

    DISTRICT {
        number district_id PK
        number province_id FK
        string district_name
        string boundary_id UK
    }

    FACILITY_TYPE {
        number facility_type_id PK
        string type_code UK
        string type_name UK
        string is_active
    }

    FACILITY {
        number facility_id PK
        string source_uuid UK
        number osm_id
        string osm_type
        string facility_name
        number facility_type_id FK
        number district_id FK
        decimal longitude
        decimal latitude
        datetime source_updated_at
    }

    REVIEW_REASON {
        number review_reason_id PK
        string reason_code UK
        string reason_name
        string automatic_candidate
        string is_active
    }

    LISTING_REVIEW {
        number review_id PK
        number facility_id FK
        number review_reason_id FK
        string review_status
        string review_note
        string opened_by
        datetime opened_at
        string resolution_note
        string closed_by
        datetime closed_at
    }

    HOLIDAY {
        number holiday_id PK
        date holiday_date UK
        string holiday_name
        string is_active
    }

    AUDIT_LOG {
        number audit_id PK
        datetime event_timestamp
        string db_username
        string action_name
        string object_name
        string record_key
        string outcome
        string reason_text
        text old_values
        text new_values
    }
```

## Relationship interpretation

- One province contains one or more districts; every district belongs to one
  province.
- A district can locate zero or many facilities; a facility can have zero or
  one district because 105 current records have no source coordinates.
- Every facility has exactly one facility type; a type can classify zero or
  many facilities.
- A facility can receive zero or many reviews; every review belongs to one
  facility.
- A reason can explain zero or many reviews; every review has one reason.
- `HOLIDAY` and `AUDIT_LOG` are standalone technical tables. PL/SQL uses the
  holiday calendar to restrict DML, and the audit table intentionally avoids a
  business foreign key so denied logs can survive rollback.

The ERD shows the core application tables. The intentionally unnormalized
`STG_FACILITY_IMPORT` loading table is documented separately in the data
dictionary and omitted to keep the relationship model readable.
