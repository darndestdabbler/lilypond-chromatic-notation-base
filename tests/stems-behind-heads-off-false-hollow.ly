\version "2.24.2"

%% Stems behind the noteheads, false hollows, the setting #f (session 50).
%%
%% tests/stems-behind-heads-music.ily with cnb:stems-behind-heads #f and
%% cnb:false-hollow #t. Until 1.13.0 each stem came after its head; the
%% setting is now retired and no longer read, so each stem comes before
%% its head and its white overlay in the SVG's drawing order, at the same
%% place, length and thickness as in tests/stems-behind-heads-false-hollow.ly.

%% Rendered as before the engine's score defaults, so the baseline holds.
#(define cnb:score-defaults #f)
\include "ChromaticNotationBase.ly"

#(set! cnb:stems-behind-heads #f)
#(set! cnb:false-hollow #t)

\include "tests/stems-behind-heads-music.ily"
