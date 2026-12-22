%% The notation and music of the stem-place specs (session 53).
%%
%% Included after the engine by tests/stem-place.ly, -middle.ly and
%% -side.ly, which set cnb:stem-place; the three render the same notes, so
%% their stems can be compared.
%%
%% 4 semitones per staff space, lines -4 -2 2 4 (the 4-8 staff of
%% Oval-4-48), repeat on at an overlap of 1/3, each repeated minim's stem
%% on one of its heads.
%%
%% Two shapes:
%%   - an ellipse (pitch classes 0-5), solid as a crotchet and hollow as a
%%     minim, whose attachment record has place 'side, its points at the
%%     head's edges (the minims' 0.4 above or below the middle of the
%%     edge), and other, a 'middle set at the head's centre top and bottom
%%     with no minim points, so its minims read its crotchet points;
%%   - a solid diamond (pitch classes 6-11) whose record has a single set
%%     and no place, which no value of cnb:stem-place moves.
%%
%% Measure 1: stems up, two ellipse crotchets and an ellipse minim.
%% Measure 2: stems down, the same.
%% Measure 3: an ellipse chord, stem up, and a beamed run of four
%%            ellipse eighths, stems down.
%% Measure 4: the diamond, a crotchet up, a crotchet down, a minim up.

#(set! cnb:semitones-per-staff-space 4)
#(set! cnb:staff-line-positions '(-4 -2 2 4))
#(set! cnb:multinote-overlap 1/3)
#(set! cnb:multinote-stem-on-head #t)

%% An ellipse 1.6 wide and 1 high, its control points on its bounding box.
#(cnb:register-path! 'place-ellipse '(
    (moveto -0.8 0)
    (curveto -0.8 0.2761 -0.4418 0.5 0 0.5)
    (curveto 0.4418 0.5 0.8 0.2761 0.8 0)
    (curveto 0.8 -0.2761 0.4418 -0.5 0 -0.5)
    (curveto -0.4418 -0.5 -0.8 -0.2761 -0.8 0)
    (closepath)))

#(cnb:register-hollow! 'place-ellipse-hole '(
    (moveto -0.55 0)
    (curveto -0.55 0.1657 -0.3038 0.3 0 0.3)
    (curveto 0.3038 0.3 0.55 0.1657 0.55 0)
    (curveto 0.55 -0.1657 0.3038 -0.3 0 -0.3)
    (curveto -0.3038 -0.3 -0.55 -0.1657 -0.55 0)
    (closepath)))

#(cnb:register-path! 'place-diamond '(
    (moveto -0.6 0)
    (lineto 0 0.5)
    (lineto 0.6 0)
    (lineto 0 -0.5)
    (closepath)))

#(cnb:register-attachment! 'place-both
   '((place . side)
     (crotchet-up . (1 . 0)) (crotchet-down . (-1 . 0))
     (minim-up . (1 . 0.4)) (minim-down . (-1 . -0.4))
     (other . ((crotchet-up . (0 . 1)) (crotchet-down . (0 . -1))))))

#(cnb:register-attachment! 'place-single
   '((crotchet-up . (0.5 . 0.5)) (crotchet-down . (-0.5 . -0.5))
     (minim-up . (0.5 . 0.5)) (minim-down . (-0.5 . -0.5))))

#(set! cnb:get-notehead-config
   (lambda (semitone duration key)
     (if (< semitone 6)
         `((shape        . place-ellipse)
           (color        . ,cnb:black)
           (hollow       . ,(if (<= duration 2) 'place-ellipse-hole #f))
           (attachment   . place-both)
           (off-key-mark . #f)
           (repeat       . #t))
         `((shape        . place-diamond)
           (color        . ,cnb:black)
           (hollow       . #f)
           (attachment   . place-single)
           (off-key-mark . #f)
           (repeat       . #t)))))

\include "cnb/test-ids.ly"

{
  \time 4/4
  \stemUp   c''4 d''4 c''2 |
  \stemDown c''4 d''4 d''2 |
  \stemUp   <c'' e''>4 \stemDown c''8[ d'' e'' d''] r4 |
  \stemUp   fis''4 \stemDown g''4 \stemUp fis''2 |
}
