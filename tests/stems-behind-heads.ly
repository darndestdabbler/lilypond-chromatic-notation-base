\version "2.24.2"

%% Stems behind the noteheads, true hollows (session 50).
%%
%% cnb:stems-behind-heads #t: Stem.layer is 997 (cnb:stem-layer,
%% cnb/stems.ly), under NoteHead 999, so each stem comes before its head
%% in the SVG's drawing order. The notes are tests/stems-behind-heads-music.ily;
%% tests/stems-behind-heads-off.ly renders them with the setting #f.

%% Rendered as before the engine's score defaults, so the baseline holds.
#(define cnb:score-defaults #f)
\include "ChromaticNotationBase.ly"

#(set! cnb:stems-behind-heads #t)

\include "tests/stems-behind-heads-music.ily"
