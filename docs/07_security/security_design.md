# Security design

## Two-layer API

```text
RHFF_APP
   |
   | EXECUTE through RHFF_EDITOR_ROLE
   v
PKG_SECURE_FACILITY_API
   |-- checks Rwanda-time schedule and active holidays
   |-- logs every denial autonomously
   v
PKG_FACILITY_DIRECTORY
   |-- validates business values
   |-- changes facility/review data
   |-- writes allowed audit evidence in caller transaction
   v
Core tables
```

`RHFF_APP` cannot execute the core package directly. The security package is
also not granted to application roles, so the owner-only test clock cannot be
used to bypass production checks.

## Editing policy

The secure facade calls `PKG_RHFF_SECURITY.ASSERT_EDITING_ALLOWED` before every
modifying operation. The check converts the effective timestamp to
`Africa/Kigali`, then applies this order:

1. deny an active holiday date;
2. deny Saturday or Sunday;
3. deny times before 08:00 or from 17:00 onward; and
4. allow the operation otherwise.

The test clock is package state limited to the `RHFF_OWNER` session. It makes
positive and negative tests deterministic and is neither granted nor exposed
through the application facade.

## Audit transaction behavior

Allowed audit rows are inserted by the Phase 6 package. They commit or roll
back with the business change.

On any facade exception, the facade restores its savepoint and passes the error
to `LOG_DENIED_ATTEMPT`. That routine uses `PRAGMA AUTONOMOUS_TRANSACTION`,
inserts a `DENIED` row, commits only that audit transaction and re-raises the
original application error. Attempted-value summaries omit full free-text
names and notes; only lengths or controlled codes are retained where practical.

## Trigger responsibilities

`TRG_AUDIT_LOG_IMMUTABLE` is a simple row trigger. It rejects update and delete
operations with application error `-20710`.

`TRG_HOLIDAY_AUDIT` is a compound DML trigger. It collects row changes in the
row section and bulk-inserts allowed audit events after the statement. These
events are intentionally transactional: rolling back the holiday change also
rolls back its audit event.

## Least privilege

| Identity | Approved access after Phase 7 |
|---|---|
| `RHFF_READ_ROLE` | Existing directory/reporting views only |
| `RHFF_EDITOR_ROLE` | Read role, secure facade execution and audit view |
| `RHFF_APP` | Session plus editor role; no core tables/packages/security test controls |
| `RHFF_OWNER` | Schema installation, administration and controlled tests |
