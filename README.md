# ChromaticNotationBase (CNB)

A LilyPond engine for chromatic music notation. You give it a notation, as
one configuration file, and any LilyPond score; LilyPond then engraves the
score in that notation, as PDF, SVG or PNG. On a chromatic staff each of
the twelve semitones has its own place or its own look, so a note reads the
same in every key.

[![Joy to the World, first system, in Kite 4-369 notation: kite-shaped noteheads in sky blue, rose and black, solid and hollow, on a six-line staff with no clef](docs/images/examples/joy-to-the-world-kite-4-369.png)](examples/pdf/joy-to-the-world-kite-4-369.pdf)

CNB is not one notation. It is the engine beneath many: designing a new
notation means writing a config file, or exporting one from the
Configurator, and not writing rendering code.

**Two ways to use it:**

- **By hand.** Export a notation from the Configurator, or take one from
  [`examples/notations/`](examples/notations/), and add one `\include` to
  your score. Start with the [Quick Start](#quick-start).
- **With an AI.** An AI that has a terminal writes the score, engraves it,
  reads LilyPond's log, corrects it and looks at the picture. Give it
  [Using the engine with an AI](docs/using-with-ai.md).

**Its three companions,** each in its own repository:

| Tool | What it does |
|---|---|
| [Inkscape Music Glyph Toolkit](https://github.com/darndestdabbler/inkscape-music-glyph-toolkit) | An Inkscape extension. You draw a notehead and mark where its stems attach, and it writes the LilyPond path code and the false hollows (cut-outs filled with white, so a small hollow notehead stays visible on a thick staff line). |
| [Chromatic Notation Configurator](https://github.com/darndestdabbler/chromatic-notation-configurator) | A [web page](https://configurator.darndestdabbler.org/) where the notation becomes one configuration: its noteheads, staff, ledger lines, colours, clef and key signature, previewed as LilyPond engraves them and exported for this engine. |
| [Chromatic Notation Trainer](https://github.com/darndestdabbler/chromatic-notation-trainer) | An app for the phone and the web that reads the same configuration and teaches a student to play from the notation on their own instrument: each bar is heard and then played, with the fingering shown on a picture of the instrument. |

[Make your own notation and lessons](https://notationtrainer.darndestdabbler.org/guide/make-your-own.html),
in [the Trainer's guide](https://notationtrainer.darndestdabbler.org/guide/),
takes you through the four in order.
[How the four tools fit together](#how-the-four-tools-fit-together)
says which files they pass.

**Status: 1.15.0.** Stable, and tested on LilyPond 2.24 and 2.26, on
Windows. [CHANGELOG.md](CHANGELOG.md) says what each version changed.

## Contents

- [Requirements](#requirements)
- [Quick Start](#quick-start), with [a sample sheet of a notation](#see-a-notation-on-one-page)
- [Starting from MusicXML](#starting-from-musicxml)
- [Walkthrough: from the Configurator to a score](#walkthrough-from-the-configurator-to-a-score)
- [Examples](#examples)
- [What CNB provides](#what-cnb-provides)
- The reference: [Configuration Model](#configuration-model), [Registration API](#registration-api), [Engine Settings](#engine-settings), [Accessible Colors](#accessible-colors), [Chords of close notes](#chords-of-close-notes), [Key signatures from a mark list](#key-signatures-from-a-mark-list)
- [Known limitations](#known-limitations) and [known issues](#known-issues)
- [How the four tools fit together](#how-the-four-tools-fit-together)
- [Maintaining the engine](#maintaining-the-engine) and [contributing](#contributing)
- [Acknowledgments](#acknowledgments) and [license](#license)


## Requirements

- **LilyPond 2.24.x or 2.26.x** (tested with 2.24.2 and 2.26.0): [download](https://lilypond.org/download.html)
- **This repository**, cloned or unzipped anywhere. There is nothing to build: the engine is `ChromaticNotationBase.ly` and the files in `cnb/` that it loads.
- **Python 3.8+**, only for the tools in `tools/`, such as the sample sheet

```bash
git clone https://github.com/darndestdabbler/lilypond-chromatic-notation-base.git
lilypond --version
python --version
```

LilyPond 2.26 passes the same tests as 2.24. The two engrave a few things
slightly differently, which
[Maintaining the engine](docs/maintaining.md#lilypond-224-and-226) lists.


## Quick Start

Save this as `my-score.ly`, in any folder. Its second line names the
notation, and the notation's file loads the engine:

```lilypond
\version "2.24.2"
\include "examples/notations/kite-4-369.ly"

\relative c' {
  c4 d e f g a b c
}
```

Engrave it, giving LilyPond the engine's folder with `-I`:

```bash
# PDF (default):
lilypond -I <the engine's folder> my-score.ly

# SVG:
lilypond -I <the engine's folder> -dbackend=svg my-score.ly

# PNG:
lilypond -I <the engine's folder> --png my-score.ly
```

**A score outside this repository needs `-I <the engine's folder>`**, the
folder that holds `ChromaticNotationBase.ly`. Every notation includes that
file by its name alone, and without `-I` LilyPond stops with *cannot find
file*. In [Frescobaldi](https://frescobaldi.org/), add the folder once to
LilyPond's include path in the preferences. The output files appear in the
current directory.

For complete scores, see [Examples](#examples).

### See a notation on one page

To look at a notation before you engrave a piece in it, give its LilyPond
file to `tools/sample_sheet.py`:

```bash
python tools/sample_sheet.py examples/notations/kite-4-369.ly
```

[![The sample sheet of Kite 4-369: the chromatic scale up and down over two octaves, each duration from the breve to the sixteenth with its rest, the intervals from a minor second to an octave and the close ones in two voices, and eight bars of the Ode to Joy](docs/images/sample-sheet-kite-4-369.png)](docs/images/sample-sheet-kite-4-369.png)

The sheet shows the chromatic scale over the staff's range, each duration
with its rest, the intervals as chords, the close ones in two voices, the
twelve major key signatures where the notation draws key signatures (Kite
4-369 draws none), and a tune. The notation may be anywhere: the command
puts this repository on LilyPond's include path itself.

| Option | What it does |
|---|---|
| `--format png`, `svg` or `pdf` | The kind of file to write (default `png`) |
| `--out <folder>` | Where to write the score and its engraving (default `out/sample-sheet/`, which git ignores) |
| `--music <file.ily>` | Engraves your own music in place of the built-in sheet. The file holds music or a `\score`, without the notation's `\include` |
| `--musicxml <file>` | Converts a MusicXML score and engraves that (see [Starting from MusicXML](#starting-from-musicxml)) |
| `--lilypond-version 2.24` or `2.26` | Which LilyPond to run, as [the test tools choose it](docs/maintaining.md#choosing-a-lilypond-version) (default: the `lilypond` on `PATH`) |

It prints the files it wrote. When LilyPond reports an error it prints
LilyPond's own lines and exits 1.


## Starting from MusicXML

A score exported from MuseScore, Finale, Sibelius or Dorico as MusicXML
needs no converter of its own. `musicxml2ly` ships with LilyPond, and
[Frescobaldi](https://frescobaldi.org/) wraps it.

In one command, which converts, adds the include and engraves:

```bash
python tools/sample_sheet.py kite-4-369-from-configurator.ly --musicxml my-score.musicxml --format pdf
```

The converted score is written beside the PDF, ready to edit. By hand, the
same steps are:

1. In Frescobaldi, choose **File → Import/Export → Import MusicXML…** and
   keep the dialog's default boxes: *page layout*, *beaming*, *rest
   positions* and *articulation directions* all **unchecked**. That is
   `musicxml2ly --nd --nrp --npl --no-beaming` on the command line.
2. Add one line after `\version`, naming your notation config (or
   `ChromaticNotationBase.ly` for the engine's plain defaults):

   ```lilypond
   \version "2.24.2"
   \include "kite-4-369-from-configurator.ly"
   % ... musicxml2ly's output, unchanged ...
   ```

3. Engrave, with `-I <the engine's folder>` as in the
   [Quick Start](#quick-start). Clefs, key signatures and time signatures come from the score,
   so no other translation is needed.

**What the engine applies by itself.** A converted score sets no staff size
and no indent, so `cnb/score-defaults.ly` does: every staff gets
`\magnifyStaff #cnb:default-magnify`, the first system gets a 25 mm indent,
and later systems get a 12 mm short-indent, so instrument names and their
abbreviations are not clipped at the page edge. A score's own `\paper` and
`\layout` still win. A staff that already magnifies itself is not magnified
twice. The magnification is read when each staff starts, so a config
included after the engine that `set!`s `cnb:default-magnify` takes effect.
To give one staff another size, give it its own `\magnifyStaff` in its
`\with` block, which replaces the default.

To opt out of these defaults, define the flag **before** the `\include`:

```lilypond
#(define cnb:score-defaults #f)
\include "kite-4-369-from-configurator.ly"
```

[`tests/from-musicxml.ly`](tests/from-musicxml.ly) is a converted score
with only the include lines added. Its spec proves the magnified staff and
the indent.

**When musicxml2ly gets it wrong.** These three failures came from
musicxml2ly, not the engine: each one also fails without a config.

| Symptom | Cause | Fix |
|---------|-------|-----|
| `cresc. = #(make-dynamic-script "cresc.")` is a syntax error | musicxml2ly names a text dynamic with a dot, which is not a valid identifier | Rename it without the dot (for example `crescText = #(make-dynamic-script "cresc.")`), and rename every `\cresc.` that uses it to match |
| Note names like `fisisisisisis` | a bad `<alter>` mapping stacks sharps or flats | Correct the `<alter>` in the MusicXML and convert again, or replace each such note with the pitch the original score shows |
| musicxml2ly crashes on nested tuplets (`TypeError: '>' not supported between instances of 'int' and 'NoneType'`) | a bug in musicxml2ly 2.24.2 | Convert that file with the fallback converter below |

**Fallback converter.** When musicxml2ly cannot convert a file,
[MusicFormats](https://github.com/jacques-menu/musicformats) `xml2ly`
(Jacques Menu, MPL-2.0, with Windows binaries) converts MusicXML to
LilyPond independently. Add the same include line to its output.


## Walkthrough: from the Configurator to a score

This is how a notation you designed in the Configurator becomes an engraved
score. Designing it (drawing a shape in Inkscape, importing it, setting the
staff and the noteheads) is in the
[Configurator's README](https://github.com/darndestdabbler/chromatic-notation-configurator#end-to-end-walkthrough-from-shape-to-rendered-score).

### 1. Install the engine

Install LilyPond and clone this repository, as in
[Requirements](#requirements).

### 2. Obtain an exported config

In the Configurator, **Export for LilyPond** produces a config file as
[the export's specification](https://github.com/darndestdabbler/chromatic-notation-configurator/blob/main/docs/CNB-LY-EXPORT-SPEC.md) says. A checked-in
example is [`kite-4-369-from-configurator.ly`](kite-4-369-from-configurator.ly)
— generated by the Configurator's exporter with zero hand edits.

### 3. Include it from a score

Keep the exported config beside your score, and include it by name. It
includes the engine itself:

```lilypond
\version "2.24.2"
\include "kite-4-369-from-configurator.ly"  % loads the engine itself

\relative {
  \clef treble
  \key d \major
  d''4 cis8. b16 | a4. g8 | fis4 e | d2
}
```

A complete example is [`tests/joy-to-the-world-configurator.ly`](tests/joy-to-the-world-configurator.ly).
[`examples/`](examples/) holds eight more, in four of the Configurator's
reference notations: each includes an exported config from
`examples/notations/` exactly as this step describes (see
[`examples/README.md`](examples/README.md)).

### 4. Render

```bash
lilypond -I <the engine's folder> my-score.ly                 # PDF
lilypond -I <the engine's folder> -dbackend=svg my-score.ly   # SVG
```

An export from before November 2026, such as this one, also carries a
colorblind-safe palette. To render with it, set the flag **before** the `\include` (see
[Accessible Colors](#accessible-colors)):

```lilypond
#(define cnb:use-accessible-colors #t)
\include "kite-4-369-from-configurator.ly"
```


## Examples

Public domain music engraved by this engine in four of the Configurator's
reference notations. Each picture is the first system of its score and
links to the whole score's PDF. The sources are in [`examples/`](examples/),
described in [`examples/README.md`](examples/README.md).

On a chromatic staff each of the twelve semitones has its own place, so a
note's height alone says its pitch: there are no sharps or flats to work
out, and a melody looks the same in every key. The lines mark a pattern of
semitones that repeats in every octave, and what each notation adds by
shape, colour and fill tells apart notes that sit near one another:

- **Kite 4-369**: lines on the semitones 3, 6 and 9 above each C (D♯, F♯
  and A), three semitones to a staff space. A note's colour cycles every three semitones (sky blue for
  C, D♯, F♯ and A; rose for C♯, E, G and A♯; black for D, F, G♯ and B), its
  fill alternates every semitone (C, D, E, F♯, G♯ and A♯ solid; the others
  hollow), and its kite points down or up in pairs of semitones, so every
  one of the twelve notes has its own look.
- **Oval-3-3579**: lines on D♯, F, G and A, two semitones to a staff
  space; black ovals, solid for C, D, E, F♯, G♯ and A♯ and hollow for the
  other six.
- **Oval-3-48**: lines on E and G♯, four semitones to a staff space; black
  ovals, hollow for C, D, E, F♯, G♯ and A♯ and solid for the other six.
- **Oval-4-369**: the Kite staff with 45° ovals, coloured by threes (black
  for C, D♯, F♯ and A; rose for C♯, E, G and A♯; sky blue for D, F, G♯ and
  B) and hollow for every second semitone.

In every notation a minim is two heads and a semibreve four, side by side.

### Joy to the World, in four notations

[![Joy to the World, first system, in Kite 4-369 notation: kite-shaped noteheads in sky blue, rose and black, solid and hollow, on a six-line staff with no clef](docs/images/examples/joy-to-the-world-kite-4-369.png)](examples/pdf/joy-to-the-world-kite-4-369.pdf)

Kite 4-369 · [PDF](examples/pdf/joy-to-the-world-kite-4-369.pdf) · [source](examples/joy-to-the-world-kite-4-369.ly)

[![Joy to the World, first system, in Oval-3-3579 notation: black oval noteheads, solid and hollow, on an eight-line staff with a gap at its centre and the dozenal clef 50](docs/images/examples/joy-to-the-world-oval-3-3579.png)](examples/pdf/joy-to-the-world-oval-3-3579.pdf)

Oval-3-3579 · [PDF](examples/pdf/joy-to-the-world-oval-3-3579.pdf) · [source](examples/joy-to-the-world-oval-3-3579.ly)

[![Joy to the World, first system, in Oval-3-48 notation: small black oval noteheads, solid and hollow, on a four-line staff with a gap at its centre and the dozenal clef 50](docs/images/examples/joy-to-the-world-oval-3-48.png)](examples/pdf/joy-to-the-world-oval-3-48.pdf)

Oval-3-48 · [PDF](examples/pdf/joy-to-the-world-oval-3-48.pdf) · [source](examples/joy-to-the-world-oval-3-48.ly)

[![Joy to the World, first system, in Oval-4-369 notation: 45-degree oval noteheads in black, rose and sky blue, solid and hollow, on a six-line staff, after a key signature of noteheads on a gold bar](docs/images/examples/joy-to-the-world-oval-4-369.png)](examples/pdf/joy-to-the-world-oval-4-369.pdf)

Oval-4-369 · [PDF](examples/pdf/joy-to-the-world-oval-4-369.pdf) · [source](examples/joy-to-the-world-oval-4-369.ly)

### Liszt and Beethoven

[![Liszt, Hungarian Rhapsody No. 2, bars 345 to 348, in Kite 4-369 notation: a piano staff of staccato octaves and chords in coloured kite noteheads under an ottava line, with the dynamics between the staves](docs/images/examples/hungarian-rhapsody-2-kite-4-369.png)](examples/pdf/hungarian-rhapsody-2-kite-4-369.pdf)

Liszt, Hungarian Rhapsody No. 2, bars 345–348, in Kite 4-369 · [PDF](examples/pdf/hungarian-rhapsody-2-kite-4-369.pdf) · [source](examples/hungarian-rhapsody-2-kite-4-369.ly) · also in [Oval-3-3579](examples/pdf/hungarian-rhapsody-2-oval-3-3579.pdf)

[![Beethoven, Für Elise, the upbeat and bars 1 and 2, in Oval-4-369 notation: a piano staff of 45-degree oval noteheads in black, rose and sky blue, each staff opening with a key signature of noteheads on a gold bar](docs/images/examples/fur-elise-oval-4-369.png)](examples/pdf/fur-elise-oval-4-369.pdf)

Beethoven, *Für Elise*, bars 1–8, in Oval-4-369 · [PDF](examples/pdf/fur-elise-oval-4-369.pdf) · [source](examples/fur-elise-oval-4-369.ly) · also in [Oval-3-48](examples/pdf/fur-elise-oval-3-48.pdf)


## What CNB provides

- **Chromatic staff positioning** — configurable semitones-per-staff-space (any integer), and a pitch-axis hook (`cnb:get-pitch-staff-position`) for staves whose positions are not evenly spaced
- **Procedure-oriented configuration** — a single `(semitone, duration, key) → config` procedure with named symbolic references drives all notehead rendering
- **Custom notehead stencils** — shape, color, and hollow cycling by pitch class, duration, and key
- **Double/quadruple noteheads** — half notes render as 2 noteheads, whole notes as 4 (configurable)
- **Breves as tied semibreves** — in repeat mode a breve renders as 2 of the whole note's 4-head groups, 1 staff space apart with one tie below the heads from the first group's centre to the last's, and a longa as 4 (a maxima as 8): one note, drawn as tied semibreves. `cnb:multinote-overlap` sets how much each repeated head overlaps the last, as a share of its own width (1/3: each starts 2/3 of a head after the last)
- **The breve in shape mode** — with `(repeat . #f)` a breve is one head, unless `cnb:breve-style` is `'double` (two copies of the head, spaced as a repeated minim's heads) or `'tied` (two copies 1 staff space apart with a black tie below them from centre to centre); it stays one note, so dots, spacing and ledgers follow its whole width. `tests/breve-shape-*.ly` prove both
- **Stem attachment anywhere** — a notehead's stem attaches at the points its config registers, its centre included; `cnb:multinote-stem-on-head` stands a repeated minim's stem on one of its heads
- **Ledger lines** — by notehead proximity to the staff, or from the notation's own table of ledgers for each semitone (`cnb:ledgers-by-semitone`, which a Configurator export writes)
- **The staff extensions** — on a staff whose lines come in one group per octave, the lines a note beyond the staff takes from the next group (`cnb:continued-lines-by-semitone`, which a Configurator export writes) are drawn as the staff itself continued: the staff line's thickness and colour, square ends, and one line across the neighbouring notes that take it, from half a head before the first to half a head after the last. A run breaks at a rest in every voice, a note that does not take the line, a clef or key change, a double or final bar and a system break, and crosses ordinary bar lines and voices. `tests/continued-lines-*.ly` prove it
- **Per-line staff/ledger styling** — individual thickness, color, and dash patterns per line
- **Clefs** — a dozenal register numeral (the default), a text label, a custom glyph registered by the config, or none, sized and spaced in semitones
- **Key signatures** — the key as noteheads (two seventh-chord stacks on a gold bar, the default), drawn from a mark table the Configurator writes (noteheads, symbols, or sharps and flats), or none
- **Off-key note marks** — a config can mark notes outside the key, chosen per note: none, `dot`, `ring`, `tick`, a registered custom mark, or a procedure
- **Augmentation dot avoidance** — dots on notes that sit on ledger lines move off the line
- **Score defaults** — every staff is magnified and the first system indented (`cnb/score-defaults.ly`), so a score converted from MusicXML needs only one `\include`


## Configuration Model

CNB uses a **procedure-oriented configuration model**. A single Scheme procedure maps `(semitone, duration, key)` to a configuration alist containing named symbolic references:

```scheme
#(set! cnb:get-notehead-config
   (lambda (semitone duration key)
     (let ((pc (modulo semitone 12)))
       (cond
         ((memv pc '(0 4 8))
          '((shape      . kite-up)
            (color      . shamrock-1b9e77)
            (hollow     . #f)
            (attachment . kite-up-attach)
            (off-key-mark . #f)))
         ;; ... more pitch class groups
         ))))
```

Config files are meant to be **generated by the Chromatic Notation Configurator** — you should not need to write them by hand. See [the export's specification](https://github.com/darndestdabbler/chromatic-notation-configurator/blob/main/docs/CNB-LY-EXPORT-SPEC.md) for the whole file the Configurator writes, and `Kite-4-369-Notation-Procedure.ly` for a complete working example.

The alist may also carry optional fields: `(repeat . #f)` suppresses multi-notehead repetition for half/whole notes (with repeat on, a breve or longer engraves as tied semibreves: 2^(−log) whole-note groups, 1 staff space apart, with one tie below the heads from the first group's centre to the last's), and `(x-offset . N)` moves the notehead (with its stem and spacing) horizontally by `N` staff spaces — used by pitch-axis configs to disambiguate shared-position pitches (missing field = 0 = no offset; see `cnb/procedure.ly` and the X-OFFSET SUPPORT notes in `cnb/noteheads.ly`).

### Registration API

Before the procedure, the config file registers named definitions that the procedure references symbolically:

| Function | Purpose | Definition Table |
|----------|---------|------------------|
| `cnb:register-path!` | Register a notehead path | `cnb:path-defs` |
| `cnb:register-hollow!` | Register a hollow cutout path | `cnb:hollow-defs` |
| `cnb:register-attachment!` | Register stem attachment points (4-point model) | `cnb:attachment-defs` |
| `cnb:register-color!` | Register a named color | `cnb:color-defs` |
| `cnb:register-off-key-mark!` | Register a custom off-key mark | `cnb:off-key-mark-defs` |
| `cnb:register-clef!` | Register a custom clef glyph (path + top-edge anchor) | `cnb:clef-defs` |

A stem attachment point may be anywhere, including the head's centre, `'(0 . 0)`. Each point is an `(x . y)` pair in LilyPond's normalised notehead coordinates (±1 = the head's edges), and the engine hands it to LilyPond unchanged. The stem's far end stays LilyPond's standard length (3.5 staff spaces unbeamed) from the head's **centre**, whatever the anchor. A centre anchor on a 4-semitone head therefore shows as much stem past the head as Kite's `(0 . 0.9)` anchor does. Every stem is drawn behind its notehead, since a stem has a thickness and, drawn over a coloured head, hides part of it even at the side. It is also clipped: it is drawn only where it lies outside the outline of every notehead on it (its own head, each head of a chord, each head of a repeated minim's group), so none of it shows inside a true hollow or under a false one, and a stem anchored at a head's centre shows only past the head's edge. The outline is the head as drawn, sized, magnified and placed. Only the drawing changes: the stem's attachment, length and extent, and so the spacing, beams and flags, are LilyPond's as before. A conventional LilyPond notehead, where the engine draws none of its own, is drawn as LilyPond draws it. There is no setting to draw a stem over its head; `cnb:stems-behind-heads` is retired. `tests/stem-clipped.ly`, `tests/stem-clipped-false-hollow.ly`, `tests/stem-centre.ly` and `tests/stem-centre-false-hollow.ly` prove this. To place an anchor with the Inkscape Music Glyph Toolkit: its export reads the **bottom-centre of the `stem-up` rect** and the **top-centre of the `stem-down` rect**. For a centre anchor, centre both rects on x = 0, put the `stem-up` rect's bottom edge on y = 0 and the `stem-down` rect's top edge on y = 0.

An attachment record needs `crotchet-up` and `crotchet-down`; `minim-up` and `minim-down` may be left out, and each is then read as its crotchet point. One notehead may carry two sets of points, one for a stem in the middle of the head and one for a stem at its side: the record names where its own points are with `(place . middle)` or `(place . side)`, and carries the other place's points as `(other . <a record of the same four keys>)`. The setting `cnb:stem-place` chooses between them for the whole score; with it unset each head takes its record's own points, and a record with neither key reads as it always has. The Inkscape Music Glyph Toolkit names the four rects it places for this `stem-up-side`, `stem-down-side`, `stem-up-middle` and `stem-down-middle`. `cnb:register-attachment!` warns once, naming the attachment and the key, for a `place` that is neither `'middle` nor `'side` (the place and its `other` are dropped), an `other` without a `place`, or an `other` missing a crotchet point (the `other` is dropped), and keeps the rest of the record. `tests/stem-place.ly`, `-middle.ly` and `-side.ly` prove this.

```lilypond
#(cnb:register-attachment! 'oval-attach
   '((place . side)
     (crotchet-up . (1 . 0)) (crotchet-down . (-1 . 0))
     (other . ((crotchet-up . (0 . 1)) (crotchet-down . (0 . -1))))))
#(set! cnb:stem-place 'middle)   % every oval's stem at its centre top or bottom
```

In repeat mode a minim's head is two heads, and LilyPond reads its point across the pair, so a centred stem stops between them. With `cnb:multinote-stem-on-head` set to `#t`, the engine places the minim's point on one head instead, as a single head's stem is placed: the **last** head when the stem is up, the **first** when it is down. The y stays the same, and a centred stem stands on that head's centre. `tests/stem-repeat-minim.ly` proves this.

A custom clef definition is an alist: required `(path . <command list>)` (same format as notehead paths) and `(anchor-semitones . <number>)` — the semitone position of the glyph's **top edge**, a float per the Configurator's anchor contract — plus optional `(height-semitones . <positive number>)` (design height; the explicit `cnb:clef-size-semitones` override wins) and `(color . "#RRGGBB")`. Select it with `cnb:clef-style 'custom` + `cnb:clef-name`.

### Engine Settings

| Variable | Default | Description |
|----------|---------|-------------|
| `cnb:semitones-per-staff-space` | `2` | Semitones per staff space |
| `cnb:staff-line-positions` | `'(-4 -2 0 2 4)` | Staff line positions (half-staff-spaces from center) |
| `cnb:ledger-positions` | `'()` | Ledger candidates (empty = auto-generate from staff pattern) |
| `cnb:ledger-overrides` | `'()` | Ledger positions for chosen notehead positions, in place of the proximity rule: an alist such as `'((10 . (6 8)))`, in half staff spaces from the staff's centre |
| `cnb:ledger-extend-range` | `30` | How far from the staff's centre ledger candidates are generated, in half staff spaces, when `cnb:ledger-positions` is empty |
| `cnb:ledgers-by-semitone` | `'()` | The notation's ledgers by pitch: an alist from engine semitone (middle C = 0) to the ledger staff positions a head at that pitch gets (`'()` = none); a Configurator export writes it, and a semitone with no entry keeps the proximity rule |
| `cnb:continued-lines-by-semitone` | `'()` | The staff extensions by pitch: an alist from engine semitone to the staff positions of the continued lines a head at that pitch takes; the engine draws them in the staff line's style, joined across neighbouring notes (`'()` = none); a Configurator export writes it beside the gap ledgers in `cnb:ledgers-by-semitone` |
| `cnb:continued-line-thickness` | `#f` | A continued line's thickness in staff spaces; `#f` = the staff line's, read live from the `StaffSymbol` (so `\magnifyStaff` and `StaffSymbol.thickness` follow) |
| `cnb:continued-line-color` | `#f` | A continued line's colour, `"#RRGGBB"`; `#f` = the staff line's, live |
| `cnb:continued-line-length` | `2` | An isolated continued line's length in notehead widths, centred on its head; a joined line overhangs its end heads by (length − 1)/2 head widths |
| `cnb:continued-line-join` | `#t` | `#t` joins neighbouring notes' continued lines at each height into one line; `#f` gives each note its own, shortened where neighbours would touch as LilyPond shortens ledgers |
| `cnb:staff-and-ledger-lines` | `'()` | Per-line definitions (type, offset, color, thickness, dash; for ledgers, the notehead positions that show them and a length factor); when non-empty it replaces `cnb:staff-line-positions` and `cnb:ledger-positions` |
| `cnb:default-staff-line-thickness` | `2` | Staff-line thickness with `cnb:staff-line-positions` |
| `cnb:default-staff-line-color` | `"#000000"` | Staff-line color with `cnb:staff-line-positions` |
| `cnb:get-pitch-staff-position` | `#f` | Pitch-axis hook: a procedure `(semitone) → staff position` (half-staff-spaces from center, octave anchor baked in, used as-is — not adjusted by `middleCPosition`) replaces the linear formula at every placement site — noteheads, key-signature marks, and custom-clef anchors (fractional anchors interpolate between integer semitones); `#f` = the linear `cnb:semitones-per-staff-space` formula |
| `cnb:default-magnify` | `7/4` | Global magnification factor |
| `cnb:false-hollow` | `#f` | Use white-overlay hollows for angular shapes |
| `cnb:false-hollow-color` | `"#ffffff"` | The colour of a false hollow's overlay, on noteheads and on the key signature's heads: the page's colour, for a score set on a tinted page; a `"#RRGGBB"` string, as the registered colours are written; another value warns, naming the variable, and reads as white |
| `cnb:stems-behind-heads` | `#f` | Retired in 1.13.0: still bound, so a file that sets it compiles, and no longer read. Every stem is drawn behind its notehead and clipped to it |
| `cnb:stem-place` | `#f` | Where each stem attaches: `'middle` or `'side` takes the points an attachment record carries for that place, as its own or as its `other`; a record without that place keeps its own points; a chord's, a beamed note's and a repeated minim's stems follow it; `#f` = each record's own points; another value warns and reads as `#f` |
| `cnb:multinote-padding` | `-0.5` | Spacing between multi-noteheads |
| `cnb:multinote-overlap` | `#f` | Overlap of each repeated notehead with the last, as a share of the head's own width (1/3 recommended: each starts 2/3 of a head after the last); when set it replaces `cnb:multinote-padding`, which is then not read; `#f` = use the padding |
| `cnb:multinote-stem-on-head` | `#f` | `#t` puts a repeated minim's stem on its last head when up and its first when down, as a single head's stem is attached; `#f` = across the whole group of heads |
| `cnb:breve-style` | `'single` | How a shape-mode breve (`(repeat . #f)`) draws: `'single` one head; `'double` two copies spaced as a repeated minim's heads (by `cnb:multinote-overlap`, else `cnb:multinote-padding`); `'tied` two copies 1 staff space apart, tied below from centre to centre; repeat mode ignores it; another value warns and draws as `'single` |
| `cnb:collision-threshold` | `2` | LilyPond's threshold for the heads of a chord and of two voices, in whole staff positions (half staff spaces): heads that far apart or closer part. Read when a score is engraved, so a value set after the include takes effect; not read when `cnb:collision-semitones` is set |
| `cnb:collision-semitones` | `#f` | How far apart two heads must be, in semitones (axis units under a pitch axis), to share a column; closer heads part (see [Chords of close notes](#chords-of-close-notes)). `#f` = LilyPond's comparison, by `cnb:collision-threshold`; a value that is not `#f` or a positive number warns and reads as `#f` |
| `cnb:clef-style` | `'dozenal` | Clef display: `'dozenal` (computed register numeral), `'text` (render `cnb:clef-text`), `'none` (no clef stencil), or `'custom` (registered glyph named by `cnb:clef-name`) |
| `cnb:clef-text` | `""` | Label for `'text` clef mode (a string renders bold; a markup is used as-is) |
| `cnb:clef-size-semitones` | `#f` | Clef display height in semitones (`#f` = legacy 3 staff-spaces for `'dozenal`/`'text`, or the registered definition's own height for `'custom`). A sized `'dozenal` numeral is scaled about the staff's middle line: at H staff-spaces, the treble 50 spans 1.4418 × H/3 above it to 1.5582 × H/3 below |
| `cnb:clef-name` | `#f` | Which registered custom clef to display in `'custom` style (see `cnb:register-clef!`) |
| `cnb:clef-gutter-semitones` | `#f` | Extra blank space after the clef, in semitones (`#f` = legacy spacing); applies to every rendered clef style |
| `cnb:clef-gutter-left-semitones` | `#f` | Extra blank space before the clef, in semitones (`#f` = none); applies to every rendered clef style |
| `cnb:clef-anchor-semitones` | `#f` | `'text` clef only: the semitone of the label's top edge, placed as a `'custom` clef's anchor is (linear, or through the pitch-axis hook; fractional values interpolate); `#f` = the fixed placement around the staff center |
| `cnb:time-signature-size-semitones` | `#f` | Height of the time signature, both digits, in semitones (`#f` = LilyPond's own size, 4 staff-spaces). A number N scales LilyPond's own signature so that a two-digit one spans N / `cnb:semitones-per-staff-space` staff-spaces; a single-digit signature or a C or cut-C sign takes the scale its two-digit signature would. The space it takes in the line follows. Follows `cnb:default-magnify` and `\magnifyStaff`; a value that is not `#f` or a positive number warns and reads as `#f` |
| `cnb:time-signature-centre-semitones` | `#f` | Height of the time signature's centre above the staff's middle, in semitones, negative below it (`#f` = LilyPond's own placement, centred on the middle; `0` centres it there too). Follows `cnb:default-magnify` and `\magnifyStaff`; a value that is not `#f` or a number warns and reads as `#f` |
| `cnb:keysig-style` | `'chord` | Key-signature display: `'chord` (notehead-chord display), `'marks` (draw the key's entry in `cnb:keysig-marks`; see [Key signatures from a mark list](#key-signatures-from-a-mark-list)) or `'none` (suppress entirely, so a Configurator `keys.keySignature.enabled: false` is honored) |
| `cnb:keysig-marks` | `'()` | The mark table `'marks` draws from: one entry per key |
| `cnb:keysig-bar-color` | `cnb:gold` | Color of the separator bar drawn through the two notehead columns |
| `cnb:keysig-bar-thickness` | `4` | Separator-bar thickness, in LilyPond `#:draw-line` units (≈ 0.4 staff-space before magnification) |
| `cnb:keysig-bar-extent-semis` | `12` | Separator-bar half-extent in semitones; `12` = today's ±1 octave on any staff |
| `cnb:keysig-tonic-octave` | `#f` | Tonic-octave anchor: `#f` derives from `middleCPosition` (middle-C anchoring); an integer anchors the tonic notehead at that LilyPond octave (`0` = the middle-C octave); `'centred` picks each key's octave so the tonic's octave span is centred on the staff's centre semitone (the one the pitch-axis hook sends to position 0, or the middle line's), ties going up — the Configurator's automatic rule |
| `cnb:use-accessible-colors` | `#f` | Use a config's colorblind-safe alternative palette (see below) |
| `cnb:color-palette` | `(vector cnb:black)` | Colors a configuration procedure may name by index (named colors from `cnb:register-color!` are the usual way) |
| `cnb:notehead-shape-path` | *(an oval)* | The path of the engine's own notehead, registered as `default-oval` when the engine is included, so setting it after the `\include` changes nothing. A notation registers its own shapes with `cnb:register-path!` |
| `cnb:notehead-hollow-path` | *(a cutout)* | The cutout of that notehead, registered as `default-oval-cutout` in the same way |
| `cnb:use-procedure-model` | `#t` | A permanent no-op that every export still sets (see the note below) |
| `cnb:indent` | `0` | First system left indent (staff-spaces) |
| `cnb:score-defaults` | `#t` | Apply `cnb/score-defaults.ly` (staff magnification, 25 mm indent and 12 mm short-indent); define as `#f` **before** the `\include` to opt out (see [Starting from MusicXML](#starting-from-musicxml)) |
| `cnb:file-suffix` | `"-Oval-2-024-Notation"` | A suffix that names the notation, for a score's own use: the engine itself does not rename the output |
| `cnb:notation-label` | `"Oval 2-024 Notation"` | The notation's name, for a score's own use, as in `\markup { #cnb:notation-label }`: the engine prints it nowhere |
| `cnb:notation-footnote` | *(descriptive string)* | A note on the notation's parameters, for a score's own use in the same way |

> **Note:** The procedure model is the engine's only configuration model. Off-key marking is expressed per note by the configuration procedure's `off-key-mark` field (not a global flag) — see `cnb/procedure.ly`. Every Configurator export begins with `#(set! cnb:use-procedure-model #t)`; that variable is retained as a permanent, documented no-op so existing exports keep working, but the engine no longer branches on it. The legacy vector-cycling model was removed in set 007 (its reference config `Kite-4-369-Notation-Clean.ly` was retired in favor of `Kite-4-369-Notation-Procedure.ly`).

### Accessible Colors

A config may carry two color palettes, the primary one and a colorblind-safe alternative, and register one or the other at `\include` time by `cnb:use-accessible-colors` (default `#f`, defined in `cnb/config.ly`). [`kite-4-369-from-configurator.ly`](kite-4-369-from-configurator.ly) is one. The Configurator wrote both palettes until November 2026. An export it makes today has one set of colours, and a colorblind-safe version of a notation is a config of its own.

Because the conditional executes when the config file is included, the flag must be set **before** the `\include`:

```lilypond
#(define cnb:use-accessible-colors #t)
\include "MyNotation.ly"
{ c'4 d' e' f' }
```

Such a config guards its choice with `(defined? 'cnb:use-accessible-colors)`, so it works whether or not the engine defines the flag, and the flag has no effect on a config that has one palette.

### Chords of close notes

A notation's heads are often sized so that two of them a given interval apart just touch: a minor third, say, or a major third. A chord of that interval should stack its heads in one column, as two heads a third apart do on a conventional staff, and closer heads should part. Name the interval in semitones:

```lilypond
#(set! cnb:collision-semitones 3)   % minor thirds stack, seconds part
```

Heads that far apart or more share a column. Closer ones part as LilyPond parts a second: on one stem the upper head stands on the right, whichever way the stem goes. The same distance decides between two voices, where the up stem's head stands on the left and the down stem's on the right. The distance is the pitches' own, so it is exact on every staff, where LilyPond's `cnb:collision-threshold` counts half staff spaces.

The number may be less than the heads' height. Heads that share a column then overlap, and the higher is drawn over the lower, as in a notehead key signature.


### Key signatures from a mark list

With `cnb:keysig-style 'marks`, the key signature is drawn from `cnb:keysig-marks`, a table with one entry per key that the Configurator writes. The engine computes no layout: every mark and bar is drawn where the entry puts it.

An entry's key is the tonic's note name and alteration, as `\key` gives them (`0` = C … `6` = B; `1/2` sharp, `-1/2` flat), and the key's seven pitch classes in ascending order. C major and A minor differ by their tonic, and F♯ and G♭ major by their spelling. The entry itself gives:

- `(columns x …)`: each column's centre, in staff spaces from the signature's start.
- `(bars (x bottom top color thickness) …)`: a stem at `x` from semitone `bottom` to semitone `top`. `color` is a registered colour name or a hex string, and `thickness` is in staff spaces.
- `(marks …)`: each mark is either `(semi column head shape hollow color)`, `(semi column symbol shape cutout color)` or `(semi column sharp [scale [color]])` / `(semi column flat [scale [color]])`.
  - For a `head`, `shape` is a registered path name (a sized variant is its own name), `hollow` is a registered hollow name or `#f`, and `color` is a registered colour name.
  - A `symbol` is drawn as a `head` is, solid for a `cutout` of `#f` or hollow by a registered hollow name, but gets no ledger lines. It serves a head's added symbols, such as a dot's tail, and any symbol drawn without ledgers.
  - `sharp` and `flat` are Emmentaler's accidentals and get no ledger lines. The optional `scale`, a positive number such as `(semi column sharp 0.6473)`, scales the glyph about its origin, so the sharp's centre or the flat's bowl stays at the semitone. Without it, or with `1`, the glyph is drawn as Emmentaler draws it at the staff's size. Any other value warns, naming the key, and the sign is drawn unscaled. The optional `color` after the scale, a registered colour name or a hex string such as `(semi column sharp 0.6473 red-cc0000)`, colours the sign; a black sign writes none and is drawn as Emmentaler's glyph. A sign with a colour or an `at` writes its scale even when it is `1`, so the elements keep their positions.
  - `semi` is the engine semitone (middle C = 0), placed as notes are, through the pitch-axis hook when it is set.
  - Two marks at one semitone in neighbouring columns make a double notehead.
  - Any mark takes an optional last element, `(at dx . dy)`, in staff spaces, such as `(13 1 sharp 1 (at 0.1 . 0.25))`. With it, the stencil's origin goes to the column's x plus `dx` and the semitone's height plus `dy`, and its box is not centred. Without it, the mark is centred on its column with its origin at the semitone's height. A head's ledger lines stay at the staff positions its semitone takes and span the placed head, so they follow it along the staff.

```lilypond
#(set! cnb:keysig-style 'marks)
#(define cnb:keysig-marks
   '((((0 . 0) . (0 2 4 5 7 9 11))            ; C major
      . ((columns 0.5 1.5)
         (bars (1.0 8 16 "#ffd42a" 0.2))
         (marks (12 0 head crotchet-minim #f black-000000)
                (14 1 head crotchet-minim crotchet-minim-cutout black-000000))))))
```

The bars are drawn first, then every head's ledger lines, then the marks in the table's order, so marks layered at one semitone and column draw as written and no ledger covers a mark. A key change draws the new key's marks and no cancelling naturals. A key the table lacks draws no signature at all, and the engine warns, naming the key; it does not fall back to `'chord`. `docs/session-sets/030-keysig-mark-list/configurator-handoff.md` gives the format and the measured spacing.


## Known limitations

- **LilyPond 2.24.x and 2.26.x only.** Output differs slightly between the two (see [Requirements](#requirements)), and no other version has been tested.
- **Tested on Windows.** The engine and its test suites have been run on Windows only.
- **Configs are generated by the Configurator.** Writing a config by hand is possible, but the supported path is a [Chromatic Notation Configurator](https://github.com/darndestdabbler/chromatic-notation-configurator) export, as [its specification](https://github.com/darndestdabbler/chromatic-notation-configurator/blob/main/docs/CNB-LY-EXPORT-SPEC.md) describes it.
- **An export's ledger lines are for the treble clef.** The Configurator writes each pitch's ledger lines (`cnb:ledgers-by-semitone`, and the staff extensions in `cnb:continued-lines-by-semitone`) as staff positions under the treble clef. Under another clef, or an `\ottava`, the note moves and those lines do not, so a note can have a ledger line at the wrong height or none. The left hand of the [Liszt example](examples/pdf/hungarian-rhapsody-2-oval-3-3579.pdf) shows it: lines below the staff that belong to the notes above it.
- **Clefs and key signatures follow the score.** The engine displays the clef and key that the music's `\clef` and `\key` set; a config chooses only how they look (`cnb:clef-style`, `cnb:keysig-style`), not which clef or key is in force.


## Known Issues

1. **Comment syntax in Scheme blocks** — Inside `#(define ...)` blocks, use `;;` for comments, not `%%`. The `%%` style is only valid in LilyPond context. If you see "source expression failed to match any pattern", check for stray `%%` inside Scheme code.

2. **"No viable beam quanting found" on grace-note beams** — On a magnified staff (every CNB staff is), a 16th grace beam above the staff, with its stems pointing up, makes LilyPond 2.24 and 2.26 log `programming error: No viable beam quanting found. Using unquanted y value.` This is LilyPond's own defect, [issue 2383](https://gitlab.com/lilypond/lilypond/-/work_items/2383): when `staff-space` is not 1, LilyPond computes the range a beam may occupy in the wrong units, and that range can exclude every candidate position. The beam LilyPond engraves instead is within about a third of a staff space of where a fixed LilyPond places it. CNB carries no workaround: raising `Beam.details.region-size` silences the message but lifts these beams about two staff spaces. The smoke files 24c–24e are allowed this line in `tests/musicxml/expect.json`; drop the allowance once a LilyPond release carries the fix.


## How the four tools fit together

Conventional notation is built around the diatonic scale. For a musician who
knows the scales that makes it compact: the key signature says once which
notes change, and the hands know the rest. For a casual player it makes
reading hard once the music leaves the key of C, because every sharp and
flat has to be worked out. A chromatic notation gives each of the twelve
notes its own place, or its own look, so a note reads the same in every key.
People have proposed such notations for a long time, and the
[Music Notation Project](https://musicnotation.org/) collects many of them.

The four tools make such a notation easier to design, to engrave and to
learn. None is tied to one notation: each works from a description of it.

The tools are separate, and each is usable by itself: they are not stages
that a score has to pass through in turn. This engine needs only a config
file, whether the Configurator exported it or someone wrote it by hand.
What connects the tools is the files they pass:

- **Toolkit → Configurator.** The Toolkit writes each notehead as an SVG
  with its LilyPond path and stem anchors in `data-` attributes, and the
  Configurator imports it. The Configurator also has built-in noteheads,
  and imports a notehead drawn by hand in Inkscape.
- **Configurator → this engine.** The Configurator saves a design as JSON
  and exports it as a `.ly` config, in the format
  [the export's specification](https://github.com/darndestdabbler/chromatic-notation-configurator/blob/main/docs/CNB-LY-EXPORT-SPEC.md) gives. One
  `\include` of that config engraves any LilyPond score in the notation.
- **Configurator → Trainer.** The Trainer reads the same configuration.

Each tool knows only its own part:

| Tool | Knows | Does not know |
|------|-------|---------------|
| Music Glyph Toolkit | A notehead's geometry: its paths, its stem attachment points, its false hollows | Pitches, colours, the staff |
| Configurator | Which notehead, colour and fill each pitch and duration gets; the staff and ledger lines, the clef and the key signature; how to write them as LilyPond code | How to normalise an SVG (it trusts the Toolkit's geometry); how to engrave a score |
| This engine | How to place and draw noteheads, stems, ledger lines, clefs and key signatures on a chromatic staff, and engrave the score to PDF, SVG or PNG | How the notation was designed: it draws what the config says |

**What was hard before CNB:** Converting SVG paths to Scheme format by hand. Calculating stem attachment points manually. Writing modulus-cycling logic in Scheme. Debugging visual output without structured IDs. All of this required deep Scheme knowledge and tedious trial-and-error.

**What CNB makes easy:** The Inkscape extension normalizes paths, computes stem anchors, and pre-bakes LilyPond code. The Configurator assigns shapes to pitches, defines staff geometry, and generates the config file. The engine renders music. The notation designer focuses on creative decisions.

**The notations here.** **Kite notation** is an original system devised for
this project (see the naming note in [Acknowledgments](#acknowledgments)). It
has a hand-written reference configuration
(`Kite-4-369-Notation-Procedure.ly`), and
[`examples/notations/`](examples/notations/) holds four notations the
Configurator exported: Kite 4-369 and three oval notations, Oval-3-3579,
Oval-3-48 and Oval-4-369. The engine is also designed with an eye toward
systems like Paul Morris's Clairnote SN and Jan Braunstein's Chromatic Lyre
Notation. No configuration for either is in this repository, and neither
author has reviewed or endorsed this project.


## Maintaining the engine

The layout of the repository, the test suites, the corpus gate and how the
committed baselines and pictures are made are in
[docs/maintaining.md](docs/maintaining.md).


## Contributing

Questions, faults, ideas and changes are welcome.
[CONTRIBUTING.md](CONTRIBUTING.md) says where to ask, how to set up and run
the tests, and how a pull request is taken. You may also clone the engine
and make something else of it: it is in the public domain, and no
permission is needed.


## Acknowledgments

This engine's ledger-line module (`cnb/ledgers.ly`) was written after
studying how other chromatic-notation LilyPond implementations solve the
same rendering problem (which ledger lines a note needs). The file
documents which prior art informed it and how this engine's
implementation differs. It shares no code with, and is not a translation
of, the projects below — see its header comment for specifics.

- **Paul Morris** — creator of Clairnote SN notation
  ([clairnote.org](https://clairnote.org); the notation system design and
  site content are CC BY-SA 4.0). His separate LilyPond implementation,
  [`clairnote.ly`](https://github.com/PaulMorris/LilyPond-Clairnote), is
  licensed **GPL v3** — a different, stronger-copyleft license than the
  notation design itself. This project is not affiliated with or endorsed
  by Paul Morris.
- **Jan Braunstein** — creator of Chromatic Lyre Notation, documented via
  [The Music Notation Project](https://musicnotation.org/system/chromatic-lyre-notation-by-jan-braunstein/),
  with a separate LilyPond implementation
  ([`lyrebird.ly`](https://github.com/scaleshift-scores/scaleshift_conversion_scripts/blob/main/chromaticlyre.ly))
  that carries no license header. This project is not affiliated with or
  endorsed by Jan Braunstein.
- **The Music Notation Project** — criteria and community for alternative
  notation systems.

No configuration in this repo reproduces Clairnote SN or Chromatic Lyre
Notation, and no code from either project's LilyPond implementation is
copied or translated here.

> **Naming note:** "Kite notation" in this repo (`Kite-4-369-Notation-*.ly`) is an original system devised for this project. It is unrelated to Kite Giedraitis, a xenharmonic/microtonal music theorist who separately publishes notation and tuning work under the name "Kite."


## License

This work is dedicated to the public domain under the [CC0 1.0 Universal](https://creativecommons.org/publicdomain/zero/1.0/) license — see the [`LICENSE`](LICENSE) file for the full legal text. To the extent possible under law, the author has waived all copyright and related or neighboring rights to this work.

Note: this dedication covers this project's own original code only. LilyPond itself (which renders the `.ly` files here) is separately licensed GPL v2+; authoring input/config files that LilyPond processes is the standard, well-established case of *not* creating a derivative work of LilyPond (comparable to writing a document in a GPL word processor) — no obligation flows from LilyPond's license onto this repo's own files.
