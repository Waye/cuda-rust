# SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
# SPDX-License-Identifier: Apache-2.0

"""Compile one practice file in a temporary directory. No GPU or network."""
import argparse
from pathlib import Path
import subprocess
import sys
import tempfile


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("day", type=int, choices=range(1, 29), metavar="1..28")
    p.add_argument("--check", action="store_true", help="compile only")
    args = p.parse_args()
    src = Path(__file__).resolve().with_name(f"day{args.day:02}.rs")
    with tempfile.TemporaryDirectory(prefix="cuda-rust-practice-") as td:
        exe = Path(td) / ("lab.exe" if sys.platform == "win32" else "lab")
        try:
            result = subprocess.run(
                ["rustc", "--edition=2021", "--test", str(src), "-o", str(exe)],
                cwd=src.parent,
            )
        except FileNotFoundError:
            p.error("rustc not found. Check the Rust toolchain in the course README.")
        if result.returncode or args.check:
            if result.returncode == 0:
                print(f"Day {args.day:02}: compiled, tests not run")
            return result.returncode
        if "todo!()" in src.read_text(encoding="utf-8"):
            print("Starter: replace todo!() first. Test failures are expected.", flush=True)
        return subprocess.run([str(exe), "--test-threads=1"], cwd=td).returncode


if __name__ == "__main__":
    sys.exit(main())
