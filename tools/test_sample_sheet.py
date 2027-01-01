"""Tests for sample_sheet.py: the score it writes, its arguments, what it
refuses and what it reports (no LilyPond needed)."""

import glob
import io
import os
import tempfile
import unittest
from contextlib import redirect_stderr, redirect_stdout
from unittest import mock

import sample_sheet
from run_tests import ACCESS_VIOLATION, PROJECT_ROOT
from sample_sheet import (DEFAULT_OUT, SHEET_MUSIC, engrave, include_line,
                          main, make_sheet, output_base, parse_args,
                          score_text, written_files)

NOTATIONS = sorted(glob.glob(
    os.path.join(PROJECT_ROOT, "examples", "notations", "*.ly")))
KITE = os.path.join(PROJECT_ROOT, "examples", "notations", "kite-4-369.ly")


def touch(folder, *names):
    for name in names:
        open(os.path.join(folder, name), "w").close()


class ScoreTextTest(unittest.TestCase):

    def test_each_example_notation_then_the_sheet(self):
        self.assertEqual(len(NOTATIONS), 4)
        root = PROJECT_ROOT.replace("\\", "/")
        for path in NOTATIONS:
            with self.subTest(path):
                self.assertEqual(score_text(path, SHEET_MUSIC).splitlines(), [
                    '\\version "2.24.2"',
                    f'\\include "{root}/examples/notations/'
                    f'{os.path.basename(path)}"',
                    f'\\include "{root}/tools/sample-sheet-music.ily"'])

    def test_include_line_is_absolute(self):
        self.assertEqual(
            include_line("tune.ily"),
            '\\include "' + os.path.abspath("tune.ily").replace("\\", "/") + '"')


class OutputBaseTest(unittest.TestCase):

    def test_named_for_the_notation_and_the_music(self):
        self.assertEqual(output_base(KITE, SHEET_MUSIC, "out"),
                         os.path.join("out", "kite-4-369-sample-sheet"))
        self.assertEqual(output_base(KITE, "my/tune.ily", "out"),
                         os.path.join("out", "kite-4-369-tune"))


class WrittenFilesTest(unittest.TestCase):

    def test_pages_in_order_and_no_other_scores_files(self):
        with tempfile.TemporaryDirectory() as folder:
            touch(folder, "k-page10.png", "k-page2.png", "k.ly", "k-tune.png",
                  "k.svg", "k-1.svg")
            base = os.path.join(folder, "k")
            self.assertEqual(
                [os.path.basename(p) for p in written_files(base, "png")],
                ["k-page2.png", "k-page10.png"])
            self.assertEqual(
                [os.path.basename(p) for p in written_files(base, "svg")],
                ["k.svg", "k-1.svg"])


class EngraveTest(unittest.TestCase):

    def engrave(self, code, log, writes=True, fmt="png"):
        """engrave() with a LilyPond that exits code, printing log:
        (written names, problems, argv)."""
        with tempfile.TemporaryDirectory() as folder:
            base = os.path.join(folder, "k")
            touch(folder, "k-page9." + fmt)

            def fake_run(argv, seconds):
                self.argv = argv
                if writes:
                    touch(folder, "k." + fmt)
                return code, log

            with mock.patch("sample_sheet.run", side_effect=fake_run):
                files, problems = engrave("lilypond", base, fmt)
            return [os.path.basename(p) for p in files], problems

    def test_clean_run_lists_only_what_it_wrote(self):
        self.assertEqual(self.engrave(0, "Success"), (["k.png"], []))
        self.assertEqual(self.argv[:3], ["lilypond", "-I", PROJECT_ROOT])

    def test_format_flags(self):
        for fmt, flag in (("png", "--png"), ("svg", "-dbackend=svg"),
                          ("pdf", "--pdf")):
            self.engrave(0, "", fmt=fmt)
            self.assertIn(flag, self.argv)

    def test_error_lines_are_problems_despite_exit_zero(self):
        log = "Parsing...\nx.ly:3:1: error: bad\nprogramming error: worse\n"
        self.assertEqual(self.engrave(0, log)[1],
                         ["x.ly:3:1: error: bad", "programming error: worse"])

    def test_failure_without_an_error_line(self):
        self.assertEqual(self.engrave(None, "timed out after 300s", False)[1],
                         ["LilyPond exit None", "timed out after 300s"])

    def engrave_after(self, *codes):
        """engrave() with a LilyPond that exits with codes in turn:
        (problems, number of runs, stderr)."""
        err = io.StringIO()
        with tempfile.TemporaryDirectory() as folder:
            with mock.patch("sample_sheet.run",
                            side_effect=[(c, "log") for c in codes]) as run, \
                    mock.patch("sample_sheet.written_files",
                               side_effect=[[], ["k.png"]]), \
                    redirect_stderr(err):
                _, problems = engrave("lilypond", os.path.join(folder, "k"),
                                      "png")
        return problems, run.call_count, err.getvalue()

    def test_access_violation_is_tried_once_more(self):
        problems, runs, err = self.engrave_after(ACCESS_VIOLATION, 0)
        self.assertEqual((problems, runs), ([], 2))
        self.assertIn("trying once more", err)

    def test_second_access_violation_fails(self):
        problems, runs, _ = self.engrave_after(ACCESS_VIOLATION,
                                               ACCESS_VIOLATION)
        self.assertEqual(runs, 2)
        self.assertEqual(problems[0], f"LilyPond exit {ACCESS_VIOLATION}")

    def test_another_failure_is_not_retried(self):
        self.assertEqual(self.engrave_after(1)[1], 1)

    def test_music_of_definitions_only(self):
        files, problems = self.engrave(0, "Success", writes=False)
        self.assertEqual(files, [])
        self.assertIn("wrote nothing", problems[0])


class MakeSheetTest(unittest.TestCase):

    def test_writes_the_score_and_lists_it_first(self):
        with tempfile.TemporaryDirectory() as folder:
            out = os.path.join(folder, "new", "folder")
            base = os.path.join(out, "kite-4-369-sample-sheet")
            with mock.patch("sample_sheet.engrave",
                            return_value=([base + ".png"], [])):
                result = make_sheet("lilypond", KITE, SHEET_MUSIC, out, "png")
            self.assertEqual(result, ([base + ".ly", base + ".png"], []))
            with open(base + ".ly", encoding="utf-8") as f:
                self.assertEqual(f.read(), score_text(KITE, SHEET_MUSIC))

    def test_musicxml_is_converted_with_the_notations_include(self):
        with tempfile.TemporaryDirectory() as out:
            base = os.path.join(out, "kite-4-369-waltz")
            with mock.patch("sample_sheet.find_musicxml2ly",
                            return_value=["musicxml2ly"]), \
                    mock.patch("sample_sheet.convert",
                               return_value=(0, "")) as convert, \
                    mock.patch("sample_sheet.engrave",
                               return_value=([base + ".png"], [])):
                result = make_sheet("lilypond", KITE, SHEET_MUSIC, out, "png",
                                    "waltz.musicxml")
            self.assertEqual(result, ([base + ".ly", base + ".png"], []))
            convert.assert_called_once_with(
                ["musicxml2ly"], os.path.abspath("waltz.musicxml"),
                base + ".ly", include_line(KITE))

    def test_failed_conversion_is_not_engraved(self):
        with tempfile.TemporaryDirectory() as out:
            with mock.patch("sample_sheet.find_musicxml2ly",
                            return_value=["musicxml2ly"]), \
                    mock.patch("sample_sheet.convert",
                               return_value=(1, "Traceback\nValueError: x\n")), \
                    mock.patch("sample_sheet.engrave") as engrave_mock:
                result = make_sheet("lilypond", KITE, SHEET_MUSIC, out, "png",
                                    "waltz.xml")
            self.assertEqual(result, ([], ["musicxml2ly exit 1", "Traceback",
                                           "ValueError: x"]))
            engrave_mock.assert_not_called()


class ParseArgsTest(unittest.TestCase):

    def refusal(self, *argv):
        err = io.StringIO()
        with redirect_stderr(err), self.assertRaises(SystemExit) as caught:
            parse_args(list(argv))
        self.assertEqual(caught.exception.code, 2)
        return err.getvalue()

    def test_defaults(self):
        args = parse_args([KITE])
        self.assertEqual((args.out, args.format, args.music,
                          args.lilypond_version),
                         (DEFAULT_OUT, "png", SHEET_MUSIC, None))

    def test_missing_files(self):
        self.assertIn("no such file: gone.ly", self.refusal("gone.ly"))
        self.assertIn("no such file: gone.ily",
                      self.refusal(KITE, "--music", "gone.ily"))
        self.assertIn("no such file: gone.xml",
                      self.refusal(KITE, "--musicxml", "gone.xml"))

    def test_music_excludes_musicxml(self):
        self.assertIn("not allowed with", self.refusal(
            KITE, "--music", KITE, "--musicxml", KITE))

    def test_unknown_format(self):
        self.assertIn("--format", self.refusal(KITE, "--format", "gif"))

    def test_out_under_committed_folders(self):
        for folder in ("examples", "examples/pdf", "docs/images"):
            with self.subTest(folder):
                self.assertIn("committed", self.refusal(
                    KITE, "--out", os.path.join(PROJECT_ROOT, folder)))

    def test_out_beside_a_committed_folder(self):
        out = os.path.join(PROJECT_ROOT, "examples-mine")
        self.assertEqual(parse_args([KITE, "--out", out]).out, out)


class MainTest(unittest.TestCase):

    def run_main(self, problems):
        out, err = io.StringIO(), io.StringIO()
        with mock.patch.multiple(
                sample_sheet, configure_output=mock.DEFAULT,
                make_sheet=mock.Mock(return_value=(["k.ly"], problems))), \
                redirect_stdout(out), redirect_stderr(err):
            return main([KITE]), out.getvalue(), err.getvalue()

    def test_prints_the_files(self):
        self.assertEqual(self.run_main([]), (0, "k.ly\n", ""))

    def test_problems_exit_one(self):
        self.assertEqual(self.run_main(["x.ly:3:1: error: bad"]),
                         (1, "k.ly\n", "x.ly:3:1: error: bad\n"))


if __name__ == "__main__":
    unittest.main()
