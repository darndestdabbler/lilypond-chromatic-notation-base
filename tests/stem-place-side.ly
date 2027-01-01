\version "2.24.2"

%% The stem's place, cnb:stem-place 'side (session 53).
%%
%% With cnb:stem-place 'side the ellipse takes its record's own set, the
%% side one, as unset; the diamond keeps its own points.
%% The notes are tests/stem-place-music.ily, rendered with the setting
%% unset, 'middle and 'side by tests/stem-place.ly, -middle.ly and -side.ly.

%% Rendered as before the engine's score defaults, so the baseline holds.
#(define cnb:score-defaults #f)
\include "ChromaticNotationBase.ly"

#(set! cnb:stem-place 'side)

\include "tests/stem-place-music.ily"
