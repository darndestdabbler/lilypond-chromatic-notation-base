\version "2.24.2"

%% The stem's place, cnb:stem-place unset (session 53).
%%
%% With cnb:stem-place unset each head takes its record's own points:
%% the ellipse its side set, the diamond its single set.
%% The notes are tests/stem-place-music.ily, rendered with the setting
%% unset, 'middle and 'side by tests/stem-place.ly, -middle.ly and -side.ly.

%% Rendered as before the engine's score defaults, so the baseline holds.
#(define cnb:score-defaults #f)
\include "ChromaticNotationBase.ly"

\include "tests/stem-place-music.ily"
