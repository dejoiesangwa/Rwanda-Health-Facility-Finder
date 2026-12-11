# Six-minute live demonstration

## 1. Problem and repository — 45 seconds

Open `README.md`. Explain that the system helps a visitor find a Rwanda health
facility and helps an editor review incomplete listings. State that the 600
records are real HDX records and no facility was generated.

## 2. Oracle container and data — 45 seconds

Connect to Oracle and run:

```sql
show con_name
select count(*) as facilities from rhff_owner.facility;
select * from rhff_owner.vw_apex_dashboard_kpi;
```

Point out `XEPDB1` and the 600 / 554 / 27 / 73 baseline.

## 3. PL/SQL logic — 60 seconds

Show the `PKG_FACILITY_DIRECTORY` specification and one typed procedure. Run a
display-name or open-review-count function. Explain that the package validates
IDs, status transitions and correction values.

## 4. Security and audit — 75 seconds

Use the deterministic owner test clock to simulate a denied time or holiday.
Call the secure API, show the friendly rejection, roll back the caller and then
query `VW_AUDIT_ACTIVITY`. Explain why the autonomous denied row survives.

## 5. Innovation — 75 seconds

Open the live APEX app. Filter the facility directory by a province or type,
open the review queue and show audit evidence. Explain that APEX reads views
and calls PL/SQL, so the database remains responsible for business rules.

## 6. Pipeline and conclusion — 40 seconds

Show `docs/pipeline/data_pipeline.png`. Follow the eight stages and finish with
the verified totals and one future improvement: connect to a more authoritative
facility-verification source without adding patient data.
