\version "2.24.2"
\include "examples/notations/kite-4-369.ly"
% automatically converted by musicxml2ly from au-clair-de-la-lune.musicxml
\pointAndClickOff

\header {
    title =  "Au clair de la lune"
    composer =  Traditional
    }

PartPOneVoiceOne =  \relative c'' {
    \clef "treble" \numericTimeSignature\time 4/4 \key c \major | % 1
    c4 c4 c4 d4 | % 2
    e2 d2 | % 3
    c4 e4 d4 d4 | % 4
    c1 | % 5
    c4 c4 c4 d4 | % 6
    e2 d2 | % 7
    c4 e4 d4 d4 | % 8
    c1 }


% The score definition
\score {
    <<
        
        \new Staff
        <<
            \set Staff.instrumentName = "Melody"
            
            \context Staff << 
                \mergeDifferentlyDottedOn\mergeDifferentlyHeadedOn
                \context Voice = "PartPOneVoiceOne" {  \PartPOneVoiceOne }
                >>
            >>
        
        >>
    \layout {}
    % To create MIDI output, uncomment the following line:
    %  \midi {\tempo 4 = 100 }
    }

