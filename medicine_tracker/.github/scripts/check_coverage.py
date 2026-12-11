#!/usr/bin/env python3
"""Перевіряє рядкове покриття lcov і завершується з помилкою нижче порогу."""

from __future__ import annotations

import sys
from pathlib import Path


def read_coverage(path: Path) -> tuple[int, int]:
    """Повертає (покрито, усього) рядків за файлом lcov.info."""
    hit = 0
    found = 0
    for line in path.read_text(encoding="utf-8").splitlines():
        if line.startswith("LH:"):
            hit += int(line[3:])
        elif line.startswith("LF:"):
            found += int(line[3:])
    return hit, found


def main() -> int:
    if len(sys.argv) != 3:
        print("usage: check_coverage.py <lcov.info> <min-percent>")
        return 2

    path = Path(sys.argv[1])
    threshold = float(sys.argv[2])

    if not path.is_file():
        print(f"::error::Coverage file not found: {path}")
        return 1

    hit, found = read_coverage(path)
    if found == 0:
        print("::error::No coverage data found in lcov.info")
        return 1

    percent = hit * 100 / found
    print(f"Line coverage: {percent:.1f}% ({hit}/{found})")
    print(f"Required: {threshold:.1f}%")

    if percent + 1e-9 < threshold:
        print("::error::Coverage is below the required threshold")
        return 1

    print("Coverage threshold passed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
