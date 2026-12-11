"""Static verification for the final Phase 10 submission package."""

from __future__ import annotations

import csv
import os
import re
import zipfile
from pathlib import Path


REPOSITORY_ROOT = Path(__file__).resolve().parents[1]
PRESENTATION = (
    "docs/presentation/"
    "GroupC_20251SEN209_DeJoie_RwandaHealthFacilityFinder_presentation.pptx"
)

REQUIRED_FILES = [
    "README.md",
    "data/dataset_card.md",
    "docs/research/research_log.md",
    "docs/proposal/README.md",
    "docs/business_process/facility_review_process.png",
    "docs/design/erd.png",
    "docs/pipeline/data_pipeline.png",
    "docs/phase6_report.pdf",
    PRESENTATION,
    "docs/10_final/installation_guide.md",
    "docs/10_final/user_guide.md",
    "docs/10_final/live_demo_script.md",
    "docs/10_final/defense_questions.md",
    "docs/08_apex/live_execution_record.md",
    "apex/application_export/f102.sql",
    "innovation/source/f102.sql",
    "innovation/screenshots/apex_overview.png",
    "innovation/screenshots/apex_facility_directory.png",
    "innovation/screenshots/apex_review_queue.png",
    "innovation/screenshots/apex_audit_evidence.png",
    "trace/rhff_trace_session.txt",
    "trace/rhff_phase10_tkprof.txt",
]

TEXT_SUFFIXES = {
    ".md",
    ".sql",
    ".py",
    ".ps1",
    ".mjs",
    ".js",
    ".yaml",
    ".yml",
    ".json",
    ".txt",
    ".csv",
    ".html",
    ".css",
}

SKIP_DIRECTORIES = {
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


def require(condition: bool, message: str) -> None:
    if not condition:
        raise AssertionError(message)


def read(relative_path: str) -> str:
    return (REPOSITORY_ROOT / relative_path).read_text(
        encoding="utf-8", errors="ignore"
    )


def repository_files() -> list[Path]:
    files: list[Path] = []
    for directory, child_directories, names in os.walk(REPOSITORY_ROOT):
        child_directories[:] = [
            name for name in child_directories if name not in SKIP_DIRECTORIES
        ]
        files.extend(Path(directory) / name for name in names)
    return files


def main() -> int:
    for relative_path in REQUIRED_FILES:
        path = REPOSITORY_ROOT / relative_path
        require(path.is_file() and path.stat().st_size > 0, f"Missing file: {relative_path}")

    readme = read("README.md").lower()
    for expected in (
        "20251sen209",
        "problem",
        "objectives",
        "dataset",
        "odbl",
        "reproduce the project",
        "pl/sql",
        "innovation",
        "pipeline",
        "challenges",
        "references",
    ):
        require(expected in readme, f"README section/evidence missing: {expected}")

    with (REPOSITORY_ROOT / "data/processed/rwanda_healthsites_prepared.csv").open(
        encoding="utf-8", newline=""
    ) as handle:
        require(sum(1 for _ in csv.DictReader(handle)) == 600, "Prepared CSV is not 600 rows")

    manifest = read("apex/application_manifest.yaml")
    for expected in (
        "id: 102",
        "authentication: Oracle APEX Accounts",
        "Overview",
        "Facility Directory",
        "Facility Map Data",
        "Review Queue",
        "Audit Evidence",
        "genuine_live_export",
    ):
        require(expected in manifest, f"Final APEX manifest evidence missing: {expected}")

    export = read("innovation/source/f102.sql")
    require(export.startswith("-- Student: Sangwa De Joie"), "APEX export lacks student header")
    for expected in (
        "prompt --application/set_environment",
        "APPLICATION 102 - Rwanda Health Facility Finder",
        "p_logo_text=>'Rwanda Health Facility Finder'",
        "p_step_title=>'Rwanda Health Facility Finder'",
        "Facilities loaded",
    ):
        require(expected in export, f"Final APEX export evidence missing: {expected}")
    require(len(export) > 400_000, "APEX export is unexpectedly small")

    presentation_path = REPOSITORY_ROOT / PRESENTATION
    with zipfile.ZipFile(presentation_path) as archive:
        slide_parts = [
            name
            for name in archive.namelist()
            if re.fullmatch(r"ppt/slides/slide\d+\.xml", name)
        ]
        note_parts = [
            name
            for name in archive.namelist()
            if re.fullmatch(r"ppt/notesSlides/notesSlide\d+\.xml", name)
        ]
        require(len(slide_parts) == 10, "Presentation must contain exactly ten slides")
        require(len(note_parts) == 10, "Every presentation slide must have speaker notes")

    pdf = REPOSITORY_ROOT / "docs/phase6_report.pdf"
    pdf_bytes = pdf.read_bytes()
    require(pdf_bytes[:5] == b"%PDF-", "Phase VI report is not a PDF")
    require(pdf.stat().st_size > 10_000, "Phase VI report is unexpectedly small")
    require(
        len(re.findall(rb"/Type\s*/Page\b", pdf_bytes)) == 5,
        "Phase VI report must contain five pages",
    )

    for image_path in (
        "docs/business_process/facility_review_process.png",
        "docs/design/erd.png",
        "docs/pipeline/data_pipeline.png",
        "innovation/screenshots/apex_overview.png",
    ):
        require(
            (REPOSITORY_ROOT / image_path).read_bytes()[:8] == b"\x89PNG\r\n\x1a\n",
            f"Invalid PNG: {image_path}",
        )

    files = repository_files()
    sql_files = [path for path in files if path.suffix.lower() == ".sql"]
    require(sql_files, "No SQL scripts found")
    for path in sql_files:
        first_lines = "\n".join(path.read_text(encoding="utf-8", errors="ignore").splitlines()[:8])
        require("Student: Sangwa De Joie (20251SEN209), Group C" in first_lines, f"Student header missing: {path}")
        require("Project: Rwanda Health Facility Finder" in first_lines, f"Project header missing: {path}")

    tkprof = read("trace/rhff_phase10_tkprof.txt")
    require("bind capture disabled" in tkprof, "TKPROF safety statement missing")
    require("<ORACLE_DIAGNOSTIC_TRACE>" in tkprof, "TKPROF path was not sanitized")
    require("C:\\app\\dejoie" not in tkprof, "Machine-specific trace path remains")

    text = "\n".join(
        path.read_text(encoding="utf-8", errors="ignore")
        for path in files
        if path.suffix.lower() in TEXT_SUFFIXES
    )
    require("Rhff" + "Owner2026" not in text, "Local owner credential leaked")
    require("Rhff" + "App2026" not in text, "Local application credential leaked")
    require("Kgl" + "2026" not in text, "Local APEX credential leaked")
    require(
        re.search(r"(?i)BEGIN\s+(RSA|OPENSSH|EC)\s+PRIVATE\s+KEY", text) is None,
        "Private key material detected",
    )

    print(
        "Phase 10 verification passed: final documentation, 600-row data, "
        "live APEX export/screenshots, diagrams, PDF, ten-slide deck, SQL "
        "headers, sanitized TKPROF evidence and secret controls are complete."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
