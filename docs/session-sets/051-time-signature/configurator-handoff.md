# Configurator handoff — the time signature's size and placement (session 51)

**From:** `lilypond-chromatic-notation-base`, session 51 ("The time
signature's size and placement").
**To:** `chromatic-notation-configurator`: its session 100, which edits,
previews and exports the two settings.
**Origin:** the operator's consultation of 2026-12-19, which engraved Oval-4-48
and found LilyPond's own time signature heavy beside its 4-semitone heads.
On that staff the signature's two digits fill the staff from the lowest
line to the highest, centred on the middle. Clairnote keeps the digits'
size on a staff compressed to three quarters, so they stand about two
thirds of the staff high, and moves them down into the lower octave. The
trial set `TimeSignature.font-size` to −3.5 and `Y-offset` to −0.7 in
the score; the operator asked for the size and the placement as
settings, in semitones as the clef's are.
**Date:** 2026-12-19. **Release:** ships in engine 1.12.0 (session 52).

> **Cross-repo rule of engagement (unchanged since set 005):** export-spec
> changes are authored **Configurator-side** from this record. This
> session does not touch the Configurator's LY export spec. This file is
> the engine-contract source of truth for that work.

---

## 1. The settings

Set after the include, as the clef's settings are:

```lilypond
#(set! cnb:time-signature-size-semitones 10)
#(set! cnb:time-signature-centre-semitones -3)
```

| Variable | Default | Values |
|---|---|---|
| `cnb:time-signature-size-semitones` | `#f` | `#f`: LilyPond's own size, as every engine before 1.12.0 draws it. A positive number N: the signature is scaled so that a two-digit signature, both digits, spans N semitones |
| `cnb:time-signature-centre-semitones` | `#f` | `#f`: LilyPond's own placement, centred on the staff's middle. A number N: the signature is moved so that its centre stands N semitones above the staff's middle, below it when N is negative |

Each works alone: a size with the centre unset keeps LilyPond's own
centre, scaled about the staff's middle (it stays within 0.02
staff-spaces of the middle). A centre with the size unset keeps
LilyPond's own size.

**What 0 means.** A **size of 0 is refused**: it warns and reads as
`#f`, LilyPond's own size. A **centre of 0** is a real value: the
signature's centre stands on the staff's middle, which is where LilyPond
puts it anyway, to within its digits' own asymmetry (up to 0.03
staff-spaces on 12/8).

**Validation.** A size that is not `#f` or a positive number, or a
centre that is not `#f` or a number, gives one warning naming the
variable and the value, for example
`cnb:time-signature-size-semitones is 0, not #f or a positive number;
using #f`, and the setting reads as `#f`. LilyPond does not stop.

**Read when the score is engraved**, not when the engine is included
(`TimeSignature.stencil` is `cnb:time-signature-stencil`,
`cnb/time-signature.ly`). A file that sets the settings after
`\include "ChromaticNotationBase.ly"`, as an export does, is honoured.

---

## 2. Units and scaling

- **Semitones to staff-spaces:** N / `cnb:semitones-per-staff-space`,
  the same linear division as `cnb:clef-size-semitones`. The pitch-axis
  hook (`cnb:get-pitch-staff-position`) is not consulted: these are
  lengths, not pitches.
- **Staff-spaces to the page:** times the staff's own staff-space, the
  factor that `cnb:default-magnify` (7/4 at the score defaults) and
  `\magnifyStaff` set. Both settings therefore follow the magnification,
  on every staff of a score and at a time change in mid-line.
- **The size's reference** is the signature's own fraction drawn as
  LilyPond's two-digit signature (`\compound-meter`) at the grob's font
  size. The engine measures it per fraction because LilyPond's digits
  differ slightly in height: on 2.24.2 a 2/4 is 4.016 staff-spaces, 6/8
  4.000 and 12/8 4.064. Every two-digit signature therefore meets the
  size exactly.
- **A single-digit signature or a C or cut-C sign** takes the scale of
  its two-digit signature: a C is scaled as 4/4 is, a cut-C as 2/2, a
  single-digit 3 as 3/4. Such a sign stands at its own height times that
  scale, about half the size on LilyPond's glyphs (a C is 2 staff-spaces
  unscaled).
- **Width.** The signature is scaled about its own origin, so the space
  it takes in the line follows its drawn width: a smaller signature
  brings the first note nearer. A centre moves it vertically only.

A preview that draws the signature at N semitones high, centred N′
semitones above the middle, matches the engine for two-digit
signatures. For a C or single-digit sign it matches when the preview
scales the sign by its two-digit signature's scale.

---

## 3. What was measured

On LilyPond **2.24.2** and **2.26.0**, one music file
(`tests/time-signature-size-placement-music.ily`: two staves, 2/4 then
3/4, 6/8 and 12/8 as changes in mid-line, a C, and a 3/4 in the
single-digit style) rendered eight times. Each signature records its
stencil's own extent, as LilyPond computed it, in the SVG. The
harvester's glyph box bounds the outline's control points, not its
curves, so it cannot measure to 0.001.

| Spec | Staff | Magnification | Size | Centre |
|---|---|---|---|---|
| `tests/time-signature-size-placement` | Oval-3-48, the 4-8 staff | 7/4 | 10 | −3 |
| `…-size-only` | 4-8 | 7/4 | 10 | `#f` |
| `…-centre-only` | 4-8 | 7/4 | `#f` | −3 |
| `…-unset` | 4-8 | 7/4 | `#f` | `#f` |
| `…-kite-4-369` | Kite 4-369, the 3-6-9 staff | 7/4 | 10 | −3 |
| `…-magnify-1` | 4-8 | `cnb:default-magnify` 1 | 10 | −3 |
| `…-magnify-5-2` | 4-8 | `cnb:default-magnify` 5/2 | 10 | −3 |
| `…-magnify-staff` | 4-8 | `\magnifyStaff #3/2` | 10 | −3 |

On every render and both versions:

- Every two-digit signature (2/4, 3/4, 6/8, 12/8) is exactly the size
  high: 2.5 staff-spaces on the 4-8 staff and 3.333 on the 3-6-9 staff.
  Its centre is exactly the centre's height: 0.75 staff-spaces below the
  middle on the 4-8 staff and 1 on the 3-6-9 staff. Both hold within
  0.001 staff-spaces, on both staves of the score.
- The C and the single-digit 3 match their two-digit signature's scale
  to within 0.001 staff-spaces. At a size of 10 on the 4-8 staff, the C
  is 1.240 staff-spaces high on 2.24.2 and 1.249 on 2.26.0, and the 3 is
  1.245 and 1.250.
- LilyPond's own signatures, with neither setting set, are unchanged:
  their height and centre are LilyPond's own.
- The first note after the opening 2/4 stands at x 15.796 on 2.24.2 and
  15.334 on 2.26.0 with the size set, against 16.827 and 16.358 at
  LilyPond's own size. A centre alone does not move it.

---

## 4. Verification status

- `engine-unit` and `engine-unit-2.26`: 652 assertions, all passing. 24
  of them cover the settings' defaults, readers, validation and fallback,
  and the target height and centre on two staff designs.
- `engine-integration` and `engine-integration-2.26`: 2153 assertions,
  all passing, 57 of them in the eight new specs. With both settings
  unset every existing golden and harvest is byte-identical to engine
  1.11.0's.
- A file that sets the variables needs engine **1.12.0**: on 1.11.0 or
  older they are unbound and LilyPond stops. Session 52 releases 1.12.0,
  and Configurator session 100's export waits on it.
