#!/usr/bin/env python3
"""Increment the root Flutter version in pubspec.yaml.

Always bumps the build number (+n). Optionally bumps x.y.z when a semver
kind is given, either explicitly (--semver) or via PR labels (--labels).

Usage:
  python3 scripts/bump_pubspec_version.py pubspec.yaml
  python3 scripts/bump_pubspec_version.py pubspec.yaml --labels "semver:patch"
  python3 scripts/bump_pubspec_version.py pubspec.yaml --semver minor
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

SEMVER_NONE = "none"
SEMVER_KINDS = (SEMVER_NONE, "patch", "minor", "major")
LABEL_RANK = {
    "semver:patch": 1,
    "semver:minor": 2,
    "semver:major": 3,
}
VERSION_VALUE = re.compile(
    r"^(?P<quote>['\"]?)(?P<major>0|[1-9]\d*)\.(?P<minor>0|[1-9]\d*)\.(?P<patch>0|[1-9]\d*)"
    r"(?:\+(?P<build>0|[1-9]\d*))?(?P=quote)$"
)
ROOT_VERSION_LINE = re.compile(r"^(version:\s*)(.+)$")


class BumpError(ValueError):
    """Invalid pubspec version line or CLI arguments."""


def resolve_semver(labels: list[str]) -> str:
    """Return the highest semver:* label, or none."""
    best_rank = 0
    best = SEMVER_NONE
    for raw in labels:
        name = raw.strip()
        rank = LABEL_RANK.get(name)
        if rank is not None and rank > best_rank:
            best_rank = rank
            best = name.split(":", 1)[1]
    return best


def parse_version(value: str) -> tuple[int, int, int, int]:
    stripped = value.strip()
    match = VERSION_VALUE.fullmatch(stripped)
    if match is None:
        raise BumpError(
            f"expected unquoted or quoted x.y.z or x.y.z+n, got {value!r}"
        )
    build_group = match.group("build")
    # Flutter treats plain x.y.z as build number 1 on Android.
    build = int(build_group) if build_group is not None else 1
    return (
        int(match.group("major")),
        int(match.group("minor")),
        int(match.group("patch")),
        build,
    )


def format_version(major: int, minor: int, patch: int, build: int) -> str:
    return f"{major}.{minor}.{patch}+{build}"


def bump_version(value: str, semver: str) -> str:
    if semver not in SEMVER_KINDS:
        raise BumpError(f"unknown semver kind {semver!r}")
    major, minor, patch, build = parse_version(value)
    if semver == "major":
        major, minor, patch = major + 1, 0, 0
    elif semver == "minor":
        minor, patch = minor + 1, 0
    elif semver == "patch":
        patch += 1
    return format_version(major, minor, patch, build + 1)


def _split_value_and_comment(rest: str) -> tuple[str, str]:
    """Split `0.1.0+1  # comment` into (`0.1.0+1`, `  # comment`)."""
    in_single = False
    in_double = False
    for index, char in enumerate(rest):
        if char == "'" and not in_double:
            in_single = not in_single
        elif char == '"' and not in_single:
            in_double = not in_double
        elif char == "#" and not in_single and not in_double:
            value = rest[:index].rstrip()
            comment = rest[len(value) :]
            return value, comment
    return rest.rstrip(), rest[len(rest.rstrip()) :]


def bump_pubspec(text: str, semver: str = SEMVER_NONE) -> str:
    found = False
    out: list[str] = []
    for line in text.splitlines(keepends=True):
        if line.endswith("\r\n"):
            newline = "\r\n"
            raw = line[:-2]
        elif line.endswith("\n"):
            newline = "\n"
            raw = line[:-1]
        elif line.endswith("\r"):
            newline = "\r"
            raw = line[:-1]
        else:
            newline = ""
            raw = line

        if found or raw[:1].isspace() or raw.lstrip().startswith("#"):
            out.append(line)
            continue

        match = ROOT_VERSION_LINE.fullmatch(raw)
        if match is None:
            out.append(line)
            continue

        prefix, rest = match.group(1), match.group(2)
        value, suffix = _split_value_and_comment(rest)
        new_value = bump_version(value, semver)
        out.append(f"{prefix}{new_value}{suffix}{newline}")
        found = True

    if not found:
        raise BumpError("no root-level version: line in pubspec")
    return "".join(out)


def root_version_value(text: str) -> str:
    for raw in text.splitlines():
        if raw[:1].isspace() or raw.lstrip().startswith("#"):
            continue
        match = ROOT_VERSION_LINE.fullmatch(raw)
        if match is None:
            continue
        value, _ = _split_value_and_comment(match.group(2))
        return value.strip().strip("'\"")
    raise BumpError("no root-level version: line in pubspec")


def bump_file(path: Path, semver: str = SEMVER_NONE) -> str:
    updated = bump_pubspec(path.read_text(encoding="utf-8"), semver)
    path.write_text(updated, encoding="utf-8")
    return root_version_value(updated)


def parse_args(argv: list[str] | None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "path",
        nargs="?",
        default="pubspec.yaml",
        type=Path,
        help="pubspec.yaml path (default: pubspec.yaml)",
    )
    parser.add_argument(
        "--labels",
        default="",
        help="comma-separated GitHub label names; semver:* selects a marketing bump",
    )
    parser.add_argument(
        "--semver",
        choices=SEMVER_KINDS,
        help="explicit marketing bump (mutually exclusive with --labels)",
    )
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv)
    labels = [part for part in args.labels.split(",") if part.strip()]
    if args.semver is not None and labels:
        print("error: pass --semver or --labels, not both", file=sys.stderr)
        return 1
    semver = args.semver if args.semver is not None else resolve_semver(labels)
    try:
        new_version = bump_file(args.path, semver)
    except OSError as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 1
    except BumpError as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 1
    print(new_version)
    return 0


if __name__ == "__main__":
    sys.exit(main())
