# Static interface preview

Open `index.html` directly in a browser. It has no dependencies and makes no
network requests. The counts, province totals, type totals and sample facility
rows come from the verified 600-record project extract.

This preview is intentionally read-only. It demonstrates layout and simple
client-side filtering, but it is **not Oracle APEX**, is not connected to the
database and must not be presented as the completed live innovation. The real
application is built using `apex/application_manifest.yaml`, `apex/pages/` and
`apex/processes/` in an APEX workspace associated with `RHFF_APP`.
