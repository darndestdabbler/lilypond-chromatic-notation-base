# Configurator handoff — heads that just touch, in one column (session 56)

**From:** `lilypond-chromatic-notation-base`, session 56 ("Heads that just
touch, in one column").
**To:** `chromatic-notation-configurator`, session 111, which exports the
new setting and gives each of the nine reference notations its interval.
**Origin:** the operator, 2026-12-24: a chord of the interval a notation's
heads are sized for should stack them in one column, and the Configurator's
session 107 measured why most did not.
**Date:** 2026-12-24. **Release:** ships in engine 1.14.0 (session 58).

> **Cross-repo rule of engagement (unchanged since set 005):** export-spec
> changes are authored **Configurator-side** from this record. This
> session does not touch the Configurator. This file is the
> engine-contract source of truth for that work.

---

## 1. The new setting

Set after the include, one line for the whole score:

```lilypond
#(set! cnb:collision-semitones 3)
```

| Variable | Default | Values |
|---|---|---|
| `cnb:collision-semitones` | `#f` | A positive number, whole or not: how far apart two heads must be, in semitones, to share a column. Under a pitch axis, in axis units: the axis's staff position / 2 × `cnb:semitones-per-staff-space`, so export `axisUnitsPerStaffSpace` there, as set 008's handoff asks |

- Heads that far apart **or more** share a column; closer ones part. So a
  notation whose heads touch at a minor third takes 3.
- The distance is exact, never a rounded staff position.
- It holds for the heads on one stem, and for the heads of an up-stem and
  a down-stem voice.
- A cluster alternates sides, as in LilyPond: each head is compared with
  the one before it from the stem's start.
- `#f` keeps LilyPond's comparison and `cnb:collision-threshold`. With a
  number, `cnb:collision-threshold` is not read.

**Validation.** Any other value (`0`, `-3`, a symbol) gives one warning
naming the variable and the value, and reads as `#f`. LilyPond does not
stop.

---

## 2. `cnb:collision-threshold` now takes effect

Until 1.13.0 it was read when the engine was included, before the export
set it, so every score engraved with 2. It is now read when the score is
engraved. **The exports that set it to anything but 2 change**:
Oval-2-3579 and Oval-3-48, which carry 1. With `cnb:collision-semitones`
set as below, the line is not read and need not be exported.

Its unit is LilyPond's: whole staff positions, half staff spaces. Heads
that many apart, **or closer**, part.

---

## 3. The nine notations

Measured on the Configurator's export baselines, unmagnified, with chords
a semitone to a major third apart, stem up and stem down, the same on
2.24.2 and 2.26.0. "Stacks from" is the smallest interval, in semitones,
whose two heads share a column. The 1.13.0 column is the exports as they
stand.

| Notation | `cnb:collision-semitones` | Stacks from, 1.13.0 | Stacks from, 1.14.0 |
|---|---|---|---|
| Oval-4-369 | 4 | 4 | 4, a major third |
| Oval-4-48 | 4 | above 4 | 4, a major third |
| Kite 4-369 | 4 | 4 | 4, a major third |
| Heart-4-369 | 4 | 4 | 4, a major third |
| Oval-3-369 | 3 | 4 | 3, a minor third |
| Oval-3-3579 | 3 | 3 | 3, a minor third |
| Oval-3-48 | 3 | above 4 | 3, a minor third |
| Para-3-3579 | 3 | 3 | 3, a minor third |
| Oval-2-3579 | 2 | 3 | 2, a whole tone |

At its own interval each notation's chord is one column of heads on one
side of the stem, each just touching the next. A semitone closer, one head
stands on the stem's other side.

---

## 4. How a close pair parts

As LilyPond parts a second, by the same distance:

- **On one stem** the upper head stands on the right, whichever way the
  stem goes. On an up stem the upper head moves right; on a down stem the
  **lower** head moves left. The session plan's wording, the upper head to
  the left of a down stem, is not what LilyPond does or what is done here.
- **In two voices** the up-stem head stands on the left and the down-stem
  head on the right, a head's width apart. A unison is still merged.
- **A defect goes with it.** On staffs of 3 and 4 semitones to the staff
  space, 1.13.0 could draw two voices a semitone apart on one another,
  because their positions round to the same one. With the setting on they
  part. With it off they still merge.

---

## 5. Heads that overlap

The number may be less than the heads' height. At 3, heads 4 semitones
tall stack their minor thirds, each overlapping the next. Nothing warns.

With the setting on, **the higher head is drawn over the lower**, whole, a
false hollow's overlay included, whatever the stem's direction and across
two voices. A `'chord` key signature draws its stack in the same order. A
`'marks` signature draws in its table's order, so a table lists a stack
from the lowest up to match. With the setting off the order of a chord's heads is
LilyPond's, which is not fixed.

The order is given by `NoteHead.layer`: 999 for the lowest head of a
column, one more for each head below. The stem stays behind every head and
clipped to the outside of them.

---

## 6. What stays LilyPond's

- A third and fourth voice still move by their `\voiceThree` and
  `\voiceFour` shift, however far apart the heads are.
- Crossed voices, the up stem on the lower note, stand in one column when
  they are far enough apart, and part when closer, to one side or the
  other depending on how their positions round.
- A score's own `\override` of `Stem.note-collision-threshold` or
  `NoteCollision.note-collision-threshold` wins over both settings.

Specs: `tests/heads-that-touch*.ly`. What was measured first, and why it is
done this way: `report.md` beside this file.
