# Requirements specification

## System purpose

Rwanda Health Facility Finder organizes a public Rwanda facility dataset into
a searchable directory and a controlled listing-verification workflow. It
helps a visitor find a listing by name, type, province or district and helps an
authorized editor track incomplete or questionable records.

The prototype does not manage hospitals, patients, appointments, medicines or
clinical services. A listing is not proof that a facility is open or provides
a particular service.

## Actors

### Directory visitor

- Searches and filters facility listings.
- Views facility type, location and source-update information.
- Views a map point only when coordinates are available.
- Cannot change facility or review data.

### Directory editor

- Performs all visitor actions.
- Flags a listing with a controlled review reason.
- Records a verified correction through a PL/SQL procedure.
- Resolves or dismisses an open review with a note.
- Cannot bypass weekday, holiday, validation or audit rules.

### Database administrator

- Installs the Oracle environment and schema.
- Loads and reconciles the source data.
- Grants roles and reviews security, audit and performance evidence.

## Core use cases

| ID | Use case | Successful result |
|---|---|---|
| UC-01 | Search directory | Matching facilities appear by name, type, province or district |
| UC-02 | View listing | Facility source details, location and open-review count appear |
| UC-03 | View map | Facilities with coordinates appear as map points |
| UC-04 | Flag listing | One open review is created with a controlled reason and note |
| UC-05 | Correct listing | A validated facility field is updated through PL/SQL and audited |
| UC-06 | Close review | Review becomes resolved or dismissed with user and time recorded |
| UC-07 | Monitor quality | Dashboard shows facility and review summaries from Oracle views |
| UC-08 | Review audit evidence | Allowed and denied operations can be queried by user, date and outcome |

## Functional requirements

| ID | Requirement |
|---|---|
| FR-01 | Preserve the original download metadata and checksum, the deterministic 600-row extract and its selection evidence outside application tables. |
| FR-02 | Import only the selected prepared fields through a staging table. |
| FR-03 | Load each source UUID once and enforce a unique OpenStreetMap type/ID pair. |
| FR-04 | Resolve every current source row to one controlled facility type. |
| FR-05 | Link a facility to a district only when the prepared spatial join supplies a verified district. |
| FR-06 | Permit a facility name or coordinates to be unknown without inventing replacement values. |
| FR-07 | Search by partial facility name and exact facility type, province or district. |
| FR-08 | Show facilities without coordinates in the report but exclude them from the map. |
| FR-09 | Create reviews using active reasons and prevent a second open review for the same facility and reason. |
| FR-10 | Permit only `OPEN` to `RESOLVED` or `OPEN` to `DISMISSED` review transitions. |
| FR-11 | Require a resolution note, closing user and closing timestamp for closed reviews. |
| FR-12 | Apply verified corrections only through the PL/SQL package and retain old/new values in the audit log. |
| FR-13 | Apply automatic review candidates only to missing name, missing coordinates, missing type or coordinates outside reference boundaries. |
| FR-14 | Do not automatically create reviews for missing street address because 589 selected source rows lack one. |
| FR-15 | Calculate dashboard values from database views rather than stored summary numbers. |
| FR-16 | Enforce configured weekday and public-holiday editing restrictions. |
| FR-17 | Record both allowed and denied modification attempts with the Oracle session user. |
| FR-18 | Route APEX modifications through PL/SQL APIs rather than direct table DML. |

## Non-functional requirements

| ID | Requirement |
|---|---|
| NFR-01 | The design must remain small enough to explain table-by-table during the examination. |
| NFR-02 | Installation, loading and tests must be reproducible from ordered repository scripts. |
| NFR-03 | No database password, wallet or private credential may be committed. |
| NFR-04 | Source, staged, accepted and rejected row counts must reconcile. |
| NFR-05 | Search and dashboard queries must use documented indexes and complete promptly for 600 source records on the examination environment. |
| NFR-06 | Missing data must remain distinguishable from a real zero or a verified value. |
| NFR-07 | The interface must remain usable without the optional map; report filters are the primary search method. |
| NFR-08 | Database errors shown in APEX must be understandable without exposing internal SQL or credentials. |
| NFR-09 | The application must not contain patient or personal medical information. |
| NFR-10 | The APEX application export and all database source code must be versioned in Git. |

## Acceptance boundary

The project is successful when a fresh installation can load the verified
records, search them, flag one listing, apply a permitted correction, close the
review and show the audit result. Real-time facility operation, emergency
routing and clinical-service verification are outside acceptance.
