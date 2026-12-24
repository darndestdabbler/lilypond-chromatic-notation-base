\version "2.24.2"

%% The chords of tests/heads-that-touch.ly with cnb:collision-semitones 2:
%% only a semitone parts, and heads 4 semitones high stack their whole
%% tones.

%% Rendered as before the engine's score defaults, so the baseline holds.
#(define cnb:score-defaults #f)
\include "ChromaticNotationBase.ly"

#(set! cnb:collision-semitones 2)

\include "tests/heads-that-touch-music.ily"

%% After \touchChords, whole tones of heads 4 semitones high: solid, up,
%% and with false hollows, down.
\touch {
  \time 8/4
  \touchChords
  \touchStaff 3 touch-tall solid ##f \stemUp <c' e' d'>4
  \touchStaff 3 touch-tall false ##f \stemDown <c'' e'' d''>4 |
}
