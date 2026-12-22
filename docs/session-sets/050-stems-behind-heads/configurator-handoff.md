# Configurator handoff — stems behind the noteheads (session 50)

**From:** `lilypond-chromatic-notation-base`, session 50 ("Stems behind
the noteheads").
**To:** `chromatic-notation-configurator`: its session 99, which exports
the setting, and its session 101, which makes Oval-4-48 its fifth
reference notation.
**Origin:** the operator's consultation of 2026-12-19 (in the Trainer),
which engraved Joy to the World in Oval-4-48 (4-semitone ovals in three
colours on the 4-8 staff, the hollows white-filled) and read it best with
each stem drawn behind its notehead; the trial overrode `Stem.layer` to
997 in the score.
**Date:** 2026-12-19. **Release:** ships in engine 1.12.0 (session 52).

> **Cross-repo rule of engagement (unchanged since set 005):** export-spec
> changes are authored **Configurator-side** from this record. This
> session does not touch the Configurator's LY export spec. This file is
> the engine-contract source of truth for that work.

---

## 1. The setting

Set after the include, beside `cnb:false-hollow`, which Oval-4-48 also
sets to `#t`:

```lilypond
#(set! cnb:stems-behind-heads #t)
```

| Variable | Default | Values |
|---|---|---|
| `cnb:stems-behind-heads` | `#f` | `#f`: each stem drawn over its notehead, as every engine before 1.12.0 draws it. `#t`: each stem drawn under its notehead and under a false hollow's white overlay, still over the staff lines |

**Validation.** A value that is not a boolean gives one warning naming
the variable and the value (`cnb:stems-behind-heads is yes, not #t or #f;
using #f`), and the setting reads as `#f`. LilyPond does not stop.

**Read when the score is engraved**, not when the engine is included, so
a file that sets it after `\include "ChromaticNotationBase.ly"`, as an
export does, is honoured.

**Needs engine 1.12.0.** On 1.11.0 or older the variable is unbound and
LilyPond stops, so session 99's export waits on the release.

---

## 2. What the engine draws

- **The layers.** `Stem.layer` is a callback (`cnb:stem-layer`,
  `cnb/stems.ly`): **1000** with the setting `#f`, over the noteheads at
  **999** and the ledgers at **998**; **997** with it `#t`, under both.
  The staff lines stay at LilyPond's default 0, under the stems. The
  trial's 997 is the engine's.
- **What follows it:** every Stem grob, so a single note's stem, a chord's
  (one stem for all its heads), a beamed note's and a repeated minim's,
  on one of its heads with `cnb:multinote-stem-on-head`.
- **What does not change:** flags and beams (their own grobs and layers),
  the key signature's marks (drawn in the KeySignature's own stencil),
  and the stem's attachment, length, thickness and position. Nothing
  under a pitch axis is touched.
- **A centre anchor is hidden.** A stem anchored at a head's centre,
  `'(0 . 0)`, runs through the head, which is then painted over it: the
  setting is meant for stems anchored at a head's edge, as Oval-4-48's
  are. A preview that offers the setting with a centre anchor should say
  so.

---

## 3. What was checked

On LilyPond **2.24.2** and **2.26.0**, one music file
(`tests/stems-behind-heads-music.ily`: 4 semitones per staff space, lines
−4 −2 2 4, a tilted oval anchored at its edges, solid on even semitones
and hollow on odd, repeat on at an overlap of 1/3, the repeated minim's
stem on its head) rendered four times:

| Spec | `cnb:stems-behind-heads` | `cnb:false-hollow` |
|---|---|---|
| `tests/stems-behind-heads` | `#t` | `#f` |
| `tests/stems-behind-heads-false-hollow` | `#t` | `#t` |
| `tests/stems-behind-heads-off` | `#f` | `#f` |
| `tests/stems-behind-heads-off-false-hollow` | `#f` | `#t` |

Each has 14 stems: solid and hollow crotchets up and down, solid and
hollow repeated minims up and down, a solid and a hollow two-note chord
and a beamed run of four eighths. With the setting on, every stem comes
before each of its heads in the SVG's drawing order; with it off, after.
Every stem's box (x, y, width, height) is the same with the setting on
and off, to the harvest's 3 decimals, on each version: the setting moves
no stem and changes no length or thickness.

---

## 4. Verification status

- `engine-unit` and `engine-unit-2.26`: 628 assertions, all passing, 11
  of them the setting's default, reader, fallback and layer.
- `engine-integration` and `engine-integration-2.26`: 2096 assertions,
  all passing, 56 of them in the four new specs. With the setting unset
  every existing golden and harvest is byte-identical to engine 1.11.0's.
- Engine 1.12.0 is released by session 52; Configurator sessions 99 and
  101 wait on it.
