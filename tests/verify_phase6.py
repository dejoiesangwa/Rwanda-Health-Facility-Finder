#!/usr/bin/env python3
"""Statically verify the Build Phase 6 PL/SQL business-logic artifacts."""

from __future__ import annotations

import re
from pathlib import Path


REPOSITORY_ROOT = Path(__file__).resolve().parents[1]
PLSQL_DIR = REPOSITORY_ROOT / "sql/04_plsql"

REQUIRED_FILES = [
    "sql/04_plsql/01_create_package_spec.sql",
    "sql/04_plsql/02_create_package_body.sql",
    "sql/04_plsql/03_create_analytics_view.sql",
    "sql/04_plsql/04_verify_plsql.sql",
    "sql/04_plsql/install_plsql.sql",
    "sql/04_plsql/99_cleanup_plsql.sql",
    "sql/04_plsql/README.md",
    "sql/07_tests/04_test_plsql_positive.sql",
    "sql/07_tests/05_test_plsql_negative.sql",
    "sql/07_tests/06_test_bulk_cursor_analytics.sql",
    "sql/07_tests/07_test_transaction_control.sql",
    "sql/07_tests/08_test_app_package_access.sql",
    "sql/run_phase6_owner_tests.sql",
    "docs/06_plsql/README.md",
    "docs/06_plsql/api_reference.md",
    "docs/06_plsql/test_runbook.md",
    "docs/06_plsql/execution_record_template.md",
]

PUBLIC_SUBPROGRAMS = {
    "OPEN_REVIEW",
    "CORRECT_FACILITY_NAME",
    "CORRECT_FACILITY_TYPE",
    "CORRECT_FACILITY_LOCATION",
    "CLOSE_REVIEW",
    "GET_FACILITY_DISPLAY_NAME",
    "GET_OPEN_REVIEW_COUNT",
    "PRINT_OPEN_REVIEWS",
    "SYNC_MISSING_DATA_REVIEWS",
}


def require(condition: bool, message: str) -> None:
    if not condition:
        raise AssertionError(message)


def read(relative_path: str) -> str:
    return (REPOSITORY_ROOT / relative_path).read_text(encoding="utf-8")


def main() -> int:
    for relative_path in REQUIRED_FILES:
        path = REPOSITORY_ROOT / relative_path
        require(path.is_file() and path.stat().st_size > 0, f"Missing file: {relative_path}")

    require(not (PLSQL_DIR / ".gitkeep").exists(), "PL/SQL placeholder was not removed")

    phase6_sql_paths = sorted(PLSQL_DIR.glob("*.sql")) + [
        REPOSITORY_ROOT / "sql/run_phase6_owner_tests.sql",
        *(REPOSITORY_ROOT / "sql/07_tests").glob("0[4-8]_*.sql"),
    ]
    for path in phase6_sql_paths:
        sql_upper = path.read_text(encoding="utf-8").upper()
        require(
            "WHENEVER SQLERROR EXIT SQL.SQLCODE" in sql_upper,
            f"SQL script does not stop on errors: {path.relative_to(REPOSITORY_ROOT)}",
        )
        require(
            "SET VERIFY OFF" in sql_upper,
            f"SQL script may echo substitutions: {path.relative_to(REPOSITORY_ROOT)}",
        )

    specification = read("sql/04_plsql/01_create_package_spec.sql")
    spec_upper = specification.upper()
    require(
        "CREATE OR REPLACE PACKAGE PKG_FACILITY_DIRECTORY AUTHID DEFINER" in spec_upper,
        "Package must use definer rights",
    )
    actual_subprograms = {
        name.upper()
        for name in re.findall(
            r"(?im)^\s*(?:PROCEDURE|FUNCTION)\s+([A-Z][A-Z0-9_]*)",
            specification,
        )
    }
    require(
        actual_subprograms == PUBLIC_SUBPROGRAMS,
        f"Unexpected public package API: {actual_subprograms}",
    )

    body = read("sql/04_plsql/02_create_package_body.sql")
    body_upper = body.upper()
    for required_feature in (
        "SAVEPOINT OPEN_REVIEW_START",
        "ROLLBACK TO OPEN_REVIEW_START",
        "WHEN NO_DATA_FOUND",
        "WHEN DUP_VAL_ON_INDEX",
        "CURSOR C_OPEN_REVIEWS",
        "BULK COLLECT INTO",
        "FORALL ITEM_INDEX",
        "RAISE_APPLICATION_ERROR",
        "GRANT EXECUTE ON PKG_FACILITY_DIRECTORY TO RHFF_EDITOR_ROLE",
    ):
        require(required_feature in body_upper, f"PL/SQL feature missing: {required_feature}")
    require(body_upper.count("SAVEPOINT ") >= 6, "Business procedures do not establish savepoints")
    require(body_upper.count("ROLLBACK TO ") >= 6, "Business exceptions do not restore savepoints")
    require("EXECUTE IMMEDIATE" not in body_upper, "Business package must not use dynamic SQL")
    require("PRAGMA AUTONOMOUS_TRANSACTION" not in body_upper, "Allowed audits must remain in the caller transaction")
    require(not re.search(r"(?im)^\s*COMMIT\s*;", body), "Business package must not commit")
    require(not re.search(r"(?im)^\s*ROLLBACK\s*;", body), "Business package must not perform a full rollback")
    for action in ("OPEN_REVIEW", "CORRECT_NAME", "CORRECT_TYPE", "CORRECT_LOCATION", "CLOSE_REVIEW", "SYNC_REVIEWS"):
        require(f"'{action}'" in body_upper, f"Allowed audit action missing: {action}")

    analytics = read("sql/04_plsql/03_create_analytics_view.sql").upper()
    require("CREATE OR REPLACE VIEW VW_FACILITY_ANALYTICS" in analytics, "Analytical view missing")
    require(analytics.count("OVER (") >= 3, "Analytical view lacks window expressions")
    for function_name in ("COUNT(*) OVER", "AVG(FACILITY.COMPLETENESS_SCORE) OVER", "DENSE_RANK() OVER"):
        require(function_name in analytics, f"Window function missing: {function_name}")
    require("GRANT SELECT ON VW_FACILITY_ANALYTICS TO RHFF_READ_ROLE" in analytics, "Analytical view grant missing")

    installer = read("sql/04_plsql/install_plsql.sql")
    ordered_steps = [
        "@@01_create_package_spec.sql",
        "@@02_create_package_body.sql",
        "@@03_create_analytics_view.sql",
        "@@04_verify_plsql.sql",
    ]
    positions = [installer.find(step) for step in ordered_steps]
    require(all(position >= 0 for position in positions), "Phase 6 installer is incomplete")
    require(positions == sorted(positions), "Phase 6 installer order is wrong")

    owner_runner = read("sql/run_phase6_owner_tests.sql")
    owner_tests = [
        "@@07_tests/04_test_plsql_positive.sql",
        "@@07_tests/05_test_plsql_negative.sql",
        "@@07_tests/06_test_bulk_cursor_analytics.sql",
        "@@07_tests/07_test_transaction_control.sql",
    ]
    positions = [owner_runner.find(step) for step in owner_tests]
    require(all(position >= 0 for position in positions), "Owner test runner is incomplete")
    require(positions == sorted(positions), "Owner tests are out of order")

    positive_test = read("sql/07_tests/04_test_plsql_positive.sql").upper()
    for procedure_name in (
        "OPEN_REVIEW",
        "CORRECT_FACILITY_NAME",
        "CORRECT_FACILITY_TYPE",
        "CORRECT_FACILITY_LOCATION",
        "CLOSE_REVIEW",
    ):
        require(procedure_name in positive_test, f"Positive workflow omits {procedure_name}")
    require("ROLLBACK TO PHASE6_POSITIVE_TEST" in positive_test, "Positive test does not roll back")

    negative_test = read("sql/07_tests/05_test_plsql_negative.sql").upper()
    for error_code in ("-20501", "-20504", "-20517", "-20514", "-20510"):
        require(error_code in negative_test, f"Negative test omits error {error_code}")

    bulk_test = read("sql/07_tests/06_test_bulk_cursor_analytics.sql").upper()
    require("V_CREATED <> 2" in bulk_test and "V_CREATED <> 0" in bulk_test, "Bulk test does not prove insertion and idempotence")
    require("V_COUNT <> 600" in bulk_test and "V_MIN_COUNT <> 330" in bulk_test, "Analytics test does not reconcile real data")

    transaction_test = read("sql/07_tests/07_test_transaction_control.sql").upper()
    require("ROLLBACK TO CALLER_TRANSACTION_TEST" in transaction_test, "Caller rollback test missing")
    require("PACKAGE COMMITTED A REVIEW UNEXPECTEDLY" in transaction_test, "Unexpected-commit assertion missing")

    app_test = read("sql/07_tests/08_test_app_package_access.sql").upper()
    require("RHFF_OWNER.PKG_FACILITY_DIRECTORY" in app_test, "App package-access test missing")
    require("RHFF_OWNER.VW_FACILITY_ANALYTICS" in app_test, "App analytics access test missing")

    cleanup = read("sql/04_plsql/99_cleanup_plsql.sql").upper()
    require("DROP_RHFF_PHASE6" in cleanup, "Phase 6 cleanup confirmation missing")
    require("DROP TABLE" not in cleanup and "DROP USER" not in cleanup, "Phase 6 cleanup exceeds its scope")

    execution_record = read("docs/06_plsql/execution_record_template.md")
    require("Pending live run" in execution_record, "Documentation overstates live Oracle execution")

    print(
        "Phase 6 verification passed: typed package API, exceptions, transactions, "
        "cursor, bulk processing, analytics, grants and tests are present."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
