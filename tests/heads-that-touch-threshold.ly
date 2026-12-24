\version "2.24.2"

%% The chord of tests/heads-that-touch.ly with cnb:collision-threshold set
%% to 1 after the engine is included: since 1.14.0 it takes effect, and
%% heads two staff positions apart share a column.

%% Rendered as before the engine's score defaults, so the baseline holds.
#(define cnb:score-defaults #f)
\include "ChromaticNotationBase.ly"

#(set! cnb:collision-threshold 1)

\include "tests/heads-that-touch-music.ily"

\touch { \time 1/4 \touchStaff 2 touch-head solid ##f \stemUp \touchChord | }
