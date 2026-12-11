from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "tmp" / "apex_final_f102.sql.tmp"
DESTINATIONS = [
    ROOT / "innovation" / "source" / "f102.sql",
    ROOT / "apex" / "application_export" / "f102.sql",
]
HEADER = (
    "-- Student: Sangwa De Joie (20251SEN209), Group C\n"
    "-- Project: Rwanda Health Facility Finder\n"
    "-- Artifact: Genuine Oracle APEX 24.2 application export (application 102)\n"
)


def main() -> None:
    text = SOURCE.read_text(encoding="utf-8-sig")
    marker = "prompt --application/set_environment"
    start = text.find(marker)
    if start < 0:
        raise SystemExit("APEX export marker was not found")
    packaged = HEADER + text[start:].lstrip()
    for destination in DESTINATIONS:
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.write_text(packaged, encoding="utf-8", newline="\n")
        print(f"{destination}: {destination.stat().st_size} bytes")


if __name__ == "__main__":
    main()
