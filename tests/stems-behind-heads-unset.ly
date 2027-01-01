\version "2.24.2"

%% Stems behind the noteheads, true hollows, the retired setting unset
%% (session 54).
%%
%% tests/stems-behind-heads-music.ily with cnb:stems-behind-heads left
%% unset: every stem comes before its head in the SVG's drawing order, at
%% the same place, length and thickness as in tests/stems-behind-heads.ly
%% (#t) and tests/stems-behind-heads-off.ly (#f), since 1.13.0 reads the
%% setting nowhere.

%% Rendered as before the engine's score defaults, so the baseline holds.
#(define cnb:score-defaults #f)
\include "ChromaticNotationBase.ly"

\include "tests/stems-behind-heads-music.ily"
