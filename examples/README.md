# Examples

Public domain music engraved by this engine in four of the Chromatic
Notation Configurator's reference notations. The engraved PDFs are in
[`pdf/`](pdf/), and a picture of each score's first system is in
[`docs/images/examples/`](../docs/images/examples/).

## What is here

| Path | What it holds |
|------|---------------|
| [`notations/`](notations/) | The four notations, as the Configurator exports them |
| [`music/`](music/) | The three pieces, each written once as music only |
| `*.ly` | The eight scores: each includes one notation and one piece, and sets the title, the composer and the notation's name |
| [`pdf/`](pdf/) | The eight scores, engraved with LilyPond 2.24.2 |
| [`ai/`](ai/) | What an AI wrote and engraved from the three prompts of [Using the engine with an AI](../docs/using-with-ai.md) |

## The notations

The files in `notations/` are the Configurator's own exports of its
reference notations, copied byte for byte from its
`cnb/fixtures/*-export-baseline.ly` at commit `b47e512` of
[chromatic-notation-configurator](https://github.com/darndestdabbler/chromatic-notation-configurator).
Do not edit them by hand: to change a notation, open its JSON in the
Configurator, change it there and export it again.

| Notation | File | Its JSON in the Configurator | Staff, clef and key signature | Palette, as exported |
|----------|------|------------------------------|-------------------------------|----------------------|
| Kite 4-369 | [`kite-4-369.ly`](notations/kite-4-369.ly) | [as exported](https://github.com/darndestdabbler/chromatic-notation-configurator/blob/b47e512/cnb/fixtures/kite-4-369-config.json) · [today](https://github.com/darndestdabbler/chromatic-notation-configurator/blob/main/cnb/fixtures/kite-4-369-config.json) | lines on D♯, F♯ and A; no clef, no key signature | sky blue `#50b4e9`, rose `#cc79a7` and black: the colour-blind-safe scheme |
| Oval-3-3579 | [`oval-3-3579.ly`](notations/oval-3-3579.ly) | [as exported](https://github.com/darndestdabbler/chromatic-notation-configurator/blob/b47e512/cnb/fixtures/oval-3-3579-config.json) · [today](https://github.com/darndestdabbler/chromatic-notation-configurator/blob/main/cnb/fixtures/oval-3-3579-config.json) | lines on D♯, F, G and A; the dozenal clef; no key signature | black only |
| Oval-3-48 | [`oval-3-48.ly`](notations/oval-3-48.ly) | [as exported](https://github.com/darndestdabbler/chromatic-notation-configurator/blob/b47e512/cnb/fixtures/oval-3-48-config.json) · [today](https://github.com/darndestdabbler/chromatic-notation-configurator/blob/main/cnb/fixtures/oval-3-48-config.json) | lines on E and G♯; the dozenal clef; no key signature | black only |
| Oval-4-369 | [`oval-4-369.ly`](notations/oval-4-369.ly) | [as exported](https://github.com/darndestdabbler/chromatic-notation-configurator/blob/b47e512/cnb/fixtures/oval-4-369-config.json) · [today](https://github.com/darndestdabbler/chromatic-notation-configurator/blob/main/cnb/fixtures/oval-4-369-config.json) | lines on D♯, F♯ and A; no clef; the key signature as noteheads on a gold bar | rose `#cc79a7`, sky blue `#56b3e9` and black |

*As exported* is the JSON each file here was made from. *Today* is the same
notation as the Configurator has it now: it has worked on them since, so
exporting that one gives a different file.

## The pieces

| File | Piece | Source |
|------|-------|--------|
| [`joy-to-the-world.ily`](music/joy-to-the-world.ily) | *Joy to the World*, Isaac Watts and Lowell Mason: the melody, all 19 bars | the melody of the repository's [`joy-to-the-world.ly`](../joy-to-the-world.ly) |
| [`fur-elise.ily`](music/fur-elise.ily) | *Für Elise*, Beethoven, WoO 59: the upbeat and bars 1–8, on two staves | transcribed from *Beethovens Werke*, Serie 25 (Breitkopf & Härtel, 1888) |
| [`hungarian-rhapsody-2.ily`](music/hungarian-rhapsody-2.ily) | Liszt, Hungarian Rhapsody No. 2, bars 345–348 | the project author's engraving of the excerpt |

Each file defines one variable (`joyToTheWorld`, `furElise`,
`hungarianRhapsody`) and sets no colour, staff size or magnification: the
notation and `cnb/score-defaults.ly` set those.

## The scores

| Score | Piece | Notation | What it shows | PDF |
|-------|-------|----------|---------------|-----|
| [`joy-to-the-world-kite-4-369.ly`](joy-to-the-world-kite-4-369.ly) | Joy to the World | Kite 4-369 | one staff; a note told by colour, by fill and by which way the kite points; ledger lines, dots, slurs; a closing minim as two heads | [PDF](pdf/joy-to-the-world-kite-4-369.pdf) |
| [`joy-to-the-world-oval-3-3579.ly`](joy-to-the-world-oval-3-3579.ly) | Joy to the World | Oval-3-3579 | the same melody in black alone, on an eight-line staff with a gap at its centre, after the dozenal clef | [PDF](pdf/joy-to-the-world-oval-3-3579.pdf) |
| [`joy-to-the-world-oval-3-48.ly`](joy-to-the-world-oval-3-48.ly) | Joy to the World | Oval-3-48 | the same melody on the smallest staff, four lines and four semitones to a space, with small heads | [PDF](pdf/joy-to-the-world-oval-3-48.pdf) |
| [`joy-to-the-world-oval-4-369.ly`](joy-to-the-world-oval-4-369.ly) | Joy to the World | Oval-4-369 | the same melody with slanted ovals in three colours, after D major's key signature drawn as noteheads | [PDF](pdf/joy-to-the-world-oval-4-369.pdf) |
| [`hungarian-rhapsody-2-kite-4-369.ly`](hungarian-rhapsody-2-kite-4-369.ly) | Hungarian Rhapsody No. 2 | Kite 4-369 | a piano staff of three-note chords and octaves, with staccato, an ottava, slurs, beams and dynamics between the staves; false hollows | [PDF](pdf/hungarian-rhapsody-2-kite-4-369.pdf) |
| [`hungarian-rhapsody-2-oval-3-3579.ly`](hungarian-rhapsody-2-oval-3-3579.ly) | Hungarian Rhapsody No. 2 | Oval-3-3579 | the same chords in black, with the dozenal clef on a treble and a bass staff | [PDF](pdf/hungarian-rhapsody-2-oval-3-3579.pdf) |
| [`fur-elise-oval-3-48.ly`](fur-elise-oval-3-48.ly) | Für Elise | Oval-3-48 | a piano staff with an upbeat, semiquaver beams, rests and a tempo mark; one line passing between the hands | [PDF](pdf/fur-elise-oval-3-48.pdf) |
| [`fur-elise-oval-4-369.ly`](fur-elise-oval-4-369.ly) | Für Elise | Oval-4-369 | the same bars in three colours, each staff opening with A minor's key signature as noteheads | [PDF](pdf/fur-elise-oval-4-369.pdf) |

In the two Liszt scores the ledger lines under the bass clef, and some
under the ottava, are not at their notes: see the README's
[Known limitations](../README.md#known-limitations).

A score is a few lines:

```lilypond
\version "2.24.2"

\include "notations/kite-4-369.ly"
\include "music/joy-to-the-world.ily"

\header {
  title = "Joy to the World"
  subtitle = "Kite 4-369 notation"
  composer = "Isaac Watts & Lowell Mason"
}

\score { \joyToTheWorld }
```

The music goes inside `\score { }`: a bare `\joyToTheWorld` straight after
the `\include` fails, because LilyPond reads it before the included
assignment is complete.

## From the AI guide's prompts

[Using the engine with an AI](../docs/using-with-ai.md#three-prompts-that-work)
has three prompts. What each gave is in `ai/`, engraved with LilyPond
2.24.2. No test engraves these.

| Prompt | Notation | What was written | The picture |
|--------|----------|------------------|-------------|
| A sample sheet | Oval-4-369 | nothing: the command makes it | [`sample-sheet-oval-4-369.png`](ai/sample-sheet-oval-4-369.png) |
| A tune typed in: *Twinkle, Twinkle, Little Star* | Oval-3-3579 | [`twinkle-oval-3-3579.ly`](ai/twinkle-oval-3-3579.ly) | [`twinkle-oval-3-3579.png`](ai/twinkle-oval-3-3579.png) |
| A MusicXML file: *Au clair de la lune*, [`au-clair-de-la-lune.musicxml`](ai/au-clair-de-la-lune.musicxml) | Kite 4-369 | [`au-clair-de-la-lune-kite-4-369.ly`](ai/au-clair-de-la-lune-kite-4-369.ly), as converted, its `\include` made relative | [`au-clair-de-la-lune-kite-4-369.png`](ai/au-clair-de-la-lune-kite-4-369.png) |

## Engraving

The notations include `ChromaticNotationBase.ly` by name, so LilyPond needs
the repository root on its include path. To engrave one score, from the
repository root:

```bash
lilypond -I . examples/joy-to-the-world-kite-4-369.ly
```

(from anywhere else, `-I <repository root>`). To engrave all eight into the
ignored `out/examples/lilypond-2.24/` and fail on any error:

```bash
python tools/build_examples.py --lilypond-version 2.24
```

The suites `engine-examples` (2.24) and `engine-examples-2.26` run this
command, so an example that stops engraving on a later engine fails a
session.

The committed PDFs in `pdf/` and the pictures in `docs/images/examples/`
(LilyPond's preview: the titles and the first system, cropped) were made
with LilyPond 2.24.2 by:

```bash
python tools/build_examples.py --lilypond-version 2.24 --write
```

A PDF carries its creation date, so no test compares the committed PDFs;
run the command again after a change that alters an engraving.
