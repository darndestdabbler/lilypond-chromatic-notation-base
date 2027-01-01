\version "2.24.2"

%% Integration test for how the staff extensions' continued lines join
%% (session 48), on Kite 4-369 with the Configurator's tables from its
%% cnb/fixtures/lines-beyond-the-staff.json (the fixture's own settings,
%% as tests/continued-lines-kite-4-369.ly sets them). Below the staff,
%% semitones -11 to 0 take the lines at -14 -12 -10 and -16 to -12 those
%% and -22 -20 -18 too; above it, 24 to 35 take 10 12 14. Semitone 1
%% (cis') takes none.
%%
%%   m1      a second's heads either side of the stem, below and above:
%%           one line at each height across both heads
%%   m2, m3  a run of eighths and of sixteenths: one line at each height
%%   m4-m5   across an ordinary bar line and a note with an accidental
%%   m6      c a c: -14 -12 -10 continue, -22 -20 -18 break at a
%%   m7      a cis' a: cis' takes no line and breaks them all
%%   m8      two voices, a rest in one: the line continues
%%   m9      a rest in every voice: the line breaks
%%   m10     a clef change (forced, the same clef) breaks it
%%   m11     a key change breaks it
%%   m12-m13 a double bar breaks it
%%   m14-m15 a final bar breaks it
%%   m16-m17 a system break: each system's piece ends at its own heads
%%   m18     two notes set far apart: still one line

\include "examples/notations/kite-4-369.ly"

#(set! cnb:ledgers-by-semitone
   '(
     (-39 . ()) (-38 . ()) (-37 . ()) (-36 . ()) (-35 . ()) (-34 . ())
     (-33 . ()) (-32 . ()) (-31 . ()) (-30 . ()) (-29 . ()) (-28 . ())
     (-27 . ()) (-26 . ()) (-25 . ()) (-24 . ()) (-23 . ()) (-22 . ())
     (-21 . ()) (-20 . ()) (-19 . ()) (-18 . ()) (-17 . ()) (-16 . ())
     (-15 . ()) (-14 . ()) (-13 . ()) (-12 . ()) (-11 . ()) (-10 . ())
     (-9 . ()) (-8 . ()) (-7 . ()) (-6 . ()) (-5 . ()) (-4 . ()) (-3 . ())
     (-2 . ()) (-1 . ()) (0 . ()) (1 . ()) (2 . ()) (3 . ()) (4 . ())
     (5 . ()) (6 . ()) (7 . ()) (8 . ()) (9 . ()) (10 . ()) (11 . ())
     (12 . ()) (13 . ()) (14 . ()) (15 . ()) (16 . ()) (17 . ()) (18 . ())
     (19 . ()) (20 . ()) (21 . ()) (22 . ()) (23 . ()) (24 . ()) (25 . ())
     (26 . ()) (27 . ()) (28 . ()) (29 . ()) (30 . ()) (31 . ()) (32 . ())
     (33 . ()) (34 . ()) (35 . ()) (36 . ()) (37 . ()) (38 . ()) (39 . ())
     (40 . ()) (41 . ()) (42 . ()) (43 . ()) (44 . ()) (45 . ()) (46 . ())
     (47 . ()) (48 . ())))
#(set! cnb:continued-lines-by-semitone
   '(
     (-39 . (-38 -36 -34 -30 -28 -26 -22 -20 -18 -14 -12 -10))
     (-38 . (-38 -36 -34 -30 -28 -26 -22 -20 -18 -14 -12 -10))
     (-37 . (-38 -36 -34 -30 -28 -26 -22 -20 -18 -14 -12 -10))
     (-36 . (-38 -36 -34 -30 -28 -26 -22 -20 -18 -14 -12 -10))
     (-35 . (-30 -28 -26 -22 -20 -18 -14 -12 -10))
     (-34 . (-30 -28 -26 -22 -20 -18 -14 -12 -10))
     (-33 . (-30 -28 -26 -22 -20 -18 -14 -12 -10))
     (-32 . (-30 -28 -26 -22 -20 -18 -14 -12 -10))
     (-31 . (-30 -28 -26 -22 -20 -18 -14 -12 -10))
     (-30 . (-30 -28 -26 -22 -20 -18 -14 -12 -10))
     (-29 . (-30 -28 -26 -22 -20 -18 -14 -12 -10))
     (-28 . (-30 -28 -26 -22 -20 -18 -14 -12 -10))
     (-27 . (-30 -28 -26 -22 -20 -18 -14 -12 -10))
     (-26 . (-30 -28 -26 -22 -20 -18 -14 -12 -10))
     (-25 . (-30 -28 -26 -22 -20 -18 -14 -12 -10))
     (-24 . (-30 -28 -26 -22 -20 -18 -14 -12 -10))
     (-23 . (-22 -20 -18 -14 -12 -10)) (-22 . (-22 -20 -18 -14 -12 -10))
     (-21 . (-22 -20 -18 -14 -12 -10)) (-20 . (-22 -20 -18 -14 -12 -10))
     (-19 . (-22 -20 -18 -14 -12 -10)) (-18 . (-22 -20 -18 -14 -12 -10))
     (-17 . (-22 -20 -18 -14 -12 -10)) (-16 . (-22 -20 -18 -14 -12 -10))
     (-15 . (-22 -20 -18 -14 -12 -10)) (-14 . (-22 -20 -18 -14 -12 -10))
     (-13 . (-22 -20 -18 -14 -12 -10)) (-12 . (-22 -20 -18 -14 -12 -10))
     (-11 . (-14 -12 -10)) (-10 . (-14 -12 -10)) (-9 . (-14 -12 -10))
     (-8 . (-14 -12 -10)) (-7 . (-14 -12 -10)) (-6 . (-14 -12 -10))
     (-5 . (-14 -12 -10)) (-4 . (-14 -12 -10)) (-3 . (-14 -12 -10))
     (-2 . (-14 -12 -10)) (-1 . (-14 -12 -10)) (0 . (-14 -12 -10)) (1 . ())
     (2 . ()) (3 . ()) (4 . ()) (5 . ()) (6 . ()) (7 . ()) (8 . ())
     (9 . ()) (10 . ()) (11 . ()) (12 . ()) (13 . ()) (14 . ()) (15 . ())
     (16 . ()) (17 . ()) (18 . ()) (19 . ()) (20 . ()) (21 . ()) (22 . ())
     (23 . ()) (24 . (10 12 14)) (25 . (10 12 14)) (26 . (10 12 14))
     (27 . (10 12 14)) (28 . (10 12 14)) (29 . (10 12 14))
     (30 . (10 12 14)) (31 . (10 12 14)) (32 . (10 12 14))
     (33 . (10 12 14)) (34 . (10 12 14)) (35 . (10 12 14))
     (36 . (10 12 14 18 20 22)) (37 . (10 12 14 18 20 22))
     (38 . (10 12 14 18 20 22)) (39 . (10 12 14 18 20 22))
     (40 . (10 12 14 18 20 22)) (41 . (10 12 14 18 20 22))
     (42 . (10 12 14 18 20 22)) (43 . (10 12 14 18 20 22))
     (44 . (10 12 14 18 20 22)) (45 . (10 12 14 18 20 22))
     (46 . (10 12 14 18 20 22)) (47 . (10 12 14 18 20 22))
     (48 . (10 12 14 18 20 22 26 28 30))))

\include "cnb/test-ids.ly"

{
  \time 4/4
  %% Lines break only where \break says, so each case is on one system.
  \override Score.NonMusicalPaperColumn.line-break-permission = ##f
  <a b>4 r <c''' d'''> r |
  a8 b a g a b a g |
  c'''16 d''' e''' d''' c''' d''' e''' d''' r2 | \break
  a2 a4 ais |
  a4 r r2 |
  c4 a c r |
  a4 cis' a r | \break
  << { a4 r b r } \\ { r4 g a r } >> |
  << { a4 r b r } \\ { g4 r a r } >> |
  a4 a \set Staff.forceClef = ##t \clef treble a r |
  a4 a \key g \major a r | \break
  a2 a \bar "||"
  a4 r2 r4 |
  a2 a \bar "|."
  a4 r2 r4 |
  a2 a \break
  a4 r2 r4 |
  \newSpacingSection
  \override Score.SpacingSpanner.spacing-increment = #12
  a4 a r2 |
}
