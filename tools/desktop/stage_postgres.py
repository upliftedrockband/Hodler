#!/usr/bin/env python3
"""Downloads, verifies and stages a minimal portable PostgreSQL distribution.

The binaries come from theseus-rs/postgresql-binaries (PostgreSQL License,
permissive; notices are staged beside the binaries). Usage:

  python3 tools/desktop/stage_postgres.py --target linux-x64 --output build/postgres
"""

from __future__ import annotations

import argparse
import hashlib
import shutil
import sys
import tarfile
import tempfile
import urllib.request
from pathlib import Path

PG_VERSION = "17.12.0"
RELEASE_BASE = (
    "https://github.com/theseus-rs/postgresql-binaries/releases/download/"
    f"{PG_VERSION}"
)

TARGETS = {
    "windows-x64": (
        "x86_64-pc-windows-msvc",
        "11c843939c303aceb70ad79d4c3c27da4b7dec2ffb2d5022ec8edd501517b21b",
    ),
    "windows-arm64": (
        "aarch64-pc-windows-msvc",
        "65de60f8b27d64266483f1f34d49ea69d207984f7485210f110a3f75abdbfda1",
    ),
    "linux-x64": (
        "x86_64-unknown-linux-gnu",
        "af316b6e42266ec0a153bdc9194e0b1b5f12c9ce4f0b13d9a96dfca77d9aaecc",
    ),
    "linux-arm64": (
        "aarch64-unknown-linux-gnu",
        "9b3ca376cbdecb297711f9b09bfe834ae0f7c231042de58b7cb4bb2c0a526301",
    ),
    "macos-x64": (
        "x86_64-apple-darwin",
        "34ba0eca0f15776b4ab9a07b2decc6fb0b1910a57870ad7d7dacb7399b43c9bd",
    ),
    "macos-arm64": (
        "aarch64-apple-darwin",
        "2f752033b208f9a6a12ef64a9ee23bf19149cff160841980db1e221bf7d24809",
    ),
}

BINARIES = ["postgres", "initdb", "pg_ctl", "pg_isready", "createdb"]


def sha256_of(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def download(url: str, destination: Path, expected_sha: str) -> None:
    if destination.exists():
        if sha256_of(destination) == expected_sha:
            return
        destination.unlink()
    destination.parent.mkdir(parents=True, exist_ok=True)
    print(f"downloading {url}")
    with urllib.request.urlopen(url) as response, destination.open("wb") as sink:
        shutil.copyfileobj(response, sink)
    actual = sha256_of(destination)
    if actual != expected_sha:
        destination.unlink(missing_ok=True)
        raise SystemExit(
            f"checksum mismatch for {url}: expected {expected_sha}, got {actual}"
        )


def stage(target: str, output: Path, cache_dir: Path) -> None:
    triple, expected_sha = TARGETS[target]
    archive_name = f"postgresql-{PG_VERSION}-{triple}.tar.gz"
    archive = cache_dir / archive_name
    download(f"{RELEASE_BASE}/{archive_name}", archive, expected_sha)

    if output.exists():
        shutil.rmtree(output)
    output.mkdir(parents=True, exist_ok=True)

    with tempfile.TemporaryDirectory(prefix="hodler-pg-") as temp_name:
        temp = Path(temp_name)
        with tarfile.open(archive, "r:gz") as tar:
            tar.extractall(temp)
        roots = [p for p in temp.iterdir() if p.is_dir()]
        if len(roots) != 1:
            raise SystemExit(f"unexpected archive layout in {archive}")
        root = roots[0]

        bin_suffix = ".exe" if "windows" in target else ""
        bin_out = output / "bin"
        bin_out.mkdir(parents=True, exist_ok=True)
        for name in BINARIES:
            source = root / "bin" / f"{name}{bin_suffix}"
            if not source.exists():
                raise SystemExit(f"missing PostgreSQL binary: {source}")
            shutil.copy2(source, bin_out / source.name)
        if "windows" in target:
            # Windows keeps its runtime DLLs beside the executables (plus a
            # DLLs/ directory for extension modules such as ICU/OpenSSL).
            for source in (root / "bin").iterdir():
                if source.is_file() and source.suffix.lower() in (".dll", ".pyd"):
                    shutil.copy2(source, bin_out / source.name)
                elif source.is_dir() and source.name == "DLLs":
                    dlls_out = bin_out / "DLLs"
                    dlls_out.mkdir(exist_ok=True)
                    for child in source.iterdir():
                        if child.is_file() and child.suffix.lower() == ".dll":
                            shutil.copy2(child, dlls_out / child.name)

        # Keep the shared libraries and server modules; drop link-time archives.
        def ignore_lib(_directory: str, names: list[str]) -> set[str]:
            ignored = set()
            for name in names:
                if name.endswith(".a") or name.endswith(".lib") or name in (
                    "pkgconfig",
                    "pgxs",
                ):
                    ignored.add(name)
            return ignored

        shutil.copytree(root / "lib", output / "lib", ignore=ignore_lib)
        shutil.copytree(root / "share", output / "share")

        for notice in ("COPYRIGHT", "LICENSE", "dependency-notices"):
            source = root / notice
            if source.is_dir():
                shutil.copytree(source, output / notice)
            elif source.exists():
                shutil.copy2(source, output / notice)

    size_mb = sum(p.stat().st_size for p in output.rglob("*") if p.is_file()) / (
        1024 * 1024
    )
    print(f"staged PostgreSQL {PG_VERSION} ({target}) at {output} ({size_mb:.1f} MB)")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--target", required=True, choices=sorted(TARGETS))
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--cache-dir", type=Path)
    args = parser.parse_args()
    repo = Path(__file__).resolve().parents[2]
    cache = args.cache_dir or repo / "Hodler.Mobile" / "build" / "desktop-cache" / "postgresql"
    stage(args.target, args.output.resolve(), cache.resolve())
    return 0


if __name__ == "__main__":
    sys.exit(main())
