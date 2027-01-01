\version "2.24.2"

%% The time signature's size and placement (session 51): the size alone.
%%
%% Oval-3-48, the 4-8 staff, at the score defaults (cnb:default-magnify
%% 7/4), a size of 10 semitones (2.5 staff-spaces), the centre LilyPond's
%% own. The music is tests/time-signature-size-placement-music.ily.

\include "examples/notations/oval-3-48.ly"

#(set! cnb:time-signature-size-semitones 10)

\include "tests/time-signature-size-placement-music.ily"
