%% Franz Liszt, Hungarian Rhapsody No. 2 (S.244/2, 1851), bars 345-348.
%% Source: the operator's engraving of the excerpt
%% (HungarianRhapsody2Excerpt.ly), here as music only: the notation, the
%% staff size and the page come from the score that instantiates it.

hungarianRhapsody = \new PianoStaff <<
  \new Staff \relative c {
    \set Staff.printKeyCancellation = ##f
    \set Score.currentBarNumber = #345
    \clef treble
    \time 2/4
    \key fis \major
    \ottava #1
    <cis'' eis cis'>8-. ^([ <d fis d'>8-. <dis fisis dis'>8-. <e gis e'>8-. ]
    <f a f'>8-.[ <e gis e'>8-. <dis! fisis dis'!>8-. <d fis d'>8-. ])
    <dis! fisis dis'!>8-.^([ <e gis e'>8-. <eis gisis eis'>8-. <fis ais! fis'>8-. ]
    <g b g'>8-. ^[ <fis ais fis'>8-. <eis gisis eis'>8-. <e gis e'>8-. ])
  }
  \new Dynamics {
    s2\f\< s\! \> s\! \< s\! \> s\!
  }
  \new Staff \relative c {
    \set Staff.printKeyCancellation = ##f
    \clef bass
    \time 2/4
    \key fis \major
    <cis cis'>8-.[ <bis bis'>8-. <b b'>8-. <ais! ais'!>8-.]
    <a a'>8-.[ <ais ais'>8-. <b! b'!>8-. <bis bis'>8-.]
    <b! b'!>8-.[ <ais! ais'!>8-. <gisis gisis'>8-. <gis gis'>8-.]
    <g g'>8-.[ <gis gis'>8-. <a a'>8-. <ais ais'>8-.]
  }
>>
