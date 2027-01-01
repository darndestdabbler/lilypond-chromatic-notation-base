# Using the engine with an AI

An AI that has a terminal can engrave music in a chromatic notation by
itself: it writes the score as text, runs LilyPond, reads the log, corrects
the score and looks at the picture. This page says what to give it, the
loop it works in, what the engine does not do, and three prompts that work.
It is written for the person who asks and for the AI that reads it.

## Contents

- [What to give the AI](#what-to-give-the-ai)
- [The loop](#the-loop): [the notation](#1-get-the-notation), [the music](#2-write-the-music), [engrave](#3-engrave), [the log](#4-read-the-log), [the picture](#5-look-at-the-picture)
- [What the engine does not do](#what-the-engine-does-not-do)
- [Three prompts that work](#three-prompts-that-work)
- [Windows, macOS and Linux](#windows-macos-and-linux)

## What to give the AI

Give it these by their addresses, or the files themselves if it cannot open
a web page:

| What | Address | What it is for |
|---|---|---|
| This page | <https://github.com/darndestdabbler/lilypond-chromatic-notation-base/blob/main/docs/using-with-ai.md> | the loop, the commands and the prompts |
| The README's reference | <https://github.com/darndestdabbler/lilypond-chromatic-notation-base/blob/main/README.md#configuration-model> | every setting a notation or a score can make |
| The examples' index | <https://github.com/darndestdabbler/lilypond-chromatic-notation-base/blob/main/examples/README.md> | what each example shows, so the AI can start from the nearest |
| The example scores | <https://github.com/darndestdabbler/lilypond-chromatic-notation-base/tree/main/examples> | whole scores that engrave, and their music in `music/` |
| The example notations | <https://github.com/darndestdabbler/lilypond-chromatic-notation-base/tree/main/examples/notations> | four notations, ready to include |

The AI also needs a terminal with LilyPond 2.24 or 2.26, and a clone of
this repository; Python 3.8 or later for the sample sheet and for MusicXML.

```bash
git clone https://github.com/darndestdabbler/lilypond-chromatic-notation-base.git
cd lilypond-chromatic-notation-base
lilypond --version
```

Every command on this page runs from that folder. From any other, write the
engine's folder in place of the `.` in `-I .`, and give each file's path.

An AI with no terminal can still write the score. The person then engraves
it and gives the AI the log, and the AI says that it has not checked the
file.

## The loop

### 1. Get the notation

A notation is one `.ly` file. There are three ways to have one:

- **An example**: a file in `examples/notations/`.
- **The Configurator's page**: open the notation at
  <https://configurator.darndestdabbler.org/> and press **Export for LilyPond**.
- **The Configurator's command**, from a clone of
  [its repository](https://github.com/darndestdabbler/chromatic-notation-configurator#from-a-terminal),
  with Node.js 18 or later and `npm install` run once:

  ```bash
  node cnb/cli/cnb.mjs export my-notation.json my-notation.ly
  ```

Do not write or edit this file by hand. To design a notation or change one,
change its JSON and export it again; the Configurator has
[its own guide for an AI](https://github.com/darndestdabbler/chromatic-notation-configurator/blob/main/docs/playbook/ai-assisted-workflow.md).

To see a notation before engraving music in it:

```bash
python tools/sample_sheet.py examples/notations/oval-4-369.ly
```

It prints the path of the picture it made.

### 2. Write the music

Write ordinary LilyPond, with the notation's `\include` straight after
`\version`. Nothing in the music is special to a chromatic notation: notes,
clefs, keys and times are written as for any score, and the notation
decides how they look.

```lilypond
\version "2.24.2"
\include "examples/notations/oval-3-3579.ly"

\header {
  title = "My tune"
}

\score {
  \relative c'' {
    \clef treble
    \key g \major
    \time 2/4
    g4 g | d' d | e e | d2 |
  }
}
```

- **Put a bar check, `|`, at the end of every bar.** LilyPond then says
  where a bar has the wrong length.
- **Name the pitches rightly**, `fis` and not `f` in G major: `\key` changes
  no note.
- **Leave out** colours, notehead styles, staff lines, `\magnifyStaff` and
  `#(set-global-staff-size …)`. The notation and the engine set them.

**From MusicXML**, do not transcribe: convert and engrave in one command.

```bash
python tools/sample_sheet.py examples/notations/kite-4-369.ly --musicxml my-score.musicxml
```

The converted score is written beside the picture, in `out/sample-sheet/`,
to correct and engrave as any other.
[Starting from MusicXML](../README.md#starting-from-musicxml) says what
goes wrong in a conversion and how to mend it.

### 3. Engrave

`-I .` gives LilyPond the engine's folder. Without it, LilyPond cannot find
`ChromaticNotationBase.ly`.

```bash
# PNG, to look at: my-score.png, and my-score.cropped.png without the margins
lilypond -I . --png -dcrop -dresolution=150 my-score.ly

# SVG: my-score.svg
lilypond -I . -dbackend=svg my-score.ly

# PDF, to print: my-score.pdf
lilypond -I . --pdf my-score.ly
```

The files are written to the folder the command runs in; `-o folder/name`
puts them elsewhere. A score of several pages gives `my-score-page1.png`
and so on.

### 4. Read the log

LilyPond prints the file, the line and the column, what is wrong, and the
line broken at that place:

```
bad.ly:3:8: error: not a note name: h
{ c4 d 
       h e | g2. a2 | c1 }
bad.ly:3:21: warning: barcheck failed at: 1/4
{ c4 d h e | g2. a2 
                    | c1 }
```

| In the log | What to do |
|---|---|
| `error:` | Correct it, the first one first: later ones often follow from it. LilyPond may write a picture all the same, and it is not to be trusted |
| `warning: barcheck failed at: 1/4` | The bar before that place is a quarter note too long or too short. LilyPond exits 0, so look for it |
| `cannot find file` | `-I` is missing, or the path in `\include` is wrong |
| `programming error: No viable beam quanting found` | Harmless, on beamed grace notes: see [Known issues](../README.md#known-issues) |
| `warning: ignoring unsupported formats (pdf)` | Harmless: LilyPond says it of every SVG |
| Any other `warning:` or `programming error:` | Read it, and say so if it cannot be mended |

The file is right when the command exits 0 **and** its log has no `error:`
and no bar check warning. Correct, and engrave again, until it is.

### 5. Look at the picture

A clean log says that the file is LilyPond, not that it is the tune. An AI
that can see pictures opens the PNG, and checks:

- the number of bars, and the first and last notes;
- a few notes against the notation's description: in Oval-3-3579, for
  instance, G is hollow and C solid. The [README](../README.md#examples)
  describes each example notation;
- that nothing collides or runs off the page.

Do not read it as conventional notation. The lines stand for other pitches,
a hollow notehead need not be a minim, and a minim may be two heads side by
side.

Then a person looks: whether the music is right, and reads well, is theirs
to say.

## What the engine does not do

- **Other LilyPond versions.** It is tested on 2.24 and 2.26 only.
- **Design a notation.** It draws what the notation's file says. The
  supported way to have that file is the Configurator's export.
- **Choose the clef or the key.** It shows the ones the score's `\clef` and
  `\key` set; the notation says only how they look, and some show none.
- **Ledger lines under another clef.** An export's ledger lines are for the
  treble clef. Under a bass clef or an `\ottava` some stand at the wrong
  height or are missing. That is not a fault in the score: do not try to
  mend it there, and tell the person.

These are the README's [Known limitations](../README.md#known-limitations),
which is the list to go by.

## Three prompts that work

Each was run for this page on 2027-01-01, by the AI that wrote it, with
LilyPond 2.24.2 on Windows. What each gave is in
[`examples/ai/`](../examples/README.md#from-the-ai-guides-prompts). Change
the notation and the music, and leave the rest.

**1. A sample sheet.**

```text
Read https://github.com/darndestdabbler/lilypond-chromatic-notation-base/blob/main/docs/using-with-ai.md
Make a sample sheet of the notation examples/notations/oval-4-369.ly as a
PNG. Look at it, and tell me what it shows: the staff, how the twelve notes
are told apart, how a minim and a semibreve look, and whether the notation
draws a clef and a key signature.
```

The sheet:
[`sample-sheet-oval-4-369.png`](../examples/ai/sample-sheet-oval-4-369.png).
Its staff has six lines with a gap at the centre. The twelve notes are
ovals in three colours, every other one hollow; a minim is two heads and a
semibreve four. It draws no clef, and the key signature is noteheads on a
gold bar.

**2. A tune typed in.**

```text
Read https://github.com/darndestdabbler/lilypond-chromatic-notation-base/blob/main/docs/using-with-ai.md
Engrave "Twinkle, Twinkle, Little Star" in G major, 2/4, all 24 bars, in
the notation examples/notations/oval-3-3579.ly. Write the melody as
LilyPond with a bar check at the end of every bar, and a title. Engrave it
as a PNG, correct it until the log has no error and no warning, then look
at the picture and check the first note of each bar against the tune.
```

It wrote
[`twinkle-oval-3-3579.ly`](../examples/ai/twinkle-oval-3-3579.ly), which
engraved without a warning:

[![Twinkle, Twinkle, Little Star in Oval-3-3579 notation: 24 bars on three systems of eight lines each, black ovals, hollow for G, A and B and solid for C, D and E, each minim as two heads](../examples/ai/twinkle-oval-3-3579.png)](../examples/ai/twinkle-oval-3-3579.png)

**3. A MusicXML file.**

```text
Read https://github.com/darndestdabbler/lilypond-chromatic-notation-base/blob/main/docs/using-with-ai.md
Engrave the MusicXML file examples/ai/au-clair-de-la-lune.musicxml in the
notation examples/notations/kite-4-369.ly, as a PNG. Do not transcribe it:
convert it with the command. Read the log, look at the picture, and check
the number of bars and the notes against the file.
```

It gave the converted score,
[`au-clair-de-la-lune-kite-4-369.ly`](../examples/ai/au-clair-de-la-lune-kite-4-369.ly),
and its picture,
[`au-clair-de-la-lune-kite-4-369.png`](../examples/ai/au-clair-de-la-lune-kite-4-369.png):
eight bars, as in the file. The command writes the notation's whole path in
the score's `\include`; the copy kept here has it relative, so that it
engraves from any clone with `-I .`.

## Windows, macOS and Linux

The engine and its tools are tested on Windows only. Nothing in them is
written for Windows alone: the engine is LilyPond and its Scheme, and the
tools are Python with no packages to install. But nobody has run the tests
on macOS or Linux, so what an AI finds there is worth
[an issue](https://github.com/darndestdabbler/lilypond-chromatic-notation-base/issues).
On those systems the command is often `python3` and not `python`.
