#!/usr/bin/env python3
"""Retain FASTA records meeting a minimum reference-length percentage."""

from __future__ import annotations

import argparse
import csv
from pathlib import Path


def records(path: Path):
    header = None
    parts: list[str] = []
    with path.open(encoding="utf-8") as handle:
        for raw in handle:
            line = raw.strip()
            if not line:
                continue
            if line.startswith(">"):
                if header is not None:
                    yield header, "".join(parts)
                header, parts = line[1:], []
            elif header is None:
                raise ValueError(f"Invalid FASTA: {path}")
            else:
                parts.append(line)
    if header is not None:
        yield header, "".join(parts)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("input_fasta", type=Path)
    parser.add_argument("output_fasta", type=Path)
    parser.add_argument("--reference-length", type=int, required=True)
    parser.add_argument("--minimum-percent", type=float, default=90.0)
    parser.add_argument("--summary", type=Path, required=True)
    args = parser.parse_args()

    args.output_fasta.parent.mkdir(parents=True, exist_ok=True)
    with args.output_fasta.open("w", encoding="utf-8") as out, args.summary.open(
        "w", encoding="utf-8", newline=""
    ) as report:
        writer = csv.writer(report, delimiter="\t")
        writer.writerow(["record_id", "length", "reference_percent", "status"])
        for header, sequence in records(args.input_fasta):
            percent = 100.0 * len(sequence) / args.reference_length
            keep = percent >= args.minimum_percent
            writer.writerow([header, len(sequence), f"{percent:.3f}", "kept" if keep else "removed"])
            if keep:
                out.write(f">{header}\n")
                for start in range(0, len(sequence), 80):
                    out.write(sequence[start : start + 80] + "\n")


if __name__ == "__main__":
    main()

