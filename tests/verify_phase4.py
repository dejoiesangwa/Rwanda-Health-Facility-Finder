#!/usr/bin/env python3
"""Statically verify the Build Phase 4 Oracle environment artifacts."""

from __future__ import annotations

import re
from pathlib import Path


REPOSITORY_ROOT = Path(__file__).resolve().parents[1]
ENVIRONMENT_DIR = REPOSITORY_ROOT / "sql/00_environment"

REQUIRED_FILES = [
    "README.md",
    "00_inspect_database.sql",
    "01_create_pdb_omf.sql",
    "02_create_tablespaces.sql",
    "03_create_roles.sql",
    "04_create_users.sql",
    "05_grant_privileges.sql",
    "06_verify_environment.sql",
    "07_verify_owner_connection.sql",
    "08_verify_app_connection.sql",
    "install_existing_pdb.sql",
    "90_cleanup_pdb_objects.sql",
    "99_drop_dedicated_pdb.sql",
]

INSTALL_ORDER = [
    "@@00_inspect_database.sql",
    "@@02_create_tablespaces.sql",
    "@@03_create_roles.sql",
    "@@04_create_users.sql",
    "@@05_grant_privileges.sql",
    "@@06_verify_environment.sql",
]

EXPECTED_NAMES = {
    "RHFFPDB",
    "RHFF_DATA",
    "RHFF_INDEX",
    "RHFF_OWNER",
    "RHFF_APP",
    "RHFF_READ_ROLE",
    "RHFF_EDITOR_ROLE",
}


def require(condition: bool, message: str) -> None:
    if not condition:
        raise AssertionError(message)


def main() -> int:
    for filename in REQUIRED_FILES:
        path = ENVIRONMENT_DIR / filename
        require(path.is_file() and path.stat().st_size > 0, f"Missing file: {filename}")

    sql_paths = sorted(ENVIRONMENT_DIR.glob("*.sql"))
    sql_by_name = {
        path.name: path.read_text(encoding="utf-8") for path in sql_paths
    }
    all_sql = "\n".join(sql_by_name.values())
    all_sql_upper = all_sql.upper()

    for path in sql_paths:
        text_upper = sql_by_name[path.name].upper()
        require(
            "WHENEVER SQLERROR EXIT SQL.SQLCODE" in text_upper,
            f"{path.name} does not stop on Oracle errors",
        )
        require("SET VERIFY OFF" in text_upper, f"{path.name} may echo substitutions")

    for object_name in EXPECTED_NAMES:
        require(object_name in all_sql_upper, f"Environment object is undocumented: {object_name}")

    inspect_sql = sql_by_name["00_inspect_database.sql"]
    require(
        not re.search(r"(?im)^\s*(CREATE|ALTER|DROP|GRANT|REVOKE)\s+", inspect_sql),
        "The inspection script must remain read-only",
    )

    pdb_sql = sql_by_name["01_create_pdb_omf.sql"].upper()
    require("ACCEPT P_PDB_ADMIN_PASSWORD" in pdb_sql and " HIDE" in pdb_sql, "PDB password is not hidden")
    require("DB_CREATE_FILE_DEST" in pdb_sql, "PDB creation does not verify OMF")
    require("SAVE STATE" in pdb_sql, "PDB open state is not preserved")

    users_sql = sql_by_name["04_create_users.sql"].upper()
    require(users_sql.count(" HIDE") >= 2, "Project user passwords are not hidden")
    require("UNDEFINE P_OWNER_PASSWORD" in users_sql, "Owner password variable is retained")
    require("UNDEFINE P_APP_PASSWORD" in users_sql, "App password variable is retained")

    grants_sql = sql_by_name["05_grant_privileges.sql"].upper()
    for forbidden_grant in (
        "GRANT DBA",
        "GRANT RESOURCE",
        "GRANT CONNECT",
        "GRANT UNLIMITED TABLESPACE",
    ):
        require(forbidden_grant not in grants_sql, f"Forbidden grant: {forbidden_grant}")
    require("GRANT CREATE SESSION TO RHFF_APP" in grants_sql, "App login grant missing")
    require("GRANT RHFF_EDITOR_ROLE TO RHFF_APP" in grants_sql, "App role grant missing")

    installer = sql_by_name["install_existing_pdb.sql"]
    positions = [installer.find(step) for step in INSTALL_ORDER]
    require(all(position >= 0 for position in positions), "Installer is missing a step")
    require(positions == sorted(positions), "Installer steps are out of order")
    require("@@01_create_pdb_omf.sql" not in installer, "PDB creation must remain optional")

    cleanup_sql = sql_by_name["90_cleanup_pdb_objects.sql"].upper()
    drop_pdb_sql = sql_by_name["99_drop_dedicated_pdb.sql"].upper()
    require("DROP_RHFF_ENVIRONMENT" in cleanup_sql, "Object cleanup lacks exact confirmation")
    require("DROP_RHFF_PDB" in drop_pdb_sql, "PDB cleanup lacks exact confirmation")
    require("INCLUDING CONTENTS AND DATAFILES" in cleanup_sql, "Tablespace cleanup is incomplete")
    require("INCLUDING DATAFILES" in drop_pdb_sql, "PDB cleanup is incomplete")

    require(
        not re.search(r"(?i)\bconnect\s+[^\s]+/[^\s]+", all_sql),
        "A connection password appears in SQL",
    )
    for forbidden_literal in ("password123", "welcome1", "manager123", "oracle123"):
        require(forbidden_literal not in all_sql.casefold(), f"Credential-like literal found: {forbidden_literal}")

    phase_docs = (REPOSITORY_ROOT / "docs/04_environment/README.md").read_text(
        encoding="utf-8"
    )
    require("does not claim" in phase_docs, "Documentation overstates live execution")
    record = (REPOSITORY_ROOT / "docs/04_environment/execution_record_template.md").read_text(
        encoding="utf-8"
    )
    require("Pending live run" in record, "Execution record is not pending")

    print(
        "Phase 4 verification passed: ordered scripts, least-privilege controls, "
        "hidden prompts and guarded cleanup are present."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
