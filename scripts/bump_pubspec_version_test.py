#!/usr/bin/env python3
"""Adversarial tests for scripts/bump_pubspec_version.py."""

from __future__ import annotations

import sys
import tempfile
import unittest
from io import StringIO
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parent))

import bump_pubspec_version as bump

MINIMAL = """name: demo
version: 0.1.0+5
description: x
"""


class ResolveSemverTest(unittest.TestCase):
    def test_no_labels_is_build_only(self) -> None:
        self.assertEqual(bump.resolve_semver([]), "none")
        self.assertEqual(bump.resolve_semver(["enhancement", "bug"]), "none")

    def test_highest_label_wins(self) -> None:
        self.assertEqual(bump.resolve_semver(["semver:patch"]), "patch")
        self.assertEqual(bump.resolve_semver(["semver:minor", "semver:patch"]), "minor")
        self.assertEqual(
            bump.resolve_semver(["semver:patch", "semver:major", "semver:minor"]),
            "major",
        )

    def test_ignores_blank_and_unknown_labels(self) -> None:
        self.assertEqual(bump.resolve_semver(["", " semver:patch "]), "patch")


class BumpVersionTest(unittest.TestCase):
    def test_build_only_keeps_marketing_version(self) -> None:
        self.assertEqual(bump.bump_version("0.1.0+5", "none"), "0.1.0+6")

    def test_patch_minor_major_never_reset_build(self) -> None:
        self.assertEqual(bump.bump_version("0.1.0+5", "patch"), "0.1.1+6")
        self.assertEqual(bump.bump_version("0.1.0+5", "minor"), "0.2.0+6")
        self.assertEqual(bump.bump_version("0.1.0+5", "major"), "1.0.0+6")

    def test_missing_build_number_defaults_to_one_then_bumps(self) -> None:
        self.assertEqual(bump.bump_version("0.1.0", "none"), "0.1.0+2")

    def test_malformed_version_fails(self) -> None:
        for value in ("", "1", "1.0", "v1.0.0+1", "0.1.0-beta+1", "+1", "0.1.0+"):
            with self.subTest(value=value):
                with self.assertRaises(bump.BumpError):
                    bump.bump_version(value, "none")

    def test_unknown_semver_kind_fails(self) -> None:
        with self.assertRaises(bump.BumpError):
            bump.bump_version("0.1.0+1", "alpha")

    def test_quoted_value_is_accepted_and_unquoted_on_write(self) -> None:
        self.assertEqual(bump.bump_version('"0.1.0+1"', "none"), "0.1.0+2")
        self.assertEqual(bump.bump_version("'0.1.0+9'", "patch"), "0.1.1+10")
        self.assertEqual(bump.bump_version("'0.1.0'", "none"), "0.1.0+2")


class BumpPubspecTest(unittest.TestCase):
    def test_rewrites_only_root_version_line(self) -> None:
        text = (
            "name: demo\n"
            "version: 0.1.0+1\n"
            "dependencies:\n"
            "  foo:\n"
            "    version: 9.9.9+9\n"
        )
        updated = bump.bump_pubspec(text, "none")
        self.assertIn("version: 0.1.0+2\n", updated)
        self.assertIn("    version: 9.9.9+9\n", updated)
        self.assertEqual(updated.count("version: 0.1.0+2"), 1)

    def test_does_not_rewrite_commented_version(self) -> None:
        text = "# version: 0.1.0+1\nversion: 0.1.0+1\n"
        updated = bump.bump_pubspec(text, "none")
        self.assertTrue(updated.startswith("# version: 0.1.0+1\n"))
        self.assertIn("version: 0.1.0+2\n", updated)

    def test_preserves_inline_comment_and_spacing_prefix(self) -> None:
        text = "version:  0.1.0+1  # keep\n"
        updated = bump.bump_pubspec(text, "patch")
        self.assertEqual(updated, "version:  0.1.1+2  # keep\n")

    def test_missing_root_version_fails(self) -> None:
        with self.assertRaises(bump.BumpError):
            bump.bump_pubspec("name: demo\n", "none")

    def test_only_first_root_version_is_bumped(self) -> None:
        text = "version: 0.1.0+1\nversion: 9.0.0+1\n"
        updated = bump.bump_pubspec(text, "none")
        self.assertEqual(updated, "version: 0.1.0+2\nversion: 9.0.0+1\n")

    def test_preserves_crlf(self) -> None:
        updated = bump.bump_pubspec("version: 0.1.0+1\r\nname: x\r\n", "none")
        self.assertEqual(updated, "version: 0.1.0+2\r\nname: x\r\n")


class MainCliTest(unittest.TestCase):
    def test_writes_file_and_prints_new_version(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "pubspec.yaml"
            path.write_text(MINIMAL, encoding="utf-8")
            stdout = StringIO()
            with patch("sys.stdout", stdout):
                code = bump.main([str(path)])
            self.assertEqual(code, 0)
            self.assertEqual(stdout.getvalue().strip(), "0.1.0+6")
            self.assertIn("version: 0.1.0+6\n", path.read_text(encoding="utf-8"))

    def test_labels_select_major(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "pubspec.yaml"
            path.write_text(MINIMAL, encoding="utf-8")
            stdout = StringIO()
            with patch("sys.stdout", stdout):
                code = bump.main(
                    [str(path), "--labels", "bug,semver:minor,semver:major"]
                )
            self.assertEqual(code, 0)
            self.assertEqual(stdout.getvalue().strip(), "1.0.0+6")

    def test_rejects_semver_and_labels_together(self) -> None:
        stderr = StringIO()
        with patch("sys.stderr", stderr):
            code = bump.main(
                ["pubspec.yaml", "--semver", "patch", "--labels", "semver:patch"]
            )
        self.assertEqual(code, 1)
        self.assertIn("not both", stderr.getvalue())

    def test_missing_file_returns_nonzero(self) -> None:
        stderr = StringIO()
        with patch("sys.stderr", stderr):
            code = bump.main([str(Path("/no/such/pubspec.yaml"))])
        self.assertEqual(code, 1)

    def test_malformed_file_returns_nonzero_and_does_not_write(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "pubspec.yaml"
            original = "name: demo\nversion: 0.1.0\n"
            path.write_text(original, encoding="utf-8")
            stderr = StringIO()
            with patch("sys.stderr", stderr):
                code = bump.main([str(path), "--semver", "none"])
            self.assertEqual(code, 0)
            self.assertEqual(stderr.getvalue(), "")
            self.assertEqual(
                path.read_text(encoding="utf-8"),
                "name: demo\nversion: 0.1.0+2\n",
            )


if __name__ == "__main__":
    unittest.main()
