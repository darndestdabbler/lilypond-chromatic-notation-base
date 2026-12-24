\version "2.24.2"

%% Heads that just touch, in one column (session 56): with
%% cnb:collision-semitones 3, heads 3 semitones apart or more share a
%% column and closer ones part, on staffs of 2, 3 and 4 semitones to the
%% staff space. Heads that overlap in one column are drawn the higher over
%% the lower, as in the key signature. The notation and the chords are
%% tests/heads-that-touch-music.ily.

%% Rendered as before the engine's score defaults, so the baseline holds.
#(define cnb:score-defaults #f)
\include "ChromaticNotationBase.ly"

#(set! cnb:collision-semitones 3)

\include "tests/heads-that-touch-music.ily"

%% Measure 1: \touchChords, then the staff of 3's chord with its stem up.
%% Measure 2: two voices, a whole tone and a minor third apart on a staff
%%            of 3, a semitone and a major third on a staff of 4.
%% Measure 3: a beamed run, its first chord dotted, and repeated minims.
%% Measure 4: semibreves.
%% Measure 5: a pitch axis, whose unit is two semitones: from the bottom
%%            the heads are 1 and 3 units apart. Then heads 4 semitones
%%            high, their minor thirds stacked and overlapping: solid, in
%%            chords of two, up, and of three, down; with true hollows, of
%%            three, up,
%% Measure 6: and of two, down; with false hollows, of four, up and down,
%%            and in two voices.
%% Measure 7: a staff magnified to 7/4, up and down, then heads of
%%            another size, up and down.
\touch {
  \time 4/4
  \touchChords \touchStaff 3 touch-head solid ##f \touchChord |
  \touchStaff 3 touch-head solid ##f \touchVoices { fis'4 g' } { e'4 e' }
  \touchStaff 4 touch-head solid ##f \touchVoices { f'4 gis' } { e'4 e' } |
  \touchStaff 3 touch-head solid ##f
  \stemUp <e' f'>8.[ <e' g'>16 <e' fis'>8 <e' gis'>] <e' f' bes'>2 |
  <e' f' bes'>1 |
  \touchStaff 3 touch-head solid ##t <e' g' cis''>4
  \touchStaff 3 touch-tall solid ##f <c' ees'>4 \stemDown <a' c'' ees''>
  \touchStaff 3 touch-tall true ##f \stemUp <a' c' ees'>4 |
  \stemDown <c'' ees''>4
  \touchStaff 3 touch-tall false ##f
  \stemUp <c' ees' ges' a'>4 \stemDown <a'' c'' ees'' ges''>
  \touchVoices ees'4 c'4 |
  \touchStaff 3 touch-head solid ##f
  \magnifyStaff #7/4 \stemUp <e' f'>4 \stemDown <e'' g''>
  \magnifyStaff #1 \magnifyMusic 0.63 { \stemUp <e' f'>4 \stemDown <e'' g''> } |
}
