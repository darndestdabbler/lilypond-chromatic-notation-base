\version "2.24.2"

%% Stems over the noteheads, true hollows (session 50).
%%
%% tests/stems-behind-heads-music.ily with cnb:stems-behind-heads #f, the
%% default: each stem comes after its head in the SVG's drawing order, at
%% the same place, length and thickness as in tests/stems-behind-heads.ly.

%% Rendered as before the engine's score defaults, so the baseline holds.
#(define cnb:score-defaults #f)
\include "ChromaticNotationBase.ly"

#(set! cnb:stems-behind-heads #f)

\include "tests/stems-behind-heads-music.ily"
