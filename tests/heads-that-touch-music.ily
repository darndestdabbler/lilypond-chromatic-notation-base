%% The notation and music of the heads-that-touch specs (session 56).
%%
%% Included after the engine by tests/heads-that-touch.ly
%% (cnb:collision-semitones 3), -whole-tone (2), -major-third (4), -unset
%% and -threshold, which set what they test and give \touch their music.
%%
%% \touchStaff switches the semitones per staff space, the heads' shape
%% and fill and the pitch axis at a barline, so one score holds them all;
%% the staff's own lines never change. Heads are diamonds 1.6 staff spaces
%% wide, each pitch class in a colour of its own, so the key signature's
%% drawing order can be read from it.

%% One staff space high, 3 semitones on a staff of 3; 'touch-tall is 4
%% semitones high there.
#(cnb:register-path! 'touch-head
   '((moveto -0.8 0) (lineto 0 0.5) (lineto 0.8 0) (lineto 0 -0.5) (closepath)))
#(cnb:register-path! 'touch-tall
   '((moveto -0.8 0) (lineto 0 0.667) (lineto 0.8 0) (lineto 0 -0.667) (closepath)))
#(cnb:register-hollow! 'touch-hole
   '((moveto -0.4 0) (lineto 0 0.25) (lineto 0.4 0) (lineto 0 -0.25) (closepath)))
#(cnb:register-attachment! 'touch-side
   '((crotchet-up . (1 . 0)) (crotchet-down . (-1 . 0))))

#(define touch:shape 'touch-head)
#(define touch:hollow #f)

#(set! cnb:multinote-overlap 1/3)
#(set! cnb:multinote-stem-on-head #t)

#(set! cnb:get-notehead-config
   (lambda (semitone duration key)
     (let ((pc (modulo semitone 12)))
       `((shape        . ,touch:shape)
         (color        . ,(format #f "#~2,'0x~2,'0x80" (* 20 pc) (- 240 (* 20 pc))))
         (hollow       . ,touch:hollow)
         (attachment   . touch-side)
         (off-key-mark . #f)
         (repeat       . #t)))))

touchStaff =
#(define-music-function (semitones shape fill axis) (number? symbol? symbol? boolean?)
   #{
     \applyContext
       #(lambda (context)
          (set! cnb:semitones-per-staff-space semitones)
          (set! touch:shape shape)
          (set! touch:hollow (if (eq? fill 'solid) #f 'touch-hole))
          (set! cnb:false-hollow (eq? fill 'false))
          ;; The axis gives each pair of semitones, C and C sharp up, one
          ;; axis unit.
          (set! cnb:get-pitch-staff-position
                (and axis
                     (lambda (semi) (* 2/3 (- (floor (/ semi 2)) 6)))))
          ;; Build the heads again.
          (set! cnb:last-key-alterations 'uninitialized))
   #})

%% From the bottom this chord's heads are 1, 4, 3, 4 and 2 semitones
%% apart: the major thirds between them start each close pair afresh, so
%% every interval decides for itself.
touchChord = <c' cis' f' gis' c'' d''>4

%% The chord on staffs of 2, 3 and 4, on each with its stem up, then down:
%% six crotchets.
touchChords = {
  \touchStaff 2 touch-head solid ##f \stemUp \touchChord \stemDown \touchChord
  \touchStaff 3 touch-head solid ##f \stemUp \touchChord \stemDown \touchChord
  \touchStaff 4 touch-head solid ##f \stemUp \touchChord \stemDown \touchChord
}

touchVoices =
#(define-music-function (upper lower) (ly:music? ly:music?)
   #{ << { \voiceOne $upper } \new Voice = "2" { \voiceTwo $lower } >> \oneVoice #})

touch =
#(define-scheme-function (music) (ly:music?)
   #{
     \score {
       \new Staff \with { \omit TimeSignature } \new Voice = "0" {
         \key c \major $music
       }
     }
   #})

\include "cnb/test-ids.ly"
