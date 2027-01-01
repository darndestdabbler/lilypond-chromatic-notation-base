\version "2.24.2"

%% The stem's place, cnb:stem-place 'middle (session 53).
%%
%% With cnb:stem-place 'middle the ellipse takes its record's other set,
%% the middle one, its minims reading its crotchet points; the diamond,
%% whose record has no place, keeps its own points.
%% The notes are tests/stem-place-music.ily, rendered with the setting
%% unset, 'middle and 'side by tests/stem-place.ly, -middle.ly and -side.ly.

%% Rendered as before the engine's score defaults, so the baseline holds.
#(define cnb:score-defaults #f)
\include "ChromaticNotationBase.ly"

#(set! cnb:stem-place 'middle)

\include "tests/stem-place-music.ily"
