\version "2.24.2"

%% Stems over the noteheads, false hollows (session 50).
%%
%% tests/stems-behind-heads-music.ily with cnb:stems-behind-heads #f, the
%% default, and cnb:false-hollow #t: each stem comes after its head and its
%% white overlay in the SVG's drawing order, at the same place, length and
%% thickness as in tests/stems-behind-heads-false-hollow.ly.

%% Rendered as before the engine's score defaults, so the baseline holds.
#(define cnb:score-defaults #f)
\include "ChromaticNotationBase.ly"

#(set! cnb:stems-behind-heads #f)
#(set! cnb:false-hollow #t)

\include "tests/stems-behind-heads-music.ily"
