# Internal build roadmap

These are implementation milestones, not replacements for the lecturer's
official Phase 0–VII briefs.

## Build Phase 1 — Project foundation

Establish the repository, fixed scope, decisions, conventions, roadmap and
requirements traceability.

**Exit criteria:** The repository is organized, contains no implementation
claims, and the milestone is committed and pushed.

## Build Phase 2 — Dataset verification and preparation

Acquire the public source, preserve it unchanged, record provenance and
licensing, calculate a checksum, profile the data and document deterministic
cleaning rules.

**Exit criteria:** Raw-source evidence, dataset card, profile, cleaning plan
and reproducible preparation utility are reviewed and pushed.

## Build Phase 3 — Database analysis and design

Document users, workflows, functional and non-functional requirements,
business rules, normalization, entity relationships, column mappings and the
data dictionary.

**Exit criteria:** The design accounts for every verified source column and
meets the required normal form without unnecessary tables.

## Build Phase 4 — Oracle environment setup

Create reproducible scripts for the PDB, project users, tablespaces, roles,
privileges and connection verification.

**Exit criteria:** Environment scripts are safe to rerun where practical,
contain no credentials and include verification and cleanup guidance.

## Build Phase 5 — Schema and data loading

Implement staging and normalized tables, constraints, sequences, indexes,
loading, validation, transformation, reconciliation and base views.

**Exit criteria:** Real records load successfully and row counts, rejected
records and relationships reconcile to documented expectations.

## Build Phase 6 — PL/SQL business logic

Implement the package, procedures, functions, exceptions, transaction control,
explicit cursor, bulk processing and analytical/window-function queries.

**Exit criteria:** Core use cases and negative cases pass executable tests.

## Build Phase 7 — Security, triggers and auditing

Implement weekday and public-holiday restrictions, allowed and denied audit
records, autonomous logging where required, simple and compound triggers,
roles, injection tests and SQL Trace/TKPROF evidence.

**Exit criteria:** Security rules are demonstrated with reproducible positive
and negative tests and no application password is committed.

## Build Phase 8 — Oracle APEX interface

Create the facility search, details, review queue, review actions and compact
dashboard. Route modifications through PL/SQL APIs and export the application.

**Exit criteria:** The interface contract, secured processes and database views
are versioned and verified. In the live environment the interface uses the
student's Oracle database, passes visitor/editor smoke tests and produces a
genuine APEX export for Git.

## Build Phase 9 — Integration and complete testing

Exercise the installation, data pipeline, search, review workflow, invalid
inputs, permissions, restrictions, performance and recovery guidance.

**Exit criteria:** A clean end-to-end test run has documented results and all
critical defects are resolved.

## Build Phase 10 — Final documentation and presentation

Complete installation, technical and user documentation; prepare the maximum
ten-slide presentation, demonstration script, screenshots and backup evidence;
and perform the final requirements audit.

**Exit criteria:** The repository is submission-ready and the student can
explain and demonstrate every major artifact.
