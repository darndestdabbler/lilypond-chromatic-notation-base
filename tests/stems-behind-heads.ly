\version "2.24.2"

%% Stems behind the noteheads, true hollows (session 50).
%%
%% cnb:stems-behind-heads #t. The setting is retired in 1.13.0 and no
%% longer read: Stem.layer is 997 in every score (cnb/layout.ly), under
%% NoteHead 999, so each stem comes before its head in the SVG's drawing
%% order whatever it is set to. The notes are
%% tests/stems-behind-heads-music.ily; tests/stems-behind-heads-off.ly
%% renders them with the setting #f, tests/stems-behind-heads-unset.ly
%% with it unset.

%% Rendered as before the engine's score defaults, so the baseline holds.
#(define cnb:score-defaults #f)
\include "ChromaticNotationBase.ly"

#(set! cnb:stems-behind-heads #t)

\include "tests/stems-behind-heads-music.ily"
