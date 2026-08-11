#!/usr/bin/env python3
"""Combine one-record sample FASTA files and validate Nextstrain metadata."""

from __future__ import annotations

import argparse
import csv
from pathlib import Path


def read_one_fasta(path: Path) -> str:
    sequence = "".join(
        line.strip() for line in path.read_text(encoding="utf-8").splitlines() if not line.startswith(">")
    )
    if not sequence:
        raise ValueError(f"No sequence found in {path}")
    return sequence


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("sequence_manifest", type=Path)
    parser.add_argument("metadata", type=Path)
    parser.add_argument("output_directory", type=Path)
    args = parser.parse_args()
    args.output_directory.mkdir(parents=True, exist_ok=True)

    with args.sequence_manifest.open(encoding="utf-8") as handle:
        sequence_rows = list(csv.DictReader(handle, delimiter="\t"))
    with args.metadata.open(encoding="utf-8") as handle:
        metadata_rows = list(csv.DictReader(handle, delimiter="\t"))
    metadata_by_strain = {row["strain"]: row for row in metadata_rows}

    missing = [row["strain"] for row in sequence_rows if row["strain"] not in metadata_by_strain]
    if missing:
        raise ValueError("Metadata missing for: " + ", ".join(missing))

    with (args.output_directory / "sequences.fasta").open("w", encoding="utf-8") as out:
        for row in sequence_rows:
            out.write(f">{row['strain']}\n{read_one_fasta(Path(row['fasta_path']))}\n")

    fields = list(metadata_rows[0].keys()) if metadata_rows else []
    with (args.output_directory / "metadata.tsv").open("w", encoding="utf-8", newline="") as out:
        writer = csv.DictWriter(out, fieldnames=fields, delimiter="\t")
        writer.writeheader()
        for row in sequence_rows:
            writer.writerow(metadata_by_strain[row["strain"]])


if __name__ == "__main__":
    main()

