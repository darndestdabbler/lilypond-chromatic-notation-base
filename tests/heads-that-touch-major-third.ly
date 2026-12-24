\version "2.24.2"

%% The chords of tests/heads-that-touch.ly with cnb:collision-semitones 4:
%% a minor third parts too.

%% Rendered as before the engine's score defaults, so the baseline holds.
#(define cnb:score-defaults #f)
\include "ChromaticNotationBase.ly"

#(set! cnb:collision-semitones 4)

\include "tests/heads-that-touch-music.ily"

\touch { \time 3/4 \touchChords | }
