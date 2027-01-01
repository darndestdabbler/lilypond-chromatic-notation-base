\version "2.24.2"
\include "examples/notations/oval-3-3579.ly"

\header {
  title = "Twinkle, Twinkle, Little Star"
  subtitle = "Oval-3-3579 notation"
  composer = "Traditional"
}

\score {
  \relative c'' {
    \clef treble
    \key g \major
    \time 2/4
    g4 g | d' d | e e | d2 |
    c4 c | b b | a a | g2 |
    d'4 d | c c | b b | a2 |
    d4 d | c c | b b | a2 |
    g4 g | d' d | e e | d2 |
    c4 c | b b | a a | g2 |
    \bar "|."
  }
}
