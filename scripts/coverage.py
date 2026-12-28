#!/usr/bin/env python3
"""Runs the package tests and fails if a package has less than 80% line coverage.

Usage: scripts/coverage.py [package ...], all packages by default.
"""

import json
import subprocess
import sys
from pathlib import Path
from typing import Optional

MINIMUM = 80.0
PACKAGES = ["FinanceCore", "FinanceSecurity", "FinanceStore"]
ROOT = Path(__file__).resolve().parent.parent


def run_tests(package: Path) -> None:
    subprocess.run(
        ["swift", "test", "--package-path", package, "--enable-code-coverage",
         "--only-use-versions-from-resolved-file"],
        check=True,
    )


def line_coverage(package: Path) -> Optional[float]:
    """The percentage of covered lines, or None if the package has no code to run yet."""
    report = subprocess.run(
        ["swift", "test", "--package-path", package, "--show-codecov-path"],
        check=True, capture_output=True, text=True,
    ).stdout.strip()
    files = json.loads(Path(report).read_text())["data"][0]["files"]
    lines = {Path(file["filename"]): file["summary"]["lines"] for file in files}
    if not any(path.is_relative_to(package / "Tests") for path in lines):
        sys.exit(f"{package.name}: the coverage report doesn't contain this package")

    # The report also covers the tests and the dependencies: count only the package's own code.
    own = [count for path, count in lines.items() if path.is_relative_to(package / "Sources")]
    total = sum(count["count"] for count in own)
    return 100 * sum(count["covered"] for count in own) / total if total else None


def main() -> None:
    results = {}
    for name in sys.argv[1:] or PACKAGES:
        package = ROOT / "Packages" / name
        try:
            run_tests(package)
        except subprocess.CalledProcessError:
            sys.exit(f"{name}: tests failed")
        results[name] = line_coverage(package)

    print(f"\nLine coverage (minimum {MINIMUM:.0f}%)")
    for name, percent in results.items():
        if percent is None:
            print(f"  {name:<16} no code yet")
        else:
            print(f"  {name:<16} {percent:5.1f}%  {'ok' if percent >= MINIMUM else 'TOO LOW'}")
    if any(percent is not None and percent < MINIMUM for percent in results.values()):
        sys.exit(1)


if __name__ == "__main__":
    main()
