\version "2.24.2"

%% Stems clipped to their heads, true hollows (session 54).
%%
%% tests/stem-clipped-music.ily: each stem is drawn behind its heads and
%% only outside the outline of every head on it (cnb:clipped-stem-stencil,
%% cnb/stems.ly), so none of it shows inside a hollow;
%% tests/stem-clipped-false-hollow.ly renders the same notes with false
%% hollows.

%% Rendered as before the engine's score defaults, so the baseline holds.
#(define cnb:score-defaults #f)
\include "ChromaticNotationBase.ly"

\include "tests/stem-clipped-music.ily"
