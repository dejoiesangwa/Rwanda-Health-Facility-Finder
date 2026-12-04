# Listing-review workflow

## Candidate identification

The import and dashboard may identify a listing as a review candidate when it
has one of these conditions:

- missing facility name;
- missing coordinates;
- missing or unknown facility type; or
- coordinates outside the downloaded Rwanda reference boundaries.

A candidate is not automatically a confirmed error. An editor still opens the
review and supplies a note. Missing street address remains a manual reason
because automatically opening 589 address reviews would make the prototype
unmanageable.

## Review lifecycle

| Current status | Permitted action | New status |
|---|---|---|
| No review | Flag the listing | `OPEN` |
| `OPEN` | Record a verified correction | `OPEN` |
| `OPEN` | Confirm the issue was corrected | `RESOLVED` |
| `OPEN` | Confirm no change is required | `DISMISSED` |
| `RESOLVED` | None through ordinary workflow | Terminal |
| `DISMISSED` | None through ordinary workflow | Terminal |

## Flagging a listing

The editor selects a facility, an active reason and a note. The secure PL/SQL
facade checks the editing schedule before the core package checks the facility,
reason and duplicate-open-review rule.
It creates the review and writes an allowed audit entry. A denied attempt is
logged separately.

## Recording a correction

The correction API accepts a review ID through one of three typed procedures.
This avoids dynamic SQL while supporting these fields:

- facility name;
- facility type;
- longitude and latitude together; and
- district when a verified coordinate mapping is available.

`correct_facility_name`, `correct_facility_type` and
`correct_facility_location` validate and apply their typed values. The audit
entry preserves the old and new values. The review remains open until the
editor explicitly closes it.

## Closing a review

The editor chooses `RESOLVED` or `DISMISSED` and provides a resolution note.
PL/SQL records the current Oracle session user and timestamp. Terminal reviews
are read-only in APEX.

## Demonstration sequence

1. Search for a facility.
2. Flag it with a controlled reason.
3. Show the open review and allowed audit record.
4. Record a permitted correction when needed.
5. Resolve or dismiss the review.
6. Show the updated dashboard count and terminal review details.
