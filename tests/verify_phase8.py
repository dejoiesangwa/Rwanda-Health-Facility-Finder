#!/usr/bin/env python3
"""Statically verify the Build Phase 8 Oracle APEX implementation bundle."""

from __future__ import annotations

import re
from pathlib import Path


REPOSITORY_ROOT = Path(__file__).resolve().parents[1]
APEX_DIR = REPOSITORY_ROOT / "apex"

REQUIRED_FILES = [
    "sql/06_views/03_create_apex_views.sql",
    "sql/06_views/04_verify_apex_views.sql",
    "sql/06_views/install_apex_views.sql",
    "sql/06_views/99_cleanup_apex_views.sql",
    "sql/install_phase8_apex_support.sql",
    "apex/README.md",
    "apex/application_manifest.yaml",
    "apex/application_export/README.md",
    "apex/export_application.sqlcl",
    "apex/pages/01_overview.md",
    "apex/pages/02_facility_directory.md",
    "apex/pages/03_facility_details.md",
    "apex/pages/04_map.md",
    "apex/pages/05_review_queue.md",
    "apex/processes/open_review.sql",
    "apex/processes/correct_name.sql",
    "apex/processes/correct_type.sql",
    "apex/processes/correct_location.sql",
    "apex/processes/close_review.sql",
    "apex/prototype/index.html",
    "apex/prototype/styles.css",
    "apex/prototype/app.js",
    "apex/prototype/README.md",
    "docs/08_apex/README.md",
    "docs/08_apex/build_runbook.md",
    "docs/08_apex/page_catalog.md",
    "docs/08_apex/live_demo.md",
    "docs/08_apex/execution_record_template.md",
]

APEX_VIEWS = {
    "VW_APEX_DASHBOARD_KPI",
    "VW_APEX_FACILITY_DIRECTORY",
    "VW_APEX_REVIEW_QUEUE",
    "VW_APEX_TYPE_LOV",
    "VW_APEX_REASON_LOV",
    "VW_APEX_DISTRICT_LOV",
}

PROCESS_CALLS = {
    "open_review.sql": "OPEN_REVIEW",
    "correct_name.sql": "CORRECT_FACILITY_NAME",
    "correct_type.sql": "CORRECT_FACILITY_TYPE",
    "correct_location.sql": "CORRECT_FACILITY_LOCATION",
    "close_review.sql": "CLOSE_REVIEW",
}


def require(condition: bool, message: str) -> None:
    if not condition:
        raise AssertionError(message)


def read(relative_path: str) -> str:
    return (REPOSITORY_ROOT / relative_path).read_text(encoding="utf-8")


def array_counts(script: str, name: str) -> list[int]:
    match = re.search(rf"const\s+{name}\s*=\s*\[(.*?)\];", script, re.DOTALL)
    require(match is not None, f"Prototype array missing: {name}")
    return [int(value) for value in re.findall(r"count:\s*(\d+)", match.group(1))]


def main() -> int:
    for relative_path in REQUIRED_FILES:
        path = REPOSITORY_ROOT / relative_path
        require(path.is_file() and path.stat().st_size > 0, f"Missing file: {relative_path}")

    require(not (APEX_DIR / "application_export/.gitkeep").exists(), "APEX export placeholder was not removed")

    create_views = read("sql/06_views/03_create_apex_views.sql")
    create_upper = create_views.upper()
    actual_views = set(re.findall(r"CREATE\s+OR\s+REPLACE\s+VIEW\s+([A-Z0-9_]+)", create_upper))
    require(actual_views == APEX_VIEWS, f"Unexpected APEX view contract: {actual_views}")
    require(create_upper.count("GRANT SELECT ON") == 6, "Each APEX contract view needs one SELECT grant")
    require(create_upper.count("TO RHFF_READ_ROLE") == 4, "Read-role APEX grants are incorrect")
    require(create_upper.count("TO RHFF_EDITOR_ROLE") == 2, "Editor-role APEX grants are incorrect")

    verification = read("sql/06_views/04_verify_apex_views.sql").upper()
    for expected in (
        "ASSERT_COUNT(V_COUNT, 6",
        "ASSERT_COUNT(V_TOTAL, 600",
        "ASSERT_COUNT(V_COORDINATES, 554",
        "ASSERT_COUNT(V_MISSING_NAMES, 27",
        "ASSERT_COUNT(V_OPEN_REVIEWS, 73",
        "ASSERT_COUNT(V_COUNT, 9",
        "ASSERT_COUNT(V_COUNT, 10",
        "ASSERT_COUNT(V_COUNT, 30",
    ):
        require(expected in verification, f"APEX reconciliation assertion missing: {expected}")

    installer = read("sql/06_views/install_apex_views.sql")
    require("@@03_create_apex_views.sql" in installer, "APEX view creation is not installed")
    require("@@04_verify_apex_views.sql" in installer, "APEX view verification is not installed")
    require(
        "@@06_views/install_apex_views.sql" in read("sql/install_phase8_apex_support.sql"),
        "Phase 8 support entrypoint is incomplete",
    )
    cleanup = read("sql/06_views/99_cleanup_apex_views.sql").upper()
    require("DROP_RHFF_PHASE8_VIEWS" in cleanup, "Phase 8 cleanup confirmation missing")
    require(cleanup.count("DROP_VIEW_IF_PRESENT(") == 7, "Cleanup does not target exactly six views")
    require("DROP TABLE" not in cleanup and "DROP USER" not in cleanup, "Phase 8 cleanup exceeds its scope")

    manifest = read("apex/application_manifest.yaml")
    manifest_upper = manifest.upper()
    for expected in (
        "PARSING_SCHEMA: RHFF_APP",
        "AUTHENTICATION: APEX ACCOUNTS",
        "NAME: IS_EDITOR",
        "APEX_UTIL.CURRENT_USER_IN_GROUP('RHFF_EDITOR')",
        "WRITE_API: RHFF_OWNER.PKG_SECURE_FACILITY_API",
        "STATUS: PENDING_LIVE_WORKSPACE",
    ):
        require(expected in manifest_upper, f"APEX manifest feature missing: {expected}")
    page_ids = [int(value) for value in re.findall(r"(?m)^\s+- id:\s*(\d+)\s*$", manifest)]
    require(page_ids == [1, 2, 3, 4, 5], f"APEX page IDs are wrong: {page_ids}")
    for view in APEX_VIEWS:
        require(f"RHFF_OWNER.{view}" in manifest_upper, f"Manifest omits {view}")

    for filename, procedure_name in PROCESS_CALLS.items():
        process = (APEX_DIR / "processes" / filename).read_text(encoding="utf-8")
        process_upper = process.upper()
        require(
            f"RHFF_OWNER.PKG_SECURE_FACILITY_API.{procedure_name}" in process_upper,
            f"{filename} does not call the secure facade",
        )
        require(re.search(r":P[35]_[A-Z0-9_]+", process_upper) is not None, f"{filename} lacks APEX bind variables")
        require("EXECUTE IMMEDIATE" not in process_upper, f"{filename} must not use dynamic SQL")
        require(not re.search(r"(?im)^\s*(INSERT|UPDATE|DELETE|MERGE)\s+", process), f"{filename} contains direct DML")
        require(not re.search(r"(?im)^\s*COMMIT\s*;", process), f"{filename} must leave transaction completion to APEX")

    pages_text = "\n".join((APEX_DIR / "pages" / path).read_text(encoding="utf-8") for path in sorted(p.name for p in (APEX_DIR / "pages").glob("*.md")))
    pages_upper = pages_text.upper()
    require("AUTOMATIC ROW PROCESSING" in pages_upper and "NEVER CREATE" in pages_upper, "Direct APEX DML prohibition is not documented")
    for view in ("VW_APEX_DASHBOARD_KPI", "VW_APEX_FACILITY_DIRECTORY", "VW_APEX_REVIEW_QUEUE"):
        require(view in pages_upper, f"Page definitions omit {view}")

    preview_html = read("apex/prototype/index.html")
    preview_script = read("apex/prototype/app.js")
    for count in ("600", "554", "27", "73"):
        require(f">{count}<" in preview_html, f"Preview KPI missing: {count}")
    require(sum(array_counts(preview_script, "provinces")) == 600, "Prototype province counts do not total 600")
    require(sum(array_counts(preview_script, "types")) == 600, "Prototype type counts do not total 600")
    require("Static design preview" in preview_html, "Prototype is not clearly labelled as static")
    require("not Oracle APEX" in read("apex/prototype/README.md"), "Prototype limitation is not explicit")

    export_readme = read("apex/application_export/README.md")
    complete_exports = list((APEX_DIR / "application_export").glob("f*.sql"))
    if complete_exports:
        for export in complete_exports:
            export_upper = export.read_text(encoding="utf-8", errors="ignore").upper()
            require(
                "WWV_FLOW_IMP" in export_upper or "APPLICATION" in export_upper,
                f"Export does not look APEX-generated: {export.name}",
            )
    else:
        require("pending a live Oracle APEX workspace" in export_readme, "Missing export is not disclosed")
        require("no `f100.sql`" in export_readme, "Export status is ambiguous")

    phase8_text = "\n".join(path.read_text(encoding="utf-8", errors="ignore") for path in APEX_DIR.rglob("*") if path.is_file())
    for secret_pattern in (r"(?i)password\s*=\s*[^<\s]", r"(?i)BEGIN\s+PRIVATE\s+KEY", r"(?i)SESSION_COOKIE\s*="):
        require(re.search(secret_pattern, phase8_text) is None, f"Possible secret in APEX bundle: {secret_pattern}")

    record = read("docs/08_apex/execution_record_template.md")
    require("PENDING" in record and "APEX version" in record, "Live APEX evidence is overstated")
    runbook = read("docs/08_apex/build_runbook.md")
    require("apex export -applicationid 100 -split" in runbook, "Split SQLcl export command missing")
    require("Do not create Automatic Row Processing" in runbook, "Runbook does not prohibit direct APEX DML")

    print(
        "Phase 8 verification passed: APEX views, five-page contract, secure page "
        "processes, truthful export status, preview and live runbook are present."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
