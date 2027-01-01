\version "2.24.2"

%% Stems behind the noteheads, false hollows (session 50).
%%
%% cnb:stems-behind-heads #t and cnb:false-hollow #t: each stem comes
%% before its head, and so before the head's white overlay, in the SVG's
%% drawing order -- since 1.13.0 whatever the setting, which is retired
%% and no longer read. The notes are tests/stems-behind-heads-music.ily;
%% tests/stems-behind-heads-off-false-hollow.ly renders them with the
%% setting #f.

%% Rendered as before the engine's score defaults, so the baseline holds.
#(define cnb:score-defaults #f)
\include "ChromaticNotationBase.ly"

#(set! cnb:stems-behind-heads #t)
#(set! cnb:false-hollow #t)

\include "tests/stems-behind-heads-music.ily"
