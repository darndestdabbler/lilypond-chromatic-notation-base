\version "2.24.2"

%% The chords of tests/heads-that-touch.ly with cnb:collision-semitones
%% unset: every head stands where engine 1.13.0 puts it, by LilyPond's
%% whole staff positions and cnb:collision-threshold's default 2.

%% Rendered as before the engine's score defaults, so the baseline holds.
#(define cnb:score-defaults #f)
\include "ChromaticNotationBase.ly"

%% cnb:collision-semitones stays #f.

\include "tests/heads-that-touch-music.ily"

%% After \touchChords, two voices a semitone, a whole tone, a minor and a
%% major third apart, on a staff of 2.
\touch {
  \time 10/4
  \touchChords
  \touchStaff 2 touch-head solid ##f
  \touchVoices { f'4 fis' g' gis' } { e'4 e' e' e' } |
}
