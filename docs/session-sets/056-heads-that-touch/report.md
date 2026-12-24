# Session 56: heads that just touch, in one column

What was measured before the code, on LilyPond 2.24.2 and 2.26.0, and the
way chosen. The probes were rendered to SVG and read with
`tools/harvest_svg.py`. Their head is an ellipse 1.6 staff spaces wide,
with its stem at its side.

## The order a stack is drawn in

- **A notehead key signature** draws its marks from the lowest up: the
  colours of C major's eight heads come in pitch order on both versions
  (`cnb:keysig-markup-list`'s second pass). In a stack each head is drawn
  over the one below it. A `'marks` signature draws in its table's order.
- **A chord, and two voices, today**: no fixed order. `<c' ees'>` drew the
  E flat first and `<c' e'>` in one measure drew the E first, in another
  the C. All heads have layer 999, and within a layer LilyPond promises
  nothing. The order has to be given by `NoteHead.layer`.

## How LilyPond compares and parts

Read in LilyPond's source for both versions, then measured.

- **One stem** (`Stem::calc_positioning_done`). From the stem's start, a
  head is parted from the one before when their staff positions differ by
  less than 0.1 + the threshold, a whole number, unless that one is
  parted already. A parted head moves by its right edge less half the
  stem's thickness (1.1 thicknesses when the first two are a unison, 2 for a
  semibreve, 0 for a breve or longer): to the right on an up stem, to the
  left on a down stem.
- **Which head moves.** The upper head of a close pair stands on the
  right whichever way the stem goes: on a down stem it is the lower head
  that moves, to the left. The session plan's words "the upper [...] to
  the left of a down stem" describe the opposite, but it also asks for
  heads to part "as LilyPond parts a second", and that is what is done.
- **Two voices** (`NoteCollision`, `check_meshing_chords`). Positions are
  rounded to whole ones. If the up chord's lowest is more than the
  threshold above the down chord's highest, both stay in one column.
  Otherwise the columns are moved apart, or, if positions coincide, merged.
- **A defect this uncovers**, present in 1.13.0: on staffs of 3 and 4
  semitones to the staff space, two voices a semitone apart can round to
  one position. LilyPond then takes them for a unison and draws one head
  on the other (E and F: 0.000 apart, where 1.600 is a parted pair).

## The candidates

**A threshold computed for each stem: rejected.** On 3 semitones to the
staff space, up-stem chords on E, the distance between the columns:

| Threshold | semitone | whole tone | minor third | major third |
|---|---|---|---|---|
| 1 | 0.735 | 0.000 | 0.000 | 0.000 |
| 2 | 0.735 | 0.736 | 0.735 | 0.000 |

Parting a whole tone needs 2 and stacking a minor third needs 1, so a
chord that holds both has no threshold that serves it. The same on both
versions.

**The engine's own arrangement after LilyPond's, from
`Stem.before-line-breaking`: chosen** for the heads of one stem. With the
setting on, the stem's threshold is one at which LilyPond parts nothing.
LilyPond aligns the heads, then the engine parts the close ones by
LilyPond's own distance. The first head never moves, so every stem keeps a
head at relative X = 0, which 2.24.2 needs.

**For two voices a threshold does serve**, since LilyPond asks one
question of the pair of chords: if no two of their heads are close, a
threshold that keeps them in one column; if some are, the largest rounded
distance of a close pair, and LilyPond parts them its own way. Two close
heads that round to one position are kept from merging by a `style` of
their own, which the engine's heads do not otherwise read.

The prototype, on both versions:

- Setting unset, staffs of 2, 3 and 4: every head's column and order as
  on 1.13.0.
- Setting 3, staffs of 2, 3 and 4: semitones and whole tones part, minor
  and major thirds share a column, up, down, in chords of three and four,
  in two voices, minims and semibreves.
- Setting 3 on a staff of 2, where LilyPond's default threshold makes the
  same choices: all 190 elements of a score with up to four voices, beams,
  flags, dots, ledgers, a semibreve, a breve, sized heads and a second
  staff at 5/2 stand where 1.13.0 puts them, largest difference 0.0000.
  So too with the stem in the middle of the head and with taller heads.
- A twelve-measure score of four voices, all chords, with and without a
  pitch axis and x-offsets: no crash on 2.24.2 or 2.26.0.
- A score's own `Stem` or `NoteCollision` override still wins.

## Limits that stay LilyPond's

- A third and fourth voice still move by their `\voiceThree` and
  `\voiceFour` shift, however far apart the heads are: LilyPond compares
  only the outer up chord and down chord by threshold.
- Crossed voices (the up stem on the lower note) that are close part to
  one side or the other depending on how their positions round.

## Goldens and examples the live threshold changes

None. No file under `tests/` or `examples/`, and none of the scores at the
root, sets `cnb:collision-threshold`, so each still engraves with the
default 2, and every harvest baseline stands on 2.24 and 2.26. Of the
Configurator's exports, those of Oval-2-3579 and Oval-3-48 set it to 1 and
do change: their heads a whole tone (Oval-2-3579) and a minor third
(Oval-3-48) apart now share a column. The Oval-3-48 notation in
`examples/notations/` is an earlier export, without the line.

## The unset render against engine 1.13.0

`tests/heads-that-touch-unset.ly`, chords 1 to 4 semitones apart on staffs
of 2, 3 and 4 and two voices, was engraved with this session's engine and
with 1.13.0's: the two SVGs are byte for byte the same, on 2.24.2 and on
2.26.0. Every earlier spec passes on both with no harvest changed.

The specs' chord holds all four intervals at once, 1, 4, 3, 4 and 2
semitones from the bottom up: the major thirds between the close pairs
start each one afresh. Since session 57 it stands with its stem up and down
on each of the three staffs at every setting. That wider unset render was
compared with 1.13.0's again, and the two SVGs are byte for byte the same on
2.24.2 and on 2.26.0.

## A crash of LilyPond 2.24.2's own

One whole run of the 2.24 suite lost a render, `continued-lines-runs.ly`,
to an access violation (exit 3221225477, nothing on stderr). The same
crash was then provoked with both engines: about 1,000 renders of all the
earlier test scores, seven at a time, gave 2 with 1.13.0's engine
(`breve-shape-double.ly`, `time-signature-size-placement-kite-4-369.ly`)
and 3 with this session's (`breve-shape-double.ly`,
`continued-lines-runs.ly`, `clef-text-anchor.ly`), and one render that hung.
`continued-lines-runs.ly` alone, 380 times with each, gave none. So it is
rare, tied to no score, and older than this session. A render lost to it
passes when run again. Since session 57 `tools/run_tests.py` does that once
by itself and says so.
