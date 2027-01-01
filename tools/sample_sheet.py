#!/usr/bin/env python3
"""
sample_sheet.py — See a notation: engrave a sample sheet for it.

Given a notation's LilyPond file (a Configurator export, or one written by
hand that includes ChromaticNotationBase.ly, as they all do), it writes a
small score that includes the notation and the music, engraves it with this
repository's root on LilyPond's include path, and prints the files written.

The music is the built-in sheet, tools/sample-sheet-music.ily: the
chromatic scale, the durations, the intervals, the key signatures the
notation sets, and a tune. --music names a file of your own in its place.
It is included as it stands, so it holds music or a \\score, not only
definitions. --musicxml names a MusicXML file instead: the musicxml2ly
beside the chosen LilyPond converts it, as run_musicxml.py does, and the
converted score gets the notation's include.

The score and its engraving go to --out as <notation>-<music>.ly and .png,
.svg or .pdf, the ignored out/sample-sheet/ by default. Exit 1, with
LilyPond's own lines, on an "error:" or a "programming error".

USAGE:
    python tools/sample_sheet.py examples/notations/kite-4-369.ly
    python tools/sample_sheet.py my-notation.ly --format pdf --out sheets
    python tools/sample_sheet.py my-notation.ly --music my-tune.ily
    python tools/sample_sheet.py my-notation.ly --musicxml my-score.musicxml
"""

import argparse
import os
import re
import sys

from harvest_svg import configure_output
from run_musicxml import (ENGRAVE_SECONDS, convert, error_lines,
                          find_musicxml2ly, run)
from run_tests import ACCESS_VIOLATION, PROJECT_ROOT, resolve_lilypond

SHEET_MUSIC = os.path.join(PROJECT_ROOT, "tools", "sample-sheet-music.ily")
DEFAULT_OUT = os.path.join(PROJECT_ROOT, "out", "sample-sheet")
# Folders of committed pictures and scores, which this tool never writes.
KEPT_DIRS = [os.path.join(PROJECT_ROOT, "examples"),
             os.path.join(PROJECT_ROOT, "docs", "images")]
FORMAT_FLAGS = {"png": ["--png", "-dresolution=150"],
                "svg": ["-dbackend=svg"],
                "pdf": ["--pdf"]}


def include_line(path):
    """The \\include of path, absolute, as LilyPond reads it on any system."""
    return '\\include "' + os.path.abspath(path).replace("\\", "/") + '"'


def score_text(notation, music):
    """The score: the notation, which includes the engine, then the music."""
    return "\n".join(['\\version "2.24.2"', include_line(notation),
                      include_line(music), ""])


def output_base(notation, music, out_dir):
    """The score's path without its extension: <notation>-<music>."""
    stem = [os.path.splitext(os.path.basename(p))[0] for p in (notation, music)]
    if music == SHEET_MUSIC:
        stem[1] = "sample-sheet"
    return os.path.join(out_dir, "-".join(stem))


def written_files(base, fmt):
    """What LilyPond wrote for base: {base}.png, or a file for each page,
    {base}-page1.png ({base}-1.svg)."""
    name = re.compile(re.escape(os.path.basename(base))
                      + r"(-(?:page)?(\d+))?\." + fmt)
    folder = os.path.dirname(base)
    found = [m for m in map(name.fullmatch, os.listdir(folder)) if m]
    return [os.path.join(folder, m.group())
            for m in sorted(found, key=lambda m: int(m.group(2) or 0))]


def engrave(lilypond, base, fmt):
    """Engrave {base}.ly beside itself, earlier pages removed: (the files
    written, the lines that say why it failed, [] when it did not). A run
    that ends with an access violation is tried once more, as run_tests.py
    does."""
    for path in written_files(base, fmt):
        os.remove(path)
    argv = [lilypond, "-I", PROJECT_ROOT, "-dno-point-and-click",
            *FORMAT_FLAGS[fmt], f"--output={base}", base + ".ly"]
    code, log = run(argv, ENGRAVE_SECONDS)
    if code == ACCESS_VIOLATION:
        print(f"LilyPond crashed on {os.path.basename(base)}.ly (exit {code}, "
              "an access violation); trying once more", file=sys.stderr)
        code, log = run(argv, ENGRAVE_SECONDS)
    files = written_files(base, fmt)
    problems = error_lines(log)
    if code != 0 and not problems:
        problems = [f"LilyPond exit {code}"] + log.strip().splitlines()[-3:]
    if not problems and not files:
        problems = ["LilyPond wrote nothing: the music has to hold notes or "
                    "a \\score, not only definitions"]
    return files, problems


def make_sheet(lilypond, notation, music, out_dir, fmt, musicxml=None):
    """Write the score, from musicxml when given and else from music, and
    engrave it: (files, problems), as engrave."""
    os.makedirs(out_dir, exist_ok=True)
    base = output_base(notation, musicxml or music, out_dir)
    if musicxml:
        code, log = convert(find_musicxml2ly(lilypond),
                            os.path.abspath(musicxml), base + ".ly",
                            include_line(notation))
        if code != 0:
            return [], ([f"musicxml2ly exit {code}"]
                        + log.strip().splitlines()[-3:])
    else:
        with open(base + ".ly", "w", encoding="utf-8") as f:
            f.write(score_text(notation, music))
    files, problems = engrave(lilypond, base, fmt)
    return [base + ".ly"] + files, problems


def is_inside(path, folder):
    """Whether path is folder or lies under it."""
    path, folder = (os.path.normcase(os.path.realpath(p))
                    for p in (path, folder))
    return path == folder or path.startswith(folder + os.sep)


def parse_args(argv=None):
    parser = argparse.ArgumentParser(
        description="Engrave a sample sheet for a notation")
    parser.add_argument("notation", help="The notation's LilyPond file")
    parser.add_argument("--out", metavar="FOLDER", default=DEFAULT_OUT,
        help="Where the score and its engraving go "
             "(default: out/sample-sheet/ in this repository)")
    parser.add_argument("--format", choices=list(FORMAT_FLAGS), default="png")
    source = parser.add_mutually_exclusive_group()
    source.add_argument("--music", metavar="FILE.ily", default=SHEET_MUSIC,
        help="Engrave this music in place of the built-in sheet")
    source.add_argument("--musicxml", metavar="FILE",
        help="Convert this MusicXML file and engrave it")
    parser.add_argument("--lilypond-version", metavar="X.Y",
        help="Run LilyPond X.Y (from CNB_LILYPOND_X_Y, else PATH)")
    args = parser.parse_args(argv)
    for path in (args.notation, args.music, args.musicxml):
        if path and not os.path.isfile(path):
            parser.error(f"no such file: {path}")
    args.out = os.path.abspath(args.out)
    for folder in KEPT_DIRS:
        if is_inside(args.out, folder):
            parser.error(f"--out is under {folder}, which holds committed "
                         "files: name another folder")
    return args


def main(argv=None):
    configure_output()
    args = parse_args(argv)
    version = args.lilypond_version
    lilypond = resolve_lilypond(version) if version else "lilypond"
    files, problems = make_sheet(lilypond, args.notation, args.music,
                                 args.out, args.format, args.musicxml)
    for line in problems:
        print(line, file=sys.stderr)
    for path in files:
        print(path)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
