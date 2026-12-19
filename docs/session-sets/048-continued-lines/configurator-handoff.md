# Configurator handoff — the staff extensions, continued lines beyond the staff (session 48)

**From:** `lilypond-chromatic-notation-base`, session 48 ("The staff
extensions, continued lines beyond the staff").
**To:** `chromatic-notation-configurator`: its session 96, which exports
the new table and settings and holds the engraving to its preview.
**Brief:** the Configurator's `docs/planning/ledger-group-lines-brief.md`
(Configurator sessions 91–93), from the approved design
`docs/planning/lines-beyond-the-staff-design.md`.
**Date:** 2026-12-12. **Release:** ships in engine 1.11.0 (session 49).

> **Cross-repo rule of engagement (unchanged since set 005):** export-spec
> changes are authored **Configurator-side** from this record. This
> session does not touch the Configurator's LY export spec. This file is
> the engine-contract source of truth for that work.

---

## 1. The settings

All five are set after the include, as the brief's table gives them.

| Variable | Default | What it is |
|---|---|---|
| `cnb:continued-lines-by-semitone` | `'()` | An alist from engine semitone (middle C = 0) to the staff positions (half staff spaces from the middle line) of the continued lines a head at that pitch takes. The engine draws exactly these; the gap ledgers stay in `cnb:ledgers-by-semitone`, which LilyPond draws |
| `cnb:continued-line-thickness` | `#f` | Staff spaces. `#f` is the staff line's own thickness, read live from the `StaffSymbol` (`ly:staff-symbol-line-thickness`), so `\magnifyStaff` and `StaffSymbol.thickness` follow |
| `cnb:continued-line-color` | `#f` | `"#RRGGBB"`. `#f` is the `StaffSymbol`'s colour, live (black when unset) |
| `cnb:continued-line-length` | `2` | An isolated line's length in notehead widths, centred on its head. A joined line overhangs its first and last heads by (length − 1)/2 head widths |
| `cnb:continued-line-join` | `#t` | `#f`: each column its own line, cut back where neighbours would touch |

**Validation**, as the brief asks: a table that is not a list of
(integer . list of numbers) entries, a thickness or length that is not a
positive number or `#f`, a colour that is not `"#RRGGBB"` or `#f`, and a
join that is not a boolean each give one warning naming the variable and
the value, and the setting reads as its default (for a bad table, `'()`:
no continued lines at all). LilyPond does not stop.

**With `'()` and the four at their defaults** an export engraves byte for
byte as engine 1.10.0 does: the engraver records nothing and the
`LedgerLineSpanner` returns LilyPond's own stencil untouched. Every golden
and harvest of the engine is unchanged on 2.24 and 2.26.

**Needs engine 1.11.0.** A file that sets any of the five fails on 1.10.0
or older, where the variable is unbound and LilyPond stops.

---

## 2. What the engine draws

- **How.** A Staff engraver (`cnb-continued-lines-engraver`) records each
  time step's heads with the lines their semitones take, because
  LilyPond's own ledger collector skips any head whose ledger entry is
  empty (`no-ledgers`), which is most heads that take continued lines.
  `LedgerLineSpanner.stencil` then draws, on each system's piece,
  LilyPond's own ledgers with the continued lines under them, as one
  stencil. No grob of the engine's own was needed.
- **A column** is all the heads struck at one time step, every voice's: so
  a note of one voice never breaks another voice's line, and a rest in one
  voice breaks nothing while another voice has a note. Its extent is all
  its heads', a second's heads either side of the stem included.
- **A run**, at each height independently, is the neighbouring columns
  that take that height. It is one square-ended box from (length − 1)/2
  head widths before its first column's left edge to as far after its
  last column's right edge, the head width being the widest head of the
  end column.
- **A run breaks** at a time step with a rest and no note sounding in any
  voice, at a column that does not take the height, at a clef change, a
  key change, a double bar (`"||"`) and a final bar (`"|."`, `".|"`,
  `"|.|"`), and at a system break (each piece ends at its own heads). It
  crosses ordinary bar lines, accidentals and any distance.
- **Clef and key changes** are the Clef and KeySignature grobs whose
  `non-default` is `#t`. LilyPond makes both at every bar line, shown only
  at a line start, and those do not break a run (checked on 2.24 and 2.26).
- **Join off** draws each column its own line, length head widths. Where
  two neighbours' lines at one height would come closer than the
  spanner's `gap` (0.1), both are cut back to 0.05 either side of the
  midpoint between the heads, but never to less than a quarter head
  (`minimum-length-fraction`) beyond the head, as LilyPond limits ledgers.
- **Layout.** The lines are part of the spanner's stencil, whose vertical
  skylines come from the stencil, so the layout reserves their extent.
- **Unchanged:** every head's `cnb:ledgers-by-semitone` entry and the gap
  ledgers' own drawing, stems, the key signature's marks (their lines come
  through `cnb:ledgers-by-semitone`, brief §The settings), and anything
  under a pitch axis (the Configurator writes no table there).

---

## 3. Measured figures

Measured 2026-12-12 from the new specs' harvests, on LilyPond 2.24.2 and
2.26.0. **The two agree** to the harvest's 3 decimals everywhere but a
reserved distance (2.434 against 2.432, below). Units are staff spaces
before the magnification unless a row says otherwise. A line's length and
thickness are its box's; a head width is LilyPond's X extent (half an
isolated line), not the harvest's control-point hull, which overstates a
curved head (0.852 for Oval-3-48's 0.75, 1.703 for Oval-3-3579's 1.5).

### Beside the brief's table, at `cnb:default-magnify` 7/4

The tables are the Configurator's `cnb/fixtures/lines-beyond-the-staff.json`
at its own settings (reveal group, floating next-group, gap ledgers hold),
converted to staff positions as (semitone − 12) × 2 / semitones per staff
space; a crotchet on every semitone from −39 to 48, each followed by a
rest (`tests/continued-lines-kite-4-369`, `-oval-3-48`, `-oval-3-3579`).

| Notation | Continued lines, one octave below and above | Head width | Isolated line | A gap ledger | Line thickness | Lines drawn | Gap ledgers drawn |
|---|---|---|---|---|---|---|---|
| Kite 4-369 | −10 −12 −14 · 10 12 14 | 1.3333 (brief 1.3333) | 2.6669 (brief 2.6667) | — | 0.1000 | 381 | 0 |
| Oval-3-48 | −8 −10 · 8 10 | 0.7503 (brief 0.75) | 1.5006 (brief 1.5) | 1.1251 (brief 1.125) | 0.1000 | 224 | 30 |
| Oval-3-3579 | −15 −17 −19 −21 · 15 17 19 21 | 1.5003 (brief 1.5) | 3.0006 (brief 3.0) | 2.2503 (brief 2.25) | 0.1000 | 472 | 15 |

Every note takes exactly its table's continued lines, at its table's
heights, each centred on its head, and exactly its gap ledgers (3-48's C,
3-3579's B and C♯), which LilyPond draws as before, 0.2 thick and 1.5 head
widths long. The 0.0002–0.0006 over the brief is the 7/4 magnification
of 3-decimal SVG coordinates.

### At other sizes (Kite 4-369, `tests/continued-lines-magnify-*`)

| Size | Head width | Isolated line | Thickness | As drawn (global staff spaces) |
|---|---|---|---|---|
| `cnb:default-magnify` 1 | 1.333 | 2.667 | 0.1 | head 1.333, line 2.667, thickness 0.1 |
| `cnb:default-magnify` 7/4 | 1.333 | 2.667 | 0.1 | head 2.333, line 4.667, thickness 0.175 |
| `cnb:default-magnify` 5/2 | 1.333 | 2.667 | 0.1 | head 3.333, line 6.667, thickness 0.25 |
| `\magnifyStaff #2/3`, score defaults off | 1.333 | 2.667 | **0.15** | head 0.889, line 1.778, thickness **0.1** |

A run of two crotchets is one line from half a head before the first to
half a head after the second (5.032 at 1, 12.58 at 5/2, 3.354 at 2/3).

### Runs and breaks (`tests/continued-lines-runs`, Kite 4-369, 72 lines)

Every case of the brief engraves as it asks, each line measured from its
end heads to 0.002: a second's heads either side of the stem, one line;
eight eighths and eight sixteenths, one line each; across an ordinary bar
line and an accidental, one line; c a c, where the heights all three take
continue and c's lower group breaks at a; a cis', which takes none,
breaking all; two voices with a rest in one at each step, one line; a rest
in every voice, a clef change, a key change, a double bar, a final bar and
a system break, each breaking it; two crotchets set far apart (a spacing
increment of 12), one line.

### A gap ledger with continued lines (`tests/continued-lines-gap`)

Oval-3-48 at gapLedgersHold false: B (−1) and C (0) take the C ledger at
−6, LilyPond's, and the continued lines at −10 −8, the engine's. B alone
draws all three; in b c' b c' the continued lines are one line at each
height and each head keeps its own C ledger.

### Style, extent and join (Kite 4-369)

- **A styled staff line** (`tests/continued-lines-style`):
  `StaffSymbol.thickness` 2 and a red colour give continued lines 0.2 thick
  (the override replaces the 7/4 magnification's 0.175) and red
  (`rgb(80%, 0%, 0%)`), the staff lines' own.
- **The extent reserved:** the staff close under a staff whose notes take
  the lines at −10 −12 −14 sits 2.434 further down (2.432 on 2.26.0) than
  the same staff under the same staff with the engine's engraver removed,
  and its heads clear the lowest line.
- **Custom** (`tests/continued-lines-custom`): thickness 0.15 draws 0.2625
  at 7/4; colour `"#1a1a1a"` draws `rgb(10.1961%, …)`; length 2.5 draws an
  isolated line 5.834 (2.5 heads) and a run 0.75 of a head beyond its ends.
- **Join off** (`tests/continued-lines-join-off`): 33 lines, one a column.
  Crotchets set apart keep their full 2 head widths (4.667). Beamed eighths
  at 7/4 stand about 1.2 apart between heads, so the quarter-head minimum
  governs: neighbours' lines end 0.016 apart, or overlap by 0.483 where the
  heads are closest.

---

## 4. Where the engraving differs from the brief

1. **`\magnifyStaff` below 1.** LilyPond does not thin staff lines below a
   staff magnification of 1, so under `\magnifyStaff #2/3` the staff line,
   and with it a continued line, is 0.1 global staff spaces: 0.15 of the
   magnified staff space, not the 0.1 the preview draws. Above 1 the lines
   scale with the staff (0.175 at 7/4, 0.25 at 5/2). The preview should
   copy the staff line's drawn thickness.
2. **A repeat-mode minim or semibreve's "head"** is its whole group of
   heads (one NoteHead grob), so a line on a minim overhangs it by half the
   two-head group's width (1.944 on Kite at 7/4, not 1.167). The sweeps use
   crotchets, so the figures above are unaffected. If the preview takes a
   single head's width here, session 96 should say so and the engine can
   follow in a later session.
3. **Join off with close notes** may overlap, as LilyPond's own ledgers do,
   because a line never ends less than a quarter head beyond its head
   (§3, join off).
4. **Harvesting.** `cnb/test-ids.ly` tags each continued line
   `ll-cl-<system piece>-<staff position>-<index>` (data-type
   `continued-line`) and, on a staff whose table is set, each gap ledger
   `ll-gl-…` (data-type `gap-ledger`), so `engine-probe.js`'s
   `measureLedgers` can read each line's height, width and thickness. A
   staff without the table harvests as before. The harvester assigns an
   element to the nearest staff, so a line far below one staff may be
   given the next system's; the sweeps engrave on one system
   (`ly:one-line-breaking`) for that reason.
5. **Found, not fixed:** `cnb/test-ids.ly` stops LilyPond on a dotted rest
   (`cnb:test-id-dots` reads a pitch the rest's event lacks), with or
   without this session's changes. The new specs avoid dotted rests; the
   defect is for a later session.

---

## 5. Verification status

- `engine-unit` and `engine-unit-2.26`: 617 assertions, all passing: each
  setting's default, reader and fallback, and `cnb:continued-line-runs`
  (one column, joining, breaking, heights apart, distance, join off with
  its cut and its minimum).
- `engine-integration` and `engine-integration-2.26`: 2040 assertions, all
  passing, 1567 of them in the eleven new specs. No other golden or
  harvest changed.
- Engine 1.11.0 is released by session 49; Configurator session 96 waits
  on it.
