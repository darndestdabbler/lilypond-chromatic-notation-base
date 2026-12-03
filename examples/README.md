# Examples

Public domain music engraved by this engine in the Chromatic Notation
Configurator's four reference notations. The engraved PDFs are in
[`pdf/`](pdf/), and a picture of each score's first system is in
[`docs/images/examples/`](../docs/images/examples/).

## What is here

| Path | What it holds |
|------|---------------|
| [`notations/`](notations/) | The four notations, as the Configurator exports them |
| [`music/`](music/) | The three pieces, each written once as music only |
| `*.ly` | The eight scores: each includes one notation and one piece, and sets the title, the composer and the notation's name |
| [`pdf/`](pdf/) | The eight scores, engraved with LilyPond 2.24.2 |

## The notations

The files in `notations/` are the Configurator's reference exports, copied
byte for byte from its `cnb/fixtures/*-export-baseline.ly` at commit
`b47e512` of
[chromatic-notation-configurator](https://github.com/darndestdabbler/chromatic-notation-configurator).
Do not edit them by hand: to change a notation, change it in the
Configurator and export it again.

| Notation | File | Palette, as exported |
|----------|------|----------------------|
| Kite 4-369 | [`kite-4-369.ly`](notations/kite-4-369.ly) | sky blue `#50b4e9`, rose `#cc79a7` and black: the colour-blind-safe scheme |
| Oval-3-3579 | [`oval-3-3579.ly`](notations/oval-3-3579.ly) | black only |
| Oval-3-48 | [`oval-3-48.ly`](notations/oval-3-48.ly) | black only |
| Oval-4-369 | [`oval-4-369.ly`](notations/oval-4-369.ly) | rose `#cc79a7`, sky blue `#56b3e9` and black |

No score sets `cnb:use-accessible-colors`: each uses its export's primary
palette.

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

| Score | Piece | Notation | PDF |
|-------|-------|----------|-----|
| [`joy-to-the-world-kite-4-369.ly`](joy-to-the-world-kite-4-369.ly) | Joy to the World | Kite 4-369 | [PDF](pdf/joy-to-the-world-kite-4-369.pdf) |
| [`joy-to-the-world-oval-3-3579.ly`](joy-to-the-world-oval-3-3579.ly) | Joy to the World | Oval-3-3579 | [PDF](pdf/joy-to-the-world-oval-3-3579.pdf) |
| [`joy-to-the-world-oval-3-48.ly`](joy-to-the-world-oval-3-48.ly) | Joy to the World | Oval-3-48 | [PDF](pdf/joy-to-the-world-oval-3-48.pdf) |
| [`joy-to-the-world-oval-4-369.ly`](joy-to-the-world-oval-4-369.ly) | Joy to the World | Oval-4-369 | [PDF](pdf/joy-to-the-world-oval-4-369.pdf) |
| [`hungarian-rhapsody-2-kite-4-369.ly`](hungarian-rhapsody-2-kite-4-369.ly) | Hungarian Rhapsody No. 2 | Kite 4-369 | [PDF](pdf/hungarian-rhapsody-2-kite-4-369.pdf) |
| [`hungarian-rhapsody-2-oval-3-3579.ly`](hungarian-rhapsody-2-oval-3-3579.ly) | Hungarian Rhapsody No. 2 | Oval-3-3579 | [PDF](pdf/hungarian-rhapsody-2-oval-3-3579.pdf) |
| [`fur-elise-oval-3-48.ly`](fur-elise-oval-3-48.ly) | Für Elise | Oval-3-48 | [PDF](pdf/fur-elise-oval-3-48.pdf) |
| [`fur-elise-oval-4-369.ly`](fur-elise-oval-4-369.ly) | Für Elise | Oval-4-369 | [PDF](pdf/fur-elise-oval-4-369.pdf) |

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
