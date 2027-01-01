"""Tests for build_examples.py's score discovery, LilyPond argv, judging and
destinations (no LilyPond needed)."""

import io
import os
import subprocess
import sys
import tempfile
import unittest
from contextlib import redirect_stdout
from unittest import mock

import build_examples
from build_examples import (IMAGE_DIR, PDF_DIR, PREVIEW_FLAGS, destinations,
                            engrave, engrave_argv, example_notations,
                            example_scores, judge, output_dir)
from run_tests import PROJECT_ROOT
from sample_sheet import SHEET_MUSIC


class ExampleScoresTest(unittest.TestCase):

    def test_only_the_scores_at_the_top_of_the_folder(self):
        with tempfile.TemporaryDirectory() as folder:
            for sub in ("notations", "music"):
                os.makedirs(os.path.join(folder, sub))
            for path in ("b.ly", "a.ly", "notations/kite.ly",
                         "music/piece.ily", "README.md"):
                open(os.path.join(folder, path), "w").close()
            self.assertEqual(
                [os.path.basename(p) for p in example_scores(folder)],
                ["a.ly", "b.ly"])

    def test_the_notations_are_those_in_their_folder(self):
        self.assertEqual(
            [os.path.basename(p) for p in example_notations()],
            ["kite-4-369.ly", "oval-3-3579.ly", "oval-3-48.ly",
             "oval-4-369.ly"])


class EngraveArgvTest(unittest.TestCase):

    def test_root_on_include_path_and_output_base(self):
        argv = engrave_argv("lilypond", os.path.join("examples", "x.ly"), "out")
        self.assertEqual(argv[:3], ["lilypond", "-I", PROJECT_ROOT])
        self.assertIn("-dno-point-and-click", argv)
        self.assertIn("--output=" + os.path.join("out", "x"), argv)
        self.assertEqual(argv[-1], os.path.join("examples", "x.ly"))

    def test_preview_flags_only_with_write(self):
        plain = engrave_argv("lilypond", "x.ly", "out")
        written = engrave_argv("lilypond", "x.ly", "out", write=True)
        for flag in PREVIEW_FLAGS:
            self.assertNotIn(flag, plain)
            self.assertIn(flag, written)


class EngraveTest(unittest.TestCase):

    def test_timeout_is_exit_none(self):
        with mock.patch("build_examples.subprocess.run",
                        side_effect=subprocess.TimeoutExpired("lilypond", 1)):
            code, log = engrave(["lilypond", "x.ly"], seconds=1)
        self.assertIsNone(code)
        self.assertIn("timed out", log)


class JudgeTest(unittest.TestCase):

    def test_clean_exit_passes(self):
        self.assertEqual(judge(0, "Success: compilation successfully completed"),
                         (True, ""))

    def test_nonzero_exit_fails(self):
        passed, reason = judge(1, "x.ly:3:1: error: unknown escaped string")
        self.assertFalse(passed)
        self.assertIn("exit 1", reason)

    def test_timeout_fails(self):
        passed, reason = judge(None, "timed out after 300s")
        self.assertFalse(passed)
        self.assertIn("timed out", reason)

    def test_error_line_fails_despite_exit_zero(self):
        self.assertFalse(judge(0, "x.ly:3:1: error: bad thing")[0])

    def test_programming_error_line_fails_despite_exit_zero(self):
        self.assertFalse(judge(0, "programming error: No viable beam")[0])


class FoldersTest(unittest.TestCase):

    def test_default_output_folder(self):
        self.assertEqual(output_dir("2.26"), os.path.join(
            PROJECT_ROOT, "out", "examples", "lilypond-2.26"))

    def test_write_destinations(self):
        self.assertEqual(PDF_DIR, os.path.join(PROJECT_ROOT, "examples", "pdf"))
        self.assertEqual(IMAGE_DIR, os.path.join(
            PROJECT_ROOT, "docs", "images", "examples"))
        self.assertEqual(destinations("fur-elise-oval-3-48"), (
            os.path.join(PDF_DIR, "fur-elise-oval-3-48.pdf"),
            os.path.join(IMAGE_DIR, "fur-elise-oval-3-48.png")))


class MainWriteTest(unittest.TestCase):

    def test_write_copies_the_pdf_and_the_preview(self):
        with tempfile.TemporaryDirectory() as tmp:
            out, pdf_dir, image_dir = (os.path.join(tmp, d)
                                       for d in ("out", "pdf", "images"))
            score = os.path.join(tmp, "piece-kite.ly")

            def fake_engrave(argv):
                self.assertIn("-dpreview", argv)
                with open(os.path.join(out, "piece-kite.pdf"), "wb") as f:
                    f.write(b"%PDF-score")
                with open(os.path.join(out, "piece-kite.preview.png"), "wb") as f:
                    f.write(b"\x89PNG-preview")
                return 0, "Success: compilation successfully completed"

            with mock.patch.multiple(
                    build_examples, PDF_DIR=pdf_dir, IMAGE_DIR=image_dir,
                    configure_output=mock.DEFAULT,
                    resolve_lilypond=mock.Mock(return_value="lilypond"),
                    output_dir=mock.Mock(return_value=out),
                    example_scores=mock.Mock(return_value=[score]),
                    example_notations=mock.Mock(return_value=[]),
                    engrave=fake_engrave), \
                    mock.patch.object(sys, "argv", ["build_examples.py",
                                                    "--lilypond-version", "2.24",
                                                    "--write"]), \
                    redirect_stdout(io.StringIO()):
                self.assertEqual(build_examples.main(), 0)

            with open(os.path.join(pdf_dir, "piece-kite.pdf"), "rb") as f:
                self.assertEqual(f.read(), b"%PDF-score")
            with open(os.path.join(image_dir, "piece-kite.png"), "rb") as f:
                self.assertEqual(f.read(), b"\x89PNG-preview")


class MainSampleSheetTest(unittest.TestCase):

    def run_main(self, problems):
        """main() with one clean score and one notation whose sheet has
        problems: (exit code, output)."""
        out = io.StringIO()
        with tempfile.TemporaryDirectory() as tmp, \
                mock.patch.multiple(
                    build_examples, configure_output=mock.DEFAULT,
                    output_dir=mock.Mock(return_value=tmp),
                    example_scores=mock.Mock(return_value=["piece.ly"]),
                    example_notations=mock.Mock(return_value=["n/kite.ly"]),
                    engrave=mock.Mock(return_value=(0, "")),
                    make_sheet=mock.Mock(return_value=([], problems))), \
                mock.patch.object(sys, "argv", ["build_examples.py"]), \
                redirect_stdout(out):
            code = build_examples.main()
            build_examples.make_sheet.assert_called_once_with(
                "lilypond", "n/kite.ly", SHEET_MUSIC, tmp, "pdf")
        return code, out.getvalue()

    def test_a_clean_sheet_passes(self):
        code, out = self.run_main([])
        self.assertEqual(code, 0)
        self.assertIn("ok    sample sheet, kite\n", out)
        self.assertIn("2 passed, 0 failed", out)

    def test_an_error_line_fails_the_run(self):
        code, out = self.run_main(["x.ly:3:1: error: bad"])
        self.assertEqual(code, 1)
        self.assertIn("FAIL  sample sheet, kite: x.ly:3:1: error: bad", out)


if __name__ == "__main__":
    unittest.main()
