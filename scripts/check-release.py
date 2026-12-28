#!/usr/bin/env python3
"""Checks a Release app: signature, hardened runtime, entitlements, version and launch.

Usage: scripts/check-release.py <app> [expected version] [expected build number]
"""

import plistlib
import re
import subprocess
import sys
from pathlib import Path

ENTITLEMENTS = {
    "com.apple.security.app-sandbox": True,
    "com.apple.security.cs.disable-library-validation": True,
}
SECONDS_RUNNING = 10


def codesign(*arguments: str) -> subprocess.CompletedProcess:
    return subprocess.run(["codesign", *arguments], capture_output=True, text=True)


def problems(app: Path, expected_version: str, expected_build: str) -> list:
    found = []
    info = plistlib.loads((app / "Contents/Info.plist").read_bytes())

    signature = codesign("--verify", "--strict", "--deep", str(app))
    if signature.returncode != 0:
        found.append(f"invalid signature: {signature.stderr.strip()}")

    details = codesign("-dv", str(app)).stderr.splitlines()
    if not any("flags=" in line and "runtime" in line for line in details):
        found.append("the hardened runtime is off")

    xml = codesign("-d", "--entitlements", "-", "--xml", str(app)).stdout
    entitlements = plistlib.loads(xml.encode()) if xml else {}
    if entitlements != ENTITLEMENTS:
        found.append(f"unexpected entitlements: {entitlements}")

    version, build = info["CFBundleShortVersionString"], info["CFBundleVersion"]
    if not re.fullmatch(r"\d+\.\d+\.\d+", version):
        found.append(f"version is {version}, expected the format X.Y.Z")
    if not re.fullmatch(r"\d+", build):
        found.append(f"build number is {build}, expected a whole number")
    if expected_version and version != expected_version:
        found.append(f"version is {version}, expected {expected_version}")
    if expected_build and build != expected_build:
        found.append(f"build number is {build}, expected {expected_build}")

    executable = app / "Contents/MacOS" / info["CFBundleExecutable"]
    process = subprocess.Popen([executable], stderr=subprocess.PIPE, text=True)
    try:
        _, errors = process.communicate(timeout=SECONDS_RUNNING)
        found.append(f"the app stopped after launch, exit code {process.returncode}: {errors.strip()[:500]}")
    except subprocess.TimeoutExpired:
        process.terminate()
        process.wait()
    return found


def main() -> None:
    app = Path(sys.argv[1])
    expected_version, expected_build = (sys.argv[2:] + ["", ""])[:2]
    found = problems(app, expected_version, expected_build)
    for problem in found:
        print(f"{app.name}: {problem}", file=sys.stderr)
    if found:
        sys.exit(1)
    print(f"{app.name}: signature, hardened runtime, entitlements, version and launch are ok")


if __name__ == "__main__":
    main()
