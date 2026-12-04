# PL/SQL API reference

Package: `RHFF_OWNER.PKG_FACILITY_DIRECTORY`

The package uses `AUTHID DEFINER`. At the Phase 6 checkpoint,
`RHFF_EDITOR_ROLE` receives `EXECUTE`, while the application user has no direct
update privilege on core tables. Phase 7 revokes that core grant and exposes
the same application operations only through `PKG_SECURE_FACILITY_API`.

## Workflow procedures

| Procedure | Purpose | Main validation |
|---|---|---|
| `open_review` | Open one controlled review and return its ID | Existing facility, active reason, nonblank note, no duplicate open pair |
| `correct_facility_name` | Correct a listing name | Open review and nonblank name up to 200 characters |
| `correct_facility_type` | Change the controlled facility type | Open review and active type code |
| `correct_facility_location` | Change or clear coordinates and district | Open review, coordinate pair/ranges and known optional boundary ID |
| `close_review` | Resolve or dismiss an open review | Terminal status and nonblank resolution note |

The three correction procedures are typed rather than one dynamic field/value
procedure. This removes dynamic SQL and makes the validation easy to explain.

## Functions

| Function | Result |
|---|---|
| `get_facility_display_name` | Stored name or `Name missing`; it does not update null data |
| `get_open_review_count` | Open reviews for one facility, or the whole database when the argument is null |

## Required PL/SQL demonstrations

`print_open_reviews` uses a parameterized explicit cursor and `DBMS_OUTPUT`.
`sync_missing_data_reviews` uses `BULK COLLECT` and `FORALL` to insert any
missing name/coordinate candidates that have never received the corresponding
review.

Every modifying procedure establishes a savepoint and restores it on failure.
No public subprogram commits. The caller can combine actions into one unit and
choose `COMMIT` or `ROLLBACK`.

Allowed changes write to `AUDIT_LOG` inside that same transaction. Phase 7 will
add denied-attempt autonomous logging and editing-time enforcement.
