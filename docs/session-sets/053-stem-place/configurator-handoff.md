# Configurator handoff — the stem's place, two attachment sets for one notehead (session 53)

**From:** `lilypond-chromatic-notation-base`, session 53 ("The stem's
place, two attachment sets for one notehead").
**To:** `chromatic-notation-configurator`: the sessions that carry both
attachment sets of a notehead, export both, and write the one line that
chooses between them (toward its 1.5.0 and the nine sample notations).
**Origin:** the operator's consultation of 2026-12-21 and 2026-12-22 (in
the Trainer, with Sol's and Argon's advice), which rebuilt the sample
notations' noteheads and settled that a stem's place, in the middle of
the notehead or at its side, is a choice within a notation and not a
notation of its own. The Inkscape Music Glyph Toolkit names the stems it
places `stem-up-side`, `stem-down-side`, `stem-up-middle` and
`stem-down-middle`. The minim points stay, as optional (the operator,
2026-12-21).
**Date:** 2026-12-22. **Release:** ships in engine 1.13.0 (session 55).

> **Cross-repo rule of engagement (unchanged since set 005):** export-spec
> changes are authored **Configurator-side** from this record. This
> session does not touch the Configurator's LY export spec. This file is
> the engine-contract source of truth for that work.

---

## 1. The record

An attachment record, registered with `cnb:register-attachment!`, now
has these keys. Each point is an `(x . y)` pair in LilyPond's normalised
notehead coordinates (±1 = the head's edges), as before.

| Key | Required | Meaning |
|---|---|---|
| `crotchet-up`, `crotchet-down` | yes | The crotchet's points, stem up and down |
| `minim-up`, `minim-down` | no | The minim's points; each one left out is read as its crotchet point |
| `place` | no | `'middle` or `'side`: where this record's own points are |
| `other` | no | A record of the same four keys (minims again optional) for the other place; read only with a `place` |

```lilypond
#(cnb:register-attachment! 'oval-attach
   '((place . side)
     (crotchet-up . (1 . 0)) (crotchet-down . (-1 . 0))
     (minim-up . (1 . 0)) (minim-down . (-1 . 0))
     (other . ((crotchet-up . (0 . 1)) (crotchet-down . (0 . -1))))))
```

The Toolkit's rects map as before: the **bottom-centre** of a `stem-up-*`
rect is the up point, the **top-centre** of a `stem-down-*` rect the down
point. The set the export writes as the record's own points, and so its
`place`, is the Configurator's choice; the other set goes in `other`.

**A record written for an earlier engine**, with neither `place` nor
`other`, reads exactly as it did, minim points included.

**Warnings.** `cnb:register-attachment!` gives one warning a run for
each fault, naming the attachment and the key, and stores the record
without the faulty part. LilyPond does not stop.

| Fault | Warning names | Stored without |
|---|---|---|
| `place` neither `'middle` nor `'side` | the attachment, `place` | `place`, and `other` with it |
| `other` without a valid `place` | the attachment, `other` | `other` |
| `other` missing `crotchet-up` or `crotchet-down` | the attachment, `other` | `other` |

A record without faults is stored as given.

---

## 2. The setting

Set after the include, one line for the whole score:

```lilypond
#(set! cnb:stem-place 'middle)
```

| Variable | Default | Values |
|---|---|---|
| `cnb:stem-place` | `#f` | `#f`: each notehead takes its record's own points, as every engine before 1.13.0 does. `'middle` or `'side`: a notehead whose record has that place, as its own `place` or as its `other`, takes those points |

**The fallback.** A record without the place asked for (a record with no
`place`, or one whose own place is the other and that has no `other`)
keeps its own points. A notation whose shapes carry one set for some and
two sets for others still engraves, the single-set shapes unmoved.

**Validation.** A value that is none of the three gives one warning
naming the variable and the value (`cnb:stem-place is centre, not #f,
'middle or 'side; using #f`), and the setting reads as `#f`.

**Read when the score is engraved**, not when the engine is included, so
a file that sets it after `\include "ChromaticNotationBase.ly"`, as an
export does, is honoured.

**Needs engine 1.13.0.** On 1.12.0 or older the variable is unbound and
LilyPond stops; a record's `place` and `other` are ignored, and a
minim point left out gives the minim no attachment point. An export using any of them
waits on the release.

---

## 3. What the engine draws

- **What follows the place:** the stem's attachment on a single head, a
  chord's (on the head LilyPond attaches it to), a beamed note's, and a
  repeated minim's, across its group or on one of its heads with
  `cnb:multinote-stem-on-head`.
- **What does not change:** the stem's length (still measured from the
  head's centre) and thickness, flags, beams, the stem's layer
  (session 54) and the key signature's marks, which have no stems.
- **No stem is drawn at both places**, and there is no place per pitch
  class or per duration: one setting for the score.

---

## 4. What was measured

On LilyPond **2.24.2** and **2.26.0**, one music file
(`tests/stem-place-music.ily`: 4 semitones per staff space, lines
−4 −2 2 4, repeat on at an overlap of 1/3, each repeated minim's stem on
one of its heads) rendered three times:

| Spec | `cnb:stem-place` | The ellipse's stems at |
|---|---|---|
| `tests/stem-place` | unset | its own set, the side one |
| `tests/stem-place-side` | `'side` | its own set, the side one |
| `tests/stem-place-middle` | `'middle` | its `other`, the middle one |

The ellipse (1.6 × 1 staff spaces) carries a side set (`place 'side`;
crotchets at the middle of the edges, minims 0.4 above or below it) and
a middle set as its `other` (centre top and bottom, no minim points, so
its minims read its crotchet points). Its 11 stems are crotchets and
repeated minims up and down, a two-note chord and a beamed run of four
eighths. Every one's attachment is within 0.001 staff spaces of the
chosen set's point: an up stem's right edge, a down stem's left edge, or
a centred stem's middle on the point's x, and the stem's near end on its
y. A solid diamond whose record has one set and no place has its 3 stems
at its own points, at the same place from measure 4's left edge and the
staff's top line in all three renders.

---

## 5. Verification status

- `engine-unit` and `engine-unit-2.26`: 677 assertions, all passing, 25
  of them the record's keys, its warnings and the setting.
- `engine-integration` and `engine-integration-2.26`: 2195 assertions,
  all passing, 42 of them in the three new specs. With the setting unset
  every existing golden and harvest is byte-identical to engine 1.12.0's.
- Engine 1.13.0 is released by session 55, after session 54, which draws
  every stem behind its notehead.
