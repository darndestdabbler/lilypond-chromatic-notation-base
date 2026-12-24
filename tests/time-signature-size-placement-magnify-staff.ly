\version "2.24.2"

%% The time signature's size and placement (session 51): both set, under
%% \magnifyStaff.
%%
%% Oval-3-48, the 4-8 staff, the score defaults off and every staff
%% magnified by \magnifyStaff #3/2: a size of 10 semitones (2.5
%% staff-spaces), a centre 3 semitones (0.75 staff-spaces) below the
%% staff's middle. The music is
%% tests/time-signature-size-placement-music.ily.

#(define cnb:score-defaults #f)
\include "examples/notations/oval-3-48.ly"

#(set! cnb:time-signature-size-semitones 10)
#(set! cnb:time-signature-centre-semitones -3)

\layout {
  \context {
    \Staff
    \magnifyStaff #3/2
  }
}

\include "tests/time-signature-size-placement-music.ily"
