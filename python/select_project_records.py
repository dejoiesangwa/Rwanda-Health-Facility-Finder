#!/usr/bin/env python3
"""Create the project's deterministic 600-record Healthsites extract.

The script selects real source rows only. It ranks each row by the SHA-256
digest of its stable Healthsites UUID, takes the requested number, and writes
the selected rows back in their original source order.
"""

from __future__ import annotations

import argparse
import csv
import hashlib
import json
from pathlib import Path


DEFAULT_RECORD_COUNT = 600


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Select a deterministic, real-record subset from Rwanda Healthsites."
    )
    parser.add_argument("--input", type=Path, required=True, help="Full source CSV")
    parser.add_argument("--output", type=Path, required=True, help="Project extract CSV")
    parser.add_argument(
        "--manifest-output",
        type=Path,
        required=True,
        help="JSON file that records how the extract was selected",
    )
    parser.add_argument(
        "--count", type=int, default=DEFAULT_RECORD_COUNT, help="Rows to select"
    )
    return parser.parse_args()


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as source:
        for block in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def md5_file(path: Path) -> str:
    digest = hashlib.md5(usedforsecurity=False)
    with path.open("rb") as source:
        for block in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def main() -> int:
    args = parse_args()
    input_path = args.input.resolve(strict=True)
    output_path = args.output.resolve()
    manifest_path = args.manifest_output.resolve()

    if input_path == output_path:
        raise ValueError("Input and output paths must be different.")
    if args.count < 1:
        raise ValueError("Count must be positive.")

    with input_path.open("r", encoding="utf-8-sig", newline="") as source:
        reader = csv.DictReader(source)
        if not reader.fieldnames or "uuid" not in reader.fieldnames:
            raise ValueError("The input must contain a uuid column.")
        fieldnames = reader.fieldnames
        indexed_rows = []
        for source_line_number, row in enumerate(reader, start=2):
            uuid = (row.get("uuid") or "").strip()
            if not uuid:
                raise ValueError(f"Missing UUID on source line {source_line_number}.")
            indexed_rows.append((source_line_number, uuid, row))

    if args.count > len(indexed_rows):
        raise ValueError(
            f"Requested {args.count} rows, but the source has only {len(indexed_rows)}."
        )

    ranked = sorted(
        indexed_rows,
        key=lambda item: (hashlib.sha256(item[1].encode("utf-8")).hexdigest(), item[1]),
    )
    selected = sorted(ranked[: args.count], key=lambda item: item[0])

    output_path.parent.mkdir(parents=True, exist_ok=True)
    with output_path.open("w", encoding="utf-8", newline="") as output:
        writer = csv.DictWriter(output, fieldnames=fieldnames, lineterminator="\n")
        writer.writeheader()
        writer.writerows(item[2] for item in selected)

    selected_uuid_digest = hashlib.sha256(
        ("\n".join(sorted(item[1] for item in selected)) + "\n").encode("utf-8")
    ).hexdigest()
    manifest = {
        "selection_version": "1.0",
        "method": "Lowest SHA-256 rank of source UUID; selected rows restored to source order",
        "source_file": input_path.name,
        "source_record_count": len(indexed_rows),
        "source_file_size_bytes": input_path.stat().st_size,
        "source_md5": md5_file(input_path),
        "source_sha256": sha256_file(input_path),
        "selected_record_count": len(selected),
        "selected_source_line_numbers": [item[0] for item in selected],
        "selected_uuid_set_sha256": selected_uuid_digest,
        "output_file": output_path.name,
        "output_file_size_bytes": output_path.stat().st_size,
        "output_md5": md5_file(output_path),
        "output_sha256": sha256_file(output_path),
    }
    manifest_path.parent.mkdir(parents=True, exist_ok=True)
    manifest_path.write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
        newline="\n",
    )

    print(
        f"Selected {len(selected)} of {len(indexed_rows)} real records; "
        f"wrote {output_path}."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
