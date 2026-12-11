"""Static verification for Build Phase 9 integration artifacts."""

from __future__ import annotations

import re
import os
from pathlib import Path


REPOSITORY_ROOT = Path(__file__).resolve().parents[1]

REQUIRED_FILES = [
    "sql/08_integration/01_verify_integrated_state.sql",
    "sql/08_integration/02_test_secure_workflow.sql",
    "sql/08_integration/03_test_recovery.sql",
    "sql/08_integration/04_explain_performance.sql",
    "sql/08_integration/README.md",
    "sql/run_phase9_owner_tests.sql",
    "sql/run_phase9_app_tests.sql",
    "docs/09_integration/README.md",
    "docs/09_integration/test_plan.md",
    "docs/09_integration/defect_log.md",
    "docs/09_integration/recovery_runbook.md",
    "docs/09_integration/live_execution_record.md",
]


def require(condition: bool, message: str) -> None:
    if not condition:
        raise AssertionError(message)


def read(relative_path: str) -> str:
    return (REPOSITORY_ROOT / relative_path).read_text(encoding="utf-8")


def main() -> int:
    for relative_path in REQUIRED_FILES:
        path = REPOSITORY_ROOT / relative_path
        require(path.is_file() and path.stat().st_size > 0, f"Missing file: {relative_path}")

    state = read("sql/08_integration/01_verify_integrated_state.sql").upper()
    for expected in (
        "ASSERT_EQUAL(V_COUNT, 600",
        "ASSERT_EQUAL(V_COUNT, 5",
        "ASSERT_EQUAL(V_COUNT, 30",
        "ASSERT_EQUAL(V_COUNT, 554",
        "ASSERT_EQUAL(V_COUNT, 27",
        "ASSERT_EQUAL(V_COUNT, 73",
        "STATUS <> 'VALID'",
        "MISSING_COORDINATE_COUNT <> 0",
        "VW_APEX_DASHBOARD_KPI",
    ):
        require(expected in state, f"Integrated-state assertion missing: {expected}")

    workflow = read("sql/08_integration/02_test_secure_workflow.sql").upper()
    for procedure in (
        "PKG_SECURE_FACILITY_API.OPEN_REVIEW",
        "PKG_SECURE_FACILITY_API.CORRECT_FACILITY_NAME",
        "PKG_SECURE_FACILITY_API.CORRECT_FACILITY_TYPE",
        "PKG_SECURE_FACILITY_API.CORRECT_FACILITY_LOCATION",
        "PKG_SECURE_FACILITY_API.CLOSE_REVIEW",
    ):
        require(procedure in workflow, f"Secure workflow step missing: {procedure}")
    require("SAVEPOINT PHASE9_SECURE_WORKFLOW" in workflow, "Secure test lacks a savepoint")
    require("ROLLBACK TO PHASE9_SECURE_WORKFLOW" in workflow, "Secure test lacks rollback")
    require("PKG_RHFF_SECURITY.SET_TEST_CLOCK" in workflow, "Secure test is time-dependent")

    recovery = read("sql/08_integration/03_test_recovery.sql").upper()
    require("SAVEPOINT PHASE9_RECOVERY_TEST" in recovery, "Recovery savepoint missing")
    require("ROLLBACK TO PHASE9_RECOVERY_TEST" in recovery, "Recovery rollback missing")
    require("V_COUNT <> 600" in recovery, "Recovery does not preserve the 600-row baseline")

    performance = read("sql/08_integration/04_explain_performance.sql").upper()
    require("IDX_FACILITY_NAME_UPPER" in performance, "Search index is not checked")
    require("EXPLAIN PLAN" in performance and "DBMS_XPLAN.DISPLAY" in performance, "Plan evidence is incomplete")

    owner_runner = read("sql/run_phase9_owner_tests.sql")
    for include in (
        "@@08_integration/01_verify_integrated_state.sql",
        "@@08_integration/02_test_secure_workflow.sql",
        "@@08_integration/03_test_recovery.sql",
        "@@07_tests/01_test_constraints.sql",
        "@@07_tests/12_test_sql_injection.sql",
        "@@08_integration/04_explain_performance.sql",
    ):
        require(include in owner_runner, f"Owner runner include missing: {include}")
    app_runner = read("sql/run_phase9_app_tests.sql")
    require("@@07_tests/13_test_app_security_access.sql" in app_runner, "App security test missing")
    require("600 / 554 / 27 / 73" in app_runner, "App KPI assertion missing")

    base_view = read("sql/06_views/01_create_base_views.sql").upper()
    require(
        "FACILITY.FACILITY_ID IS NOT NULL" in base_view,
        "Outer-join missing-coordinate regression is not fixed",
    )
    package_body = read("sql/04_plsql/02_create_package_body.sql").upper()
    require("FUNCTION SESSION_USERNAME" not in package_body, "Private SQL helper regression remains")
    require(
        package_body.count("SYS_CONTEXT('USERENV', 'SESSION_USER')") >= 4,
        "Session username is not resolved with SQL-safe SYS_CONTEXT calls",
    )
    apex_views = read("sql/06_views/03_create_apex_views.sql").upper()
    require("CROSS JOIN" in apex_views, "APEX KPI aggregate regression is not fixed")
    require("FACILITY_TOTALS" in apex_views and "REVIEW_TOTALS" in apex_views, "KPI subqueries are incomplete")

    defect_log = read("docs/09_integration/defect_log.md")
    for defect in ("L-01", "L-02", "L-03", "L-04", "L-05"):
        require(defect in defect_log, f"Live defect is not documented: {defect}")
    live_record = read("docs/09_integration/live_execution_record.md")
    for result in ("600", "554", "27", "73", "XEPDB1", "Oracle Database XE 21c"):
        require(result in live_record, f"Live execution evidence missing: {result}")

    text_parts: list[str] = []
    skip_directories = {
        ".git",
        ".codex-finalizer",
        ".pdf-build",
        ".powerpoint-final-render",
        ".presentation-build",
        ".presentation-final-render",
        "__pycache__",
        "node_modules",
        "tmp",
    }
    text_suffixes = {".md", ".sql", ".py", ".ps1", ".mjs", ".yaml", ".yml", ".json", ".txt"}
    for directory, child_directories, filenames in os.walk(REPOSITORY_ROOT):
        child_directories[:] = [name for name in child_directories if name not in skip_directories]
        for filename in filenames:
            path = Path(directory) / filename
            if path.suffix.lower() in text_suffixes:
                text_parts.append(path.read_text(encoding="utf-8", errors="ignore"))
    repository_text = "\n".join(text_parts)
    require("Rhff" + "Owner2026" not in repository_text, "Local owner credential leaked")
    require("Rhff" + "App2026" not in repository_text, "Local application credential leaked")
    require("Rhff" + "Apex2026" not in repository_text, "Local APEX credential leaked")
    require(
        re.search(r"(?i)BEGIN\s+(RSA|OPENSSH|EC)\s+PRIVATE\s+KEY", repository_text) is None,
        "Private key material detected",
    )

    print(
        "Phase 9 verification passed: integrated SQL, rollback-only workflow, "
        "recovery, performance evidence, live defect regressions and sanitized "
        "execution documentation are present."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
