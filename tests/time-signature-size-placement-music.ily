%% The music of the time-signature size and placement specs (session 51).
%%
%% Included by tests/time-signature-size-placement.ly and its variants
%% after their notation, settings and magnification. Two staves of the
%% same music, on one line, a time signature in every bar (ts-{measure}):
%%
%%   1  2/4                      4  12/8
%%   2  3/4, a change mid-line   5  4/4, the common-time sign C
%%   3  6/8                      6  3/4 in the single-digit style
%%
%% The single-digit style is 'single-digit on LilyPond 2.24 and
%% 'single-number on 2.26, which renamed it.
%%
%% THE MEASUREMENT. The harvester bounds a glyph by its outline's control
%% points, not by its curves, so its bbox is not the signature's extent.
%% Each signature therefore records its stencil's own Y extent, as
%% LilyPond computed it, in data-y-bottom and data-y-top: in the SVG's
%% units (the paper's staff-space, as every harvest bbox is), upward from
%% the staff's middle (the grob's reference; its Y-offset is LilyPond's 0).
%% Beside it, LilyPond's own unscaled signature (ly:time-signature::print)
%% in data-own-bottom and data-own-top, and the height of the same fraction
%% drawn as a two-digit signature (\compound-meter) at the grob's font
%% size in data-two-digit-height: a sized signature's height is the size
%% times own height over two-digit height, the scale a C sign or a
%% single-digit signature takes. The second staff's signatures take the id ts-{measure}-2, so the spec
%% can address both staves.

\paper { page-breaking = #ly:one-line-breaking }

\include "cnb/test-ids.ly"

#(define (cnb-ts-record suffix)
   (lambda (grob)
     (let* ((attrs (ly:grob-property grob 'output-attributes '()))
            (id (assoc-get 'id attrs))
            (extent (ly:stencil-extent (ly:grob-property grob 'stencil) Y))
            (own (ly:stencil-extent (ly:time-signature::print grob) Y))
            (two-digit (ly:stencil-extent
                         (grob-interpret-markup grob
                           (make-compound-meter-markup
                             (cnb:time-signature-fraction grob)))
                         Y))
            (fmt (lambda (x) (format #f "~,6f" x))))
       (ly:grob-set-property! grob 'output-attributes
         (append
           (map (lambda (entry)
                  (if (and (eq? (car entry) 'id) id)
                      (cons 'id (string-append id suffix))
                      entry))
                attrs)
           (list (cons 'data-y-bottom (fmt (car extent)))
                 (cons 'data-y-top (fmt (cdr extent)))
                 (cons 'data-own-bottom (fmt (car own)))
                 (cons 'data-own-top (fmt (cdr own)))
                 (cons 'data-two-digit-height
                       (fmt (interval-length two-digit)))))))))

cnb-time-signature-music = {
  \time 2/4 c'4 e' |
  \time 3/4 c'4 e' g' |
  \time 6/8 c'4. e' |
  \time 12/8 c'4. e' g' c'' |
  \time 4/4 c'4 e' g' c'' |
  \once \override Staff.TimeSignature.style =
    #(if (ly:version? >= '(2 25 0)) 'single-number 'single-digit)
  \time 3/4 c'4 e' g' |
}

<<
  \new Staff \with {
    \override TimeSignature.after-line-breaking = #(cnb-ts-record "")
  } \cnb-time-signature-music
  \new Staff \with {
    \override TimeSignature.after-line-breaking = #(cnb-ts-record "-2")
  } \cnb-time-signature-music
>>
