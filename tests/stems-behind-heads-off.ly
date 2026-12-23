\version "2.24.2"

%% Stems behind the noteheads, true hollows, the setting #f (session 50).
%%
%% tests/stems-behind-heads-music.ily with cnb:stems-behind-heads #f.
%% Until 1.13.0 each stem came after its head; the setting is now retired
%% and no longer read, so each stem comes before its head in the SVG's
%% drawing order, at the same place, length and thickness as in
%% tests/stems-behind-heads.ly.

%% Rendered as before the engine's score defaults, so the baseline holds.
#(define cnb:score-defaults #f)
\include "ChromaticNotationBase.ly"

#(set! cnb:stems-behind-heads #f)

\include "tests/stems-behind-heads-music.ily"
