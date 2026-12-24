%% Ludwig van Beethoven, Bagatelle in A minor, WoO 59 ("Für Elise"):
%% the upbeat and bars 1-8, ending with the first-time bar.
%% Source: Beethovens Werke, Serie 25, No. 297 (Leipzig: Breitkopf &
%% Härtel, 1888), public domain, as on IMSLP. Transcribed for this
%% repository; the pedal marks are left out. Music only: the notation,
%% the staff size and the page come from the score that instantiates it.

furElise = \new PianoStaff <<
  \new Staff \relative {
    \clef treble
    \key a \minor
    \time 3/8
    \tempo "Poco moto"
    \partial 8 e''16\pp dis |
    e16 dis e b d c | a8 r16 c, e a | b8 r16 e, gis b |
    c8 r16 e, e' dis | e16 dis e b d c | a8 r16 c, e a |
    b8 r16 d, c' b | a4
    \bar "|."
  }
  \new Staff \relative {
    \clef bass
    \key a \minor
    \time 3/8
    \partial 8 r8 |
    R4. | a,16 e' a r r8 | e,16 e' gis r r8 |
    a,16 e' a r r8 | R4. | a,16 e' a r r8 |
    e,16 e' gis r r8 | a,16 e' a r
    \bar "|."
  }
>>
