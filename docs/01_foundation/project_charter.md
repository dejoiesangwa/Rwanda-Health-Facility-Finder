# Project charter

## Project name

Rwanda Health Facility Finder

## Problem

Public health-facility data is useful, but a person may still struggle to find
a relevant listing in an unfamiliar location. Directory records may also have
missing or questionable fields that require human verification. The project
needs a small, explainable database workflow for searching those records and
tracking verification work.

## Objective

Build an Oracle-based educational prototype that:

1. imports and normalizes a real public Rwanda health-facility dataset;
2. lets a user search by the location and facility-type fields supported by
   the source;
3. lets an authorized directory editor flag a listing with a standard reason;
4. records a verified correction and closes the review; and
5. demonstrates PL/SQL validation, analytics, security, auditing and testing.

## Users

### Directory visitor

Searches and views published facility listings. This user does not change
directory data.

### Directory editor

Flags incomplete or questionable listings, records verified corrections and
closes reviews within the permitted rules.

### Database administrator

Installs the schema, controls access, loads source data and reviews audit and
performance evidence.

These are application roles for an academic prototype, not claims about real
Healthsites or Rwanda health-authority job roles.

## In scope

- Preserve and document the original public source file
- Normalize source listings in Oracle
- Search by supported name, type and location fields
- Display coordinates when valid and present
- Flag listings for review using controlled reasons
- Record verified corrections without rewriting the raw source
- Close reviews with a traceable status transition
- PL/SQL packages, procedures, functions, cursors, bulk operations and
  analytical queries
- Editing restrictions, audit logging, roles and security tests
- A small Oracle APEX search and review interface

## Out of scope

- Patient or employee records
- Appointments, diagnoses, prescriptions or medical advice
- Hospital operations or inventory
- Real-time opening hours, bed availability or emergency routing
- Confirming that a facility is currently operational
- Changing the upstream public dataset
- Automatically inventing missing names, addresses, types or services
- A production deployment for public-health decision making

## Success criteria

- The original verified dataset is preserved and attributable.
- At least five meaningful related tables are normalized to third normal form.
- Data can be loaded repeatedly with documented validation results.
- Core review operations run through tested PL/SQL APIs.
- Allowed and denied changes are auditable.
- The APEX interface is connected to the student's own Oracle database.
- The live demonstration can search, flag, inspect and close a review.
- A clean installation can be reproduced from repository instructions.

## Constraints

- PL/SQL must remain the main implementation focus.
- The solution must be small enough for the student to explain live.
- Personally identifiable patient information must not be introduced.
- Source limitations must be presented honestly.
- Lecturer instructions and later revisions override this internal plan.

## Locked reduced design

- Preserve all 35 source columns in the 600-row project extract, but import only the ten
  source fields needed by the application.
- Keep all 600 selected real facility records; missing information remains nullable and
  becomes review evidence.
- Use separate province and district tables and store only the district key in
  a facility.
- Use controlled facility-type and review-reason lookups.
- Limit automatic review candidates to missing name, coordinates, type or
  outside-boundary location.
- Use a small APEX overview, directory, optional map, facility-details page and
  review queue.
- Route all application modifications through PL/SQL package procedures.

## Key risks and controls

| Risk | Control |
|---|---|
| Source listings are incomplete or outdated | Describe records as public listings; use a review flag instead of claiming truth |
| Geographic fields differ from the proposal | Profile first and design only from verified columns |
| Invalid or duplicate coordinates | Document deterministic validation and duplicate rules |
| Raw data is accidentally changed | Store an unchanged copy with a checksum and load through staging |
| Database logic leaks into the UI | Route modifications through PL/SQL package procedures |
| Credentials enter Git | Ignore secret files and inspect every phase diff before pushing |
| Scope becomes too large | Keep only directory search and listing verification workflows |
| Lecturer requirements change | Maintain the traceability matrix and decision log |
