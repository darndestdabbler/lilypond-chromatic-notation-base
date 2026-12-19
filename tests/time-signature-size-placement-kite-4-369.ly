\version "2.24.2"

%% The time signature's size and placement (session 51): both set, on the
%% 3-6-9 staff.
%%
%% Kite 4-369 (3 semitones per staff-space) at the score defaults
%% (cnb:default-magnify 7/4): a size of 10 semitones is 10/3
%% staff-spaces, a centre 3 semitones below the middle is 1 staff-space.
%% The music is tests/time-signature-size-placement-music.ily.

\include "examples/notations/kite-4-369.ly"

#(set! cnb:time-signature-size-semitones 10)
#(set! cnb:time-signature-centre-semitones -3)

\include "tests/time-signature-size-placement-music.ily"
