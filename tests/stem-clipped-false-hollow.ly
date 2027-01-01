\version "2.24.2"

%% Stems clipped to their heads, false hollows on a tinted page (session 54).
%%
%% tests/stem-clipped-music.ily with cnb:false-hollow #t and
%% cnb:false-hollow-color "#f4ecd8": each stem is drawn behind its heads
%% and only outside their outlines, so none of it shows under an overlay,
%% and each overlay -- on a notehead and on the key signature's heads --
%% is filled with the page's colour, not white.

%% Rendered as before the engine's score defaults, so the baseline holds.
#(define cnb:score-defaults #f)
\include "ChromaticNotationBase.ly"

#(set! cnb:false-hollow #t)
#(set! cnb:false-hollow-color "#f4ecd8")

\include "tests/stem-clipped-music.ily"
