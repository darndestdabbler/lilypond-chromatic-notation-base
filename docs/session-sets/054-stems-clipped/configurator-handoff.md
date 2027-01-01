# Configurator handoff — every stem behind its notehead and clipped to it, and the false hollow's colour (session 54)

**From:** `lilypond-chromatic-notation-base`, session 54 ("Every stem
behind its notehead and clipped to it, and the false hollow's colour").
**To:** `chromatic-notation-configurator`: the sessions that stop
exporting `cnb:stems-behind-heads`, offer the false hollow's colour, and
build the nine sample notations toward its 1.5.0.
**Origin:** the operator's consultation of 2026-12-21 and 2026-12-22 (in
the Trainer, with Sol's and Argon's advice). A stem is always drawn
behind its notehead, with no setting, since a stem has a thickness and,
drawn over a coloured head, hides part of it even at the side. Behind is
not enough for a stem in the middle of a true hollow, or for a chord's
stem passing behind the hollow heads below its end: it shows through the
hollow. So the stem is also clipped to the outside of every notehead it
passes, which the operator approved. And a false hollow is filled with
the page's colour, not always white, for a score set on a tinted page.
**Date:** 2026-12-22. **Release:** ships in engine 1.13.0 (session 55).

> **Cross-repo rule of engagement (unchanged since set 005):** export-spec
> changes are authored **Configurator-side** from this record. This
> session does not touch the Configurator's LY export spec. This file is
> the engine-contract source of truth for that work.

---

## 1. The rule

Every stem, in every score, is drawn:

- **behind** its noteheads: `Stem.layer` is 997, under the noteheads
  (999) and the ledgers (998), over the staff lines;
- **clipped**: only where it lies outside the outline of every notehead
  on it: its own head, each head of a chord, each head of a repeated
  minim's group. The outline is the head's shape as drawn (sized,
  magnified, placed), whatever the hollow mode, without its off-key
  mark. So nothing of the stem shows inside a true hollow or under a
  false one, and a stem attached in the middle of its head shows only
  past the head's edge.

Only the drawing changes. The stem keeps LilyPond's extents, so its
attachment (session 53's `cnb:stem-place` and the attachment record), its
length (still measured from the head's centre), the spacing, beams and
flags are as before. A stem wholly inside its heads draws nothing and
warns nothing. A conventional LilyPond notehead, where the engine draws
none of its own, is drawn as LilyPond draws it.

There is no setting to draw a stem over its head again, and no clipping
of beams, flags, ledgers or staff lines.

---

## 2. The retired variable

| Variable | Since 1.13.0 |
|---|---|
| `cnb:stems-behind-heads` | **Retired.** Still bound (`#f`), so a file exported by Configurator 1.4.0 that sets it still compiles; no longer read, and no longer validated. Every stem is behind its heads whatever it is set to. |

**The Configurator stops exporting it.** An export for engine 1.13.0 or
later has nothing to write for the stem's layer. An export that still
writes the line does no harm.

---

## 3. The false hollow's colour

Set after the include, one line for the whole score:

```lilypond
#(set! cnb:false-hollow-color "#f4ecd8")
```

| Variable | Default | Values |
|---|---|---|
| `cnb:false-hollow-color` | `"#ffffff"` | A `"#RRGGBB"` string, as the registered colours are written: the colour that fills a false hollow's overlay (`cnb:false-hollow #t`) on a notehead and on the key signature's heads |

**Validation.** Any other value (`"f4ecd8"`, `"#fff"`, a symbol, `#f`)
gives one warning naming the variable and the value
(`cnb:false-hollow-color is "#fff", not a "#RRGGBB" string; using
"#ffffff"`), and the overlay is white. LilyPond does not stop.

**Read when the score is engraved**, so a file that sets it after
`\include "ChromaticNotationBase.ly"`, as an export does, is honoured.
True hollows are unchanged: they are holes, and show the page itself.

**Needs engine 1.13.0.** On 1.12.0 or older the variable is unbound and
LilyPond stops, so an export that writes it waits on the release. An
export that leaves it out, or writes white, draws as every earlier
engine did.

---

## 4. What was measured

On LilyPond **2.24.2** and **2.26.0**:

- **Nothing moved.** Every golden and harvest was regenerated. Every
  score with a stem changed in its drawing order and, where a stem
  crossed a head, in the stem's drawn shape; five stemless scores changed
  only in their time signature and clef's drawing order. Against engine
  1.12.0's 130 harvests, every element's position and extent is within
  0.001 staff spaces, and each of the 2198 stems' drawn boxes lies inside
  its old one.
- **The clip.** One music file (`tests/stem-clipped-music.ily`: 4
  semitones per staff space, lines −4 −2 2 4, an ellipse solid on even
  semitones and hollow on odd, repeat on, each repeated minim's stem on
  one of its heads) rendered with true hollows (`tests/stem-clipped`) and
  with false hollows and `cnb:false-hollow-color "#f4ecd8"`
  (`tests/stem-clipped-false-hollow`). Its 19 stems are middle and side
  stems up and down on solid and hollow heads, a chord of four heads, two
  of them hollow, its stem up from the lowest and behind the other three,
  a beamed run of four eighths, two repeated minims, a head 2 × 1.25
  staff spaces sized by its own path, and two heads under
  `\magnifyMusic 0.63`. Every stem is drawn before its heads; no point of
  its drawn pieces lies more than 0.001 staff spaces inside a head's
  outline (at most 0.00017 measured); and every point of LilyPond's own
  stem more than 0.001 outside every head is drawn (none missing).
- **The colour.** In the false-hollow render every false hollow's
  overlay, on a notehead, on each head of a repeated minim and on the A
  major key signature's heads, is `#f4ecd8`, and none is white.
- **The old setting.** `tests/stems-behind-heads` (`#t`), `-off` (`#f`)
  and `-unset` render the same notes with every stem before its head and
  the same stem boxes.

---

## 5. Verification status

- `engine-unit` and `engine-unit-2.26`: 686 assertions, all passing, 19
  of them the outline reader, the strip clip and the colour setting.
- `engine-integration` and `engine-integration-2.26`: 2250 assertions,
  all passing, 41 of them in the two new specs.
- `engine-examples` and `engine-examples-2.26`: the 8 example scores
  engrave on both; their PDFs and previews are re-engraved with 2.24.2.
- Engine 1.13.0 is released by session 55, with session 53's stem place.
