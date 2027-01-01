#!/usr/bin/env python3
"""
build_examples.py — Engrave the example scores in examples/.

Every examples/*.ly is engraved to PDF with the repository root on
LilyPond's include path (the notations in examples/notations/ include
ChromaticNotationBase.ly by name), into the ignored
out/examples/lilypond-X.Y/. A score fails on a non-zero exit, the time
limit, or an "error:" or "programming error" line in its log, as in
run_musicxml.py.

Then the sample sheet (sample_sheet.py) is engraved for each notation in
examples/notations/, into the same folder, and fails on the same lines.

--write also asks LilyPond for a preview (the titles and the first system,
cropped) as PNG, and copies each score's PDF to examples/pdf/<name>.pdf and
its preview to docs/images/examples/<name>.png. The committed files are
engraved with LilyPond 2.24.2.

USAGE:
    python tools/build_examples.py --lilypond-version 2.24
    python tools/build_examples.py --lilypond-version 2.24 --write
"""

import argparse
import glob
import os
import shutil
import subprocess
import sys

from harvest_svg import configure_output
from run_musicxml import error_lines
from run_tests import PROJECT_ROOT, resolve_lilypond
from sample_sheet import SHEET_MUSIC, make_sheet

EXAMPLES_DIR = os.path.join(PROJECT_ROOT, "examples")
PDF_DIR = os.path.join(EXAMPLES_DIR, "pdf")
IMAGE_DIR = os.path.join(PROJECT_ROOT, "docs", "images", "examples")
PREVIEW_FLAGS = ["--png", "-dpreview", "-dresolution=150"]
ENGRAVE_SECONDS = 300


def example_scores(folder=EXAMPLES_DIR):
    """The scores: examples/*.ly, sorted (not notations/ or music/)."""
    return sorted(glob.glob(os.path.join(folder, "*.ly")))


def example_notations(folder=EXAMPLES_DIR):
    """The notations the sample sheet is engraved for, sorted."""
    return sorted(glob.glob(os.path.join(folder, "notations", "*.ly")))


def output_dir(version):
    """Where the engravings go."""
    parts = [PROJECT_ROOT, "out", "examples"]
    if version:
        parts.append(f"lilypond-{version}")
    return os.path.join(*parts)


def engrave_argv(lilypond, score, out_dir, write=False):
    """The LilyPond argv that engraves score into out_dir."""
    base = os.path.join(out_dir, os.path.splitext(os.path.basename(score))[0])
    argv = [lilypond, "-I", PROJECT_ROOT, "-dno-point-and-click", "--pdf"]
    if write:
        argv += PREVIEW_FLAGS
    return argv + [f"--output={base}", score]


def engrave(argv, seconds=ENGRAVE_SECONDS):
    """(exit code, log) of argv; a missing program or the time limit is
    exit None."""
    try:
        result = subprocess.run(argv, cwd=PROJECT_ROOT, capture_output=True,
                                encoding="utf-8", errors="replace",
                                timeout=seconds)
    except FileNotFoundError:
        return None, f"{argv[0]} not found"
    except subprocess.TimeoutExpired:
        return None, f"timed out after {seconds}s"
    return result.returncode, result.stdout + result.stderr


def judge(code, log):
    """(passed, reason) for one engraving."""
    if code != 0:
        return False, f"LilyPond exit {code}: " + "; ".join(
            error_lines(log)[:3] or log.strip().splitlines()[-1:])
    errors = error_lines(log)
    if errors:
        return False, "; ".join(errors[:3])
    return True, ""


def destinations(name):
    """Where --write puts a score's PDF and its first-system PNG."""
    return (os.path.join(PDF_DIR, name + ".pdf"),
            os.path.join(IMAGE_DIR, name + ".png"))


def main():
    configure_output()
    parser = argparse.ArgumentParser(description="Engrave examples/*.ly")
    parser.add_argument("--lilypond-version", metavar="X.Y",
        help="Run LilyPond X.Y (from CNB_LILYPOND_X_Y, else PATH)")
    parser.add_argument("--write", action="store_true",
        help="Copy the PDFs to examples/pdf/ and the first-system PNGs "
             "to docs/images/examples/")
    args = parser.parse_args()
    version = args.lilypond_version
    lilypond = resolve_lilypond(version) if version else "lilypond"
    out = output_dir(version)
    os.makedirs(out, exist_ok=True)

    scores = example_scores()
    if not scores:
        print(f"FAIL  no score in {EXAMPLES_DIR}")
        return 1
    failed = 0
    for score in scores:
        name = os.path.splitext(os.path.basename(score))[0]
        passed, reason = judge(*engrave(
            engrave_argv(lilypond, score, out, args.write)))
        if passed and args.write:
            pdf, png = destinations(name)
            for folder in (PDF_DIR, IMAGE_DIR):
                os.makedirs(folder, exist_ok=True)
            shutil.copyfile(os.path.join(out, name + ".pdf"), pdf)
            shutil.copyfile(os.path.join(out, name + ".preview.png"), png)
        failed += not passed
        print(f"{'ok  ' if passed else 'FAIL'}  {name}"
              + (f": {reason}" if reason else ""))

    notations = example_notations()
    for notation in notations:
        _, problems = make_sheet(lilypond, notation, SHEET_MUSIC, out, "pdf")
        failed += bool(problems)
        name = os.path.splitext(os.path.basename(notation))[0]
        print(f"{'FAIL' if problems else 'ok  '}  sample sheet, {name}"
              + (f": {'; '.join(problems[:3])}" if problems else ""))

    total = len(scores) + len(notations)
    print(f"RESULTS: {total - failed} passed, {failed} failed "
          f"({len(scores)} scores, {len(notations)} sample sheets)")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
