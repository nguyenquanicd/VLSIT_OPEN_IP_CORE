#!/usr/bin/env python3
"""Initialize pinned submodules or advance them to their configured branch tips."""

from __future__ import annotations

import argparse
import subprocess
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


def run_git(arguments: list[str]) -> None:
    print("+ git " + " ".join(arguments), flush=True)
    subprocess.run(["git", *arguments], cwd=ROOT, check=True)


def submodule_paths() -> list[str]:
    result = subprocess.run(
        ["git", "config", "--file", ".gitmodules", "--get-regexp", r"^submodule\..*\.path$"],
        cwd=ROOT,
        check=False,
        capture_output=True,
        text=True,
    )
    if result.returncode == 1:
        return []
    if result.returncode != 0:
        raise subprocess.CalledProcessError(result.returncode, result.args)
    return [line.split(maxsplit=1)[1] for line in result.stdout.splitlines()]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--latest",
        action="store_true",
        help="update each submodule to the latest commit on its configured branch",
    )
    parser.add_argument(
        "--stage",
        action="store_true",
        help="stage changed submodule commit pointers after updating",
    )
    parser.add_argument(
        "--jobs",
        type=int,
        default=4,
        help="maximum number of parallel submodule operations (default: 4)",
    )
    args = parser.parse_args()

    if args.jobs < 1:
        parser.error("--jobs must be at least 1")

    run_git(["submodule", "sync", "--recursive"])
    update = ["submodule", "update", "--init", "--checkout", "--recursive", "--jobs", str(args.jobs)]
    if args.latest:
        update.insert(3, "--remote")
    run_git(update)

    if args.latest and args.stage:
        paths = submodule_paths()
        if paths:
            run_git(["add", "--", *paths])
            print(f"Staged updated submodule pointers for {len(paths)} modules.")
        else:
            print("No submodules are configured yet.")
    elif args.latest:
        print("Updated submodule working trees. Review and commit changed gitlink pointers when ready.")

    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except subprocess.CalledProcessError as exc:
        print(f"Command failed with exit status {exc.returncode}: {exc.cmd}", file=sys.stderr)
        raise SystemExit(exc.returncode)