#!/usr/bin/env python3
"""Statically verify the Build Phase 7 security, trigger and audit artifacts."""

from __future__ import annotations

import re
from pathlib import Path


REPOSITORY_ROOT = Path(__file__).resolve().parents[1]
SECURITY_DIR = REPOSITORY_ROOT / "sql/05_security"

REQUIRED_FILES = [
    "sql/05_security/01_create_security_package.sql",
    "sql/05_security/02_create_secure_api_spec.sql",
    "sql/05_security/03_create_secure_api_body.sql",
    "sql/05_security/04_create_triggers.sql",
    "sql/05_security/05_create_audit_view.sql",
    "sql/05_security/06_apply_security_grants.sql",
    "sql/05_security/07_verify_security.sql",
    "sql/05_security/08_enable_session_trace.sql",
    "sql/05_security/09_disable_session_trace.sql",
    "sql/05_security/99_cleanup_security.sql",
    "sql/05_security/install_security.sql",
    "sql/05_security/README.md",
    "sql/07_tests/09_test_security_rules.sql",
    "sql/07_tests/10_test_denied_autonomous_audit.sql",
    "sql/07_tests/11_test_security_triggers.sql",
    "sql/07_tests/12_test_sql_injection.sql",
    "sql/07_tests/13_test_app_security_access.sql",
    "sql/run_phase7_owner_tests.sql",
    "docs/07_security/README.md",
    "docs/07_security/security_design.md",
    "docs/07_security/test_runbook.md",
    "docs/07_security/trace_tkprof_runbook.md",
    "docs/07_security/execution_record_template.md",
]

SECURE_API = {
    "OPEN_REVIEW",
    "CORRECT_FACILITY_NAME",
    "CORRECT_FACILITY_TYPE",
    "CORRECT_FACILITY_LOCATION",
    "CLOSE_REVIEW",
    "GET_FACILITY_DISPLAY_NAME",
    "GET_OPEN_REVIEW_COUNT",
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

    require(not (SECURITY_DIR / ".gitkeep").exists(), "Security placeholder was not removed")

    phase7_sql_paths = sorted(SECURITY_DIR.glob("*.sql")) + [
        REPOSITORY_ROOT / "sql/run_phase7_owner_tests.sql",
        *(REPOSITORY_ROOT / "sql/07_tests").glob("1[0-3]_*.sql"),
        REPOSITORY_ROOT / "sql/07_tests/09_test_security_rules.sql",
    ]
    for path in phase7_sql_paths:
        sql_upper = path.read_text(encoding="utf-8").upper()
        require(
            "WHENEVER SQLERROR EXIT SQL.SQLCODE" in sql_upper,
            f"SQL script does not stop on errors: {path.relative_to(REPOSITORY_ROOT)}",
        )
        require(
            "SET VERIFY OFF" in sql_upper,
            f"SQL script may echo substitutions: {path.relative_to(REPOSITORY_ROOT)}",
        )

    security_package = read("sql/05_security/01_create_security_package.sql")
    security_upper = security_package.upper()
    for feature in (
        "CREATE OR REPLACE PACKAGE PKG_RHFF_SECURITY AUTHID DEFINER",
        "AFRICA/KIGALI",
        "08:00 TO 17:00",
        "FROM HOLIDAY",
        "IS_ACTIVE = 'Y'",
        "PRAGMA AUTONOMOUS_TRANSACTION",
        "OUTCOME",
        "'DENIED'",
        "COMMIT;",
        "ROLLBACK;",
        "SESSION_USER",
        "ONLY RHFF_OWNER MAY SET THE SESSION TEST CLOCK",
    ):
        require(feature in security_upper, f"Security package feature missing: {feature}")
    require(
        security_upper.count("PRAGMA AUTONOMOUS_TRANSACTION") == 1,
        "Only denied logging should be autonomous",
    )

    secure_spec = read("sql/05_security/02_create_secure_api_spec.sql")
    actual_api = {
        name.upper()
        for name in re.findall(
            r"(?im)^\s*(?:PROCEDURE|FUNCTION)\s+([A-Z][A-Z0-9_]*)",
            secure_spec,
        )
    }
    require(actual_api == SECURE_API, f"Unexpected secure facade API: {actual_api}")

    secure_body = read("sql/05_security/03_create_secure_api_body.sql")
    secure_body_upper = secure_body.upper()
    require("EXECUTE IMMEDIATE" not in secure_body_upper, "Secure facade must not use dynamic SQL")
    require(secure_body_upper.count("ASSERT_EDITING_ALLOWED") == 5, "Not every modifying facade procedure checks the schedule")
    require(secure_body_upper.count("RECORD_DENIAL(") >= 6, "Facade denial logging is incomplete")
    require(secure_body_upper.count("SAVEPOINT SECURE_") == 5, "Facade savepoints are incomplete")
    require(secure_body_upper.count("ROLLBACK TO SECURE_") == 5, "Facade rollback handlers are incomplete")
    for core_call in (
        "PKG_FACILITY_DIRECTORY.OPEN_REVIEW",
        "PKG_FACILITY_DIRECTORY.CORRECT_FACILITY_NAME",
        "PKG_FACILITY_DIRECTORY.CORRECT_FACILITY_TYPE",
        "PKG_FACILITY_DIRECTORY.CORRECT_FACILITY_LOCATION",
        "PKG_FACILITY_DIRECTORY.CLOSE_REVIEW",
    ):
        require(core_call in secure_body_upper, f"Secure facade core call missing: {core_call}")

    triggers = read("sql/05_security/04_create_triggers.sql")
    triggers_upper = triggers.upper()
    for feature in (
        "TRG_AUDIT_LOG_IMMUTABLE",
        "BEFORE UPDATE OR DELETE ON AUDIT_LOG",
        "-20710",
        "TRG_HOLIDAY_AUDIT",
        "COMPOUND TRIGGER",
        "BEFORE EACH ROW",
        "AFTER STATEMENT",
        "FORALL ITEM_INDEX",
    ):
        require(feature in triggers_upper, f"Trigger feature missing: {feature}")
    require("PRAGMA AUTONOMOUS_TRANSACTION" not in triggers_upper, "Compound holiday audits must remain transactional")

    audit_view = read("sql/05_security/05_create_audit_view.sql").upper()
    require("CREATE OR REPLACE VIEW VW_AUDIT_ACTIVITY" in audit_view, "Audit view missing")

    grants = read("sql/05_security/06_apply_security_grants.sql").upper()
    require("REVOKE EXECUTE ON PKG_FACILITY_DIRECTORY FROM RHFF_EDITOR_ROLE" in grants, "Core-package bypass is not revoked")
    require("GRANT EXECUTE ON PKG_SECURE_FACILITY_API TO RHFF_EDITOR_ROLE" in grants, "Secure facade grant missing")
    require("GRANT SELECT ON VW_AUDIT_ACTIVITY TO RHFF_EDITOR_ROLE" in grants, "Audit-view grant missing")
    require("GRANT EXECUTE ON PKG_RHFF_SECURITY" not in grants, "Security test controls must not be granted")

    installer = read("sql/05_security/install_security.sql")
    ordered_steps = [
        "@@01_create_security_package.sql",
        "@@02_create_secure_api_spec.sql",
        "@@03_create_secure_api_body.sql",
        "@@04_create_triggers.sql",
        "@@05_create_audit_view.sql",
        "@@06_apply_security_grants.sql",
        "@@07_verify_security.sql",
    ]
    positions = [installer.find(step) for step in ordered_steps]
    require(all(position >= 0 for position in positions), "Security installer is incomplete")
    require(positions == sorted(positions), "Security installer order is wrong")

    trace_on = read("sql/05_security/08_enable_session_trace.sql").upper()
    trace_off = read("sql/05_security/09_disable_session_trace.sql").upper()
    require("SESSION_TRACE_ENABLE" in trace_on, "Trace enable call missing")
    require("BINDS => FALSE" in trace_on, "Trace script must not capture bind values")
    require("RHFF_PHASE7" in trace_on, "Trace identifier missing")
    require("SESSION_TRACE_DISABLE" in trace_off, "Trace disable call missing")

    security_test = read("sql/07_tests/09_test_security_rules.sql").upper()
    for expected in ("2026-12-07 10:00:00", "2026-12-06 10:00:00", "2026-12-07 07:59:00", "PHASE 7 ROLLBACK TEST HOLIDAY"):
        require(expected in security_test, f"Schedule test missing: {expected}")

    denied_test = read("sql/07_tests/10_test_denied_autonomous_audit.sql").upper()
    require("SQLCODE <> -20701" in denied_test, "Denied schedule error is not asserted")
    require("OUTCOME = 'DENIED'" in denied_test, "Denied audit survival is not asserted")
    require("ROLLBACK TO PHASE7_DENIED_AUDIT_TEST" in denied_test, "Denied business rollback is not demonstrated")

    trigger_test = read("sql/07_tests/11_test_security_triggers.sql").upper()
    require(trigger_test.count("SQLCODE <> -20710") == 2, "Audit update/delete denials are not both tested")
    require("INSERT ALL" in trigger_test and "V_COUNT <> 2" in trigger_test, "Compound trigger multirow test missing")

    injection_test = read("sql/07_tests/12_test_sql_injection.sql").upper()
    require("OR 1=1 --" in injection_test and "OR '1'='1" in injection_test, "Injection payload tests missing")
    require("V_COUNT <> 600" in injection_test, "Injection test does not protect row count")

    app_test = read("sql/07_tests/13_test_app_security_access.sql").upper()
    for protected_object in (
        "PKG_SECURE_FACILITY_API",
        "VW_AUDIT_ACTIVITY",
        "PKG_FACILITY_DIRECTORY",
        "PKG_RHFF_SECURITY",
        "RHFF_OWNER.FACILITY",
        "RHFF_OWNER.AUDIT_LOG",
    ):
        require(protected_object in app_test, f"Application access test omits {protected_object}")

    cleanup = read("sql/05_security/99_cleanup_security.sql").upper()
    require("DROP_RHFF_PHASE7" in cleanup, "Security cleanup confirmation missing")
    require("GRANT EXECUTE ON PKG_FACILITY_DIRECTORY TO RHFF_EDITOR_ROLE" in cleanup, "Cleanup does not restore Phase 6 access")
    require("DROP TABLE" not in cleanup and "DROP USER" not in cleanup, "Security cleanup exceeds its scope")

    execution_record = read("docs/07_security/execution_record_template.md")
    trace_runbook = read("docs/07_security/trace_tkprof_runbook.md")
    require("Pending live run" in execution_record, "Execution record overstates live Oracle results")
    require("Completed on 10 December 2026" in trace_runbook, "Completed TKPROF evidence is not recorded")
    require(
        (REPOSITORY_ROOT / "trace/rhff_phase10_tkprof.txt").is_file(),
        "Sanitized TKPROF output is missing",
    )

    print(
        "Phase 7 verification passed: schedule/holiday policy, secure facade, "
        "autonomous denials, triggers, grants, injection and trace controls are present."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
