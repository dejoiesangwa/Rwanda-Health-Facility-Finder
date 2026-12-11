# Phase VI Report: Security, Auditing and Database Access

**Project:** Rwanda Health Facility Finder  
**Student:** Sangwa De Joie  
**Student ID:** 20251SEN209  
**Group:** C  
**PDB:** XEPDB1

## Executive summary

Phase VI protects the facility directory through least-privilege roles, a
secure PL/SQL facade, working-time and holiday restrictions, immutable audit
evidence and injection-safe static SQL. Oracle XE 21c execution confirmed that
allowed operations follow the caller transaction while denied evidence
survives rollback.

## Security objective

Only approved application users may read directory views or execute the secure
facade. Application users cannot modify core tables directly or call the core
package around the policy layer.

## Access model

- RHFF_OWNER owns tables, views, packages and triggers.
- RHFF_READ_ROLE reads approved directory and analytical views.
- RHFF_EDITOR_ROLE executes PKG_SECURE_FACILITY_API and reads the review and audit views.
- RHFF_APP receives the roles but no direct DML on core tables.

## Business controls

The secure API checks Africa/Kigali local time. Restricted changes are allowed
only Monday through Friday from 08:00 through 17:00 and are denied on active
HOLIDAY dates. An owner-only test clock makes schedule and holiday tests
deterministic without changing the computer clock.

## Auditing

Allowed events are inserted in the caller transaction. A caller rollback also
rolls back those allowed changes. Denied events use an autonomous transaction,
so the attempt remains visible after the caller rolls back. The
TRG_AUDIT_LOG_IMMUTABLE trigger rejects updates and deletes.

## Trigger implementation

A simple trigger protects AUDIT_LOG. A compound trigger audits multirow HOLIDAY
changes without querying the mutating table row by row. Both designs keep the
rules in Oracle rather than in a user interface.

## SQL injection control

The implementation uses typed procedure parameters, static SQL and APEX bind
variables. No business procedure concatenates user values into executable SQL.
A regression test passes a value containing an apostrophe and SQL comment text;
Oracle stores it as data.

## Live test evidence

- Schedule and holiday denial tests passed.
- Autonomous denied-audit tests passed.
- Trigger immutability and compound-trigger tests passed.
- SQL injection value test passed.
- RHFF_APP table denial and secure-facade tests passed.
- The integrated baseline remained 600 facilities, 554 coordinate pairs, 27
  missing names and 73 open reviews.

## Performance and trace

Trace scripts enable SQL Trace with bind capture disabled, then disable it
cleanly. The facility-name search used IDX_FACILITY_NAME_UPPER through an INDEX
RANGE SCAN. Oracle reported plan hash 3238952664.

## Limitations and conclusion

The controls protect an academic prototype on one local PDB. A production
deployment would add centralized identity, encrypted network connections,
backup procedures and operational monitoring. The submitted design still
demonstrates the required PL/SQL security concepts in a small, explainable
system.
