# Likely defense questions

## Why did you use only 600 rows?

The full source has 1,359 real rows. The code selects exactly 600
deterministically by UUID hash. The manifest proves which source rows were
used. No fictional row was added.

## What problem does the system solve?

It makes public facility listings easier to search and gives an editor a safe,
auditable workflow for checking missing or questionable details.

## Why use Python?

Python only transports the prepared CSV into the text-first staging table.
Oracle SQL validates values and loads normalized tables. PL/SQL owns all
business rules and modifications.

## What is the innovation?

The live Oracle APEX interface makes the PL/SQL project visible and easy to
demonstrate. It uses secured views and the secure PL/SQL package rather than
duplicating rules in the UI.

## How do you prevent SQL injection?

The package uses typed parameters and static SQL. APEX processes use bind
variables. The project includes a test value containing quotes and SQL comment
text to prove it remains data.

## Why is the audit log immutable?

Audit evidence must not be edited after an action. A trigger rejects updates
and deletes. Denied actions use an autonomous transaction so their evidence
survives the caller's rollback.

## Why can a facility have no district?

Forty-six selected source rows have no coordinates. The project refuses to
guess a location, so `FACILITY.DISTRICT_ID` is nullable.

## What transaction decision did you make?

Core procedures use savepoints and do not commit. The caller controls the
business transaction. Only denied audit evidence commits autonomously.
