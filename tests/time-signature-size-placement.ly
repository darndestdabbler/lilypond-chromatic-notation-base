\version "2.24.2"

%% The time signature's size and placement (session 51): both set.
%%
%% Oval-3-48, the 4-8 staff (4 semitones per staff-space), at the score
%% defaults (cnb:default-magnify 7/4). A size of 10 semitones, 2.5
%% staff-spaces, under LilyPond's own 4; a centre 3 semitones, 0.75
%% staff-spaces, below the staff's middle. The music is
%% tests/time-signature-size-placement-music.ily.

\include "examples/notations/oval-3-48.ly"

#(set! cnb:time-signature-size-semitones 10)
#(set! cnb:time-signature-centre-semitones -3)

\include "tests/time-signature-size-placement-music.ily"
