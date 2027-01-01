%% The notation and music of the stem-clipped specs (session 54).
%%
%% Included after the engine by tests/stem-clipped.ly (true hollows) and
%% tests/stem-clipped-false-hollow.ly; the two render the same notes.
%%
%% 4 semitones per staff space, lines -4 -2 2 4 (the 4-8 staff of
%% Oval-4-48), repeat on at an overlap of 1/3, each repeated minim's stem
%% on one of its heads. An ellipse 1.6 wide and 1 high, solid on even
%% semitones and hollow on odd. Its stems attach at the middle of the
%% head, '(0 . 0), so each stem runs through its head and, on a hollow
%% one, through the hole; on F#, G and G# they attach at the side, the
%% right edge up and the left edge down. B is a larger ellipse, 2 wide and
%% 1.25 high, its size in its own path.
%%
%% The key is A major, so the key signature's display has hollow heads.
%%
%% Measure 1: middle stems, a solid and a hollow crotchet up, then down.
%% Measure 2: side stems, a solid and a hollow crotchet up, then down.
%% Measure 3: a chord of four heads, two of them hollow, its stem up from
%%            the lowest and behind the other three; a beamed run of four
%%            eighths, stems down.
%% Measure 4: repeated minims, a hollow one up and a solid one down.
%% Measure 5: the larger B, up and down, then two heads magnified.

#(set! cnb:semitones-per-staff-space 4)
#(set! cnb:staff-line-positions '(-4 -2 2 4))
#(set! cnb:multinote-overlap 1/3)
#(set! cnb:multinote-stem-on-head #t)

#(cnb:register-path! 'clip-ellipse '(
    (moveto -0.8 0)
    (curveto -0.8 0.2761 -0.4418 0.5 0 0.5)
    (curveto 0.4418 0.5 0.8 0.2761 0.8 0)
    (curveto 0.8 -0.2761 0.4418 -0.5 0 -0.5)
    (curveto -0.4418 -0.5 -0.8 -0.2761 -0.8 0)
    (closepath)))

#(cnb:register-hollow! 'clip-ellipse-hole '(
    (moveto -0.55 0)
    (curveto -0.55 0.1657 -0.3038 0.3 0 0.3)
    (curveto 0.3038 0.3 0.55 0.1657 0.55 0)
    (curveto 0.55 -0.1657 0.3038 -0.3 0 -0.3)
    (curveto -0.3038 -0.3 -0.55 -0.1657 -0.55 0)
    (closepath)))

#(cnb:register-path! 'clip-ellipse-large '(
    (moveto -1 0)
    (curveto -1 0.3452 -0.5523 0.625 0 0.625)
    (curveto 0.5523 0.625 1 0.3452 1 0)
    (curveto 1 -0.3452 0.5523 -0.625 0 -0.625)
    (curveto -0.5523 -0.625 -1 -0.3452 -1 0)
    (closepath)))

#(cnb:register-hollow! 'clip-ellipse-large-hole '(
    (moveto -0.7 0)
    (curveto -0.7 0.2071 -0.3866 0.375 0 0.375)
    (curveto 0.3866 0.375 0.7 0.2071 0.7 0)
    (curveto 0.7 -0.2071 0.3866 -0.375 0 -0.375)
    (curveto -0.3866 -0.375 -0.7 -0.2071 -0.7 0)
    (closepath)))

#(cnb:register-attachment! 'clip-middle
   '((crotchet-up . (0 . 0)) (crotchet-down . (0 . 0))))

#(cnb:register-attachment! 'clip-side
   '((crotchet-up . (1 . 0)) (crotchet-down . (-1 . 0))))

#(set! cnb:get-notehead-config
   (lambda (semitone duration key)
     (let* ((pc     (modulo semitone 12))
            (large  (= pc 11)))
       `((shape        . ,(if large 'clip-ellipse-large 'clip-ellipse))
         (color        . ,cnb:black)
         (hollow       . ,(and (odd? pc)
                               (if large 'clip-ellipse-large-hole 'clip-ellipse-hole)))
         (attachment   . ,(if (memv pc '(6 7 8)) 'clip-side 'clip-middle))
         (off-key-mark . #f)
         (repeat       . #t)))))

\include "cnb/test-ids.ly"

{
  \key a \major
  \time 4/4
  \stemUp   c''4 cis''4 \stemDown c''4 cis''4 |
  \stemUp   fis''4 g''4 \stemDown fis''4 g''4 |
  \stemUp   <c'' f'' a'' d'''>4 \stemDown c''8[ cis'' d'' dis''] r4 |
  \stemUp   cis''2 \stemDown c''2 |
  \stemUp   b'4 \stemDown b'4 \magnifyMusic 0.63 { \stemUp cis''4 \stemDown c''4 } |
}
