\version "2.24.2"

%% The time signature's size and placement (session 51): the centre alone.
%%
%% Oval-3-48, the 4-8 staff, at the score defaults (cnb:default-magnify
%% 7/4), a centre 3 semitones (0.75 staff-spaces) below the staff's
%% middle, the size LilyPond's own. The music is
%% tests/time-signature-size-placement-music.ily.

\include "examples/notations/oval-3-48.ly"

#(set! cnb:time-signature-centre-semitones -3)

\include "tests/time-signature-size-placement-music.ily"
