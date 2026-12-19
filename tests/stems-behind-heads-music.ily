%% The notation and music of the stems-behind-heads specs (session 50).
%%
%% Included after the engine by tests/stems-behind-heads.ly,
%% -false-hollow.ly, -off.ly and -off-false-hollow.ly, which set
%% cnb:stems-behind-heads and cnb:false-hollow; the four render the same
%% notes, so their stems can be compared.
%%
%% 4 semitones per staff space, lines -4 -2 2 4 (the 4-8 staff of
%% Oval-4-48), repeat on at an overlap of 1/3, each repeated minim's stem
%% on one of its heads. One tilted oval head, solid on even semitones and
%% hollow on odd, its stems anchored at its edges (the right edge up, the
%% left edge down), as the setting is meant for.
%%
%% Measure 1: stems up, a solid and a hollow crotchet, a solid minim.
%% Measure 2: a hollow minim up, a solid minim down.
%% Measure 3: stems down, a solid and a hollow crotchet, a hollow minim.
%% Measure 4: a chord, a hollow chord, a beamed run of four eighths.

#(set! cnb:semitones-per-staff-space 4)
#(set! cnb:staff-line-positions '(-4 -2 2 4))
#(set! cnb:multinote-overlap 1/3)
#(set! cnb:multinote-stem-on-head #t)

#(cnb:register-path! 'tilted-oval '(
    (moveto -0.3429 0.3429)
    (curveto -0.0273 0.6586 0.3822 0.761 0.5716 0.5716)
    (curveto 0.761 0.3822 0.6586 -0.0273 0.3429 -0.3429)
    (curveto 0.0273 -0.6586 -0.3822 -0.761 -0.5716 -0.5716)
    (curveto -0.761 -0.3822 -0.6586 0.0273 -0.3429 0.3429)
    (closepath)))

#(cnb:register-hollow! 'tilted-oval-hole '(
    (moveto -0.1715 0.1715)
    (curveto 0.1126 0.4556 0.4197 0.6091 0.5144 0.5144)
    (curveto 0.6091 0.4197 0.4556 0.1126 0.1715 -0.1715)
    (curveto -0.1126 -0.4556 -0.4197 -0.6091 -0.5144 -0.5144)
    (curveto -0.6091 -0.4197 -0.4556 -0.1126 -0.1715 0.1715)
    (closepath)))

#(cnb:register-attachment! 'edge
   '((crotchet-up . (1 . 0.2)) (crotchet-down . (-1 . -0.2))
     (minim-up . (1 . 0.2)) (minim-down . (-1 . -0.2))))

#(set! cnb:get-notehead-config
   (lambda (semitone duration key)
     `((shape        . tilted-oval)
       (color        . ,cnb:black)
       (hollow       . ,(if (odd? semitone) 'tilted-oval-hole #f))
       (attachment   . edge)
       (off-key-mark . #f)
       (repeat       . #t))))

\include "cnb/test-ids.ly"

{
  \time 4/4
  \stemUp   c''4 cis''4 c''2 |
  \stemUp   cis''2 \stemDown c''2 |
  \stemDown c''4 cis''4 cis''2 |
  \stemNeutral <c'' e''>4 <cis'' f''>4 c''8[ cis'' d'' dis''] |
}
