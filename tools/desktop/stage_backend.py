#!/usr/bin/env python3
"""Publishes the self-contained Hodler API for a desktop RID.

Usage:
  python3 tools/desktop/stage_backend.py --rid linux-x64 --output build/backend
"""

from __future__ import annotations

import argparse
import shutil
import subprocess
import sys
from pathlib import Path

RIDS = ["win-x64", "win-arm64", "linux-x64", "linux-arm64", "osx-x64", "osx-arm64"]


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--rid", required=True, choices=RIDS)
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()

    repo = Path(__file__).resolve().parents[2]
    output = args.output.resolve()
    if output.exists():
        shutil.rmtree(output)
    output.mkdir(parents=True)

    command = [
        "dotnet",
        "publish",
        str(repo / "Hodler.ApiService" / "Hodler.ApiService.csproj"),
        "-c",
        "Release",
        "-r",
        args.rid,
        "--self-contained",
        "true",
        "-o",
        str(output),
        "-p:DebugType=None",
        "-p:DebugSymbols=false",
        "-p:GenerateDocumentationFile=false",
    ]
    print(" ".join(command))
    subprocess.run(command, check=True, cwd=repo)

    # The API registers a SPA fallback from wwwroot; the desktop client does not
    # use it, but the file must exist for that middleware to initialize.
    wwwroot = output / "wwwroot"
    wwwroot.mkdir(exist_ok=True)
    index = wwwroot / "index.html"
    if not index.exists():
        index.write_text(
            "<!doctype html><html><head><meta charset=\"utf-8\">"
            "<title>Hodler</title></head><body></body></html>\n",
            encoding="utf-8",
        )

    print(f"staged Hodler API ({args.rid}) at {output}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
