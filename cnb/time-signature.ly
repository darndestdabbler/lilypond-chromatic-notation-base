%% ============================================================================
%%
%%  CNB MODULE: time-signature.ly
%%  The time signature's size and placement
%%
%%  WHAT THIS FILE DOES:
%%    Scales and moves LilyPond's own time signature by the settings
%%    cnb:time-signature-size-semitones and
%%    cnb:time-signature-centre-semitones (cnb/config.ly), through
%%    TimeSignature.stencil (cnb/layout.ly). With both #f the signature is
%%    LilyPond's own, untouched.
%%
%%  DEPENDENCIES: config.ly; continued-lines.ly's setting check, called
%%  only at engraving time
%%
%%  UNITS:
%%    The settings are in semitones, converted to staff-spaces through
%%    cnb:semitones-per-staff-space, then to the stencil's units through
%%    the staff's own staff-space (ly:staff-symbol-staff-space), the
%%    factor \magnifyStaff and cnb:default-magnify set.
%%
%%    The size is the height of a two-digit signature: the scale is the
%%    target height over the height of the grob's own fraction drawn as
%%    LilyPond's numbered signature (\compound-meter) at the grob's font
%%    size, so a single-digit signature and a C or cut-C sign take the
%%    scale their two-digit signature would. Measured on each fraction,
%%    because LilyPond's digits differ slightly in height.
%%
%% ============================================================================


%% ---------------------------------------------------------------------------
%%  SETTING READERS
%% ---------------------------------------------------------------------------

%% cnb:time-signature-size-semitones: #f or a positive number; another
%% value warns once and reads as #f (cnb:continued-line-checked,
%% cnb/continued-lines.ly).
#(define (cnb:time-signature-size-setting)
   (cnb:continued-line-checked
     'cnb:time-signature-size-semitones cnb:time-signature-size-semitones
     cnb:positive-or-false? "#f or a positive number" #f))

%% cnb:time-signature-centre-semitones: #f or a number; another value
%% warns once and reads as #f.
#(define (cnb:time-signature-centre-setting)
   (cnb:continued-line-checked
     'cnb:time-signature-centre-semitones cnb:time-signature-centre-semitones
     (lambda (value) (or (not value) (real? value)))
     "#f or a number" #f))


%% ---------------------------------------------------------------------------
%%  TARGETS, in the stencil's units, for a staff-space STAFF-SPACE
%% ---------------------------------------------------------------------------

%% The two-digit signature's height, or #f when the size is unset.
#(define (cnb:time-signature-target-height staff-space)
   (let ((size (cnb:time-signature-size-setting)))
     (and size
          (* staff-space (/ size cnb:semitones-per-staff-space)))))

%% The signature's centre above the staff's middle, or #f when the centre
%% is unset.
#(define (cnb:time-signature-target-centre staff-space)
   (let ((centre (cnb:time-signature-centre-setting)))
     (and centre
          (* staff-space (/ centre cnb:semitones-per-staff-space)))))


%% ---------------------------------------------------------------------------
%%  THE STENCIL
%% ---------------------------------------------------------------------------

%% LilyPond's own printer, as the grob's default description holds it.
#(define cnb:lilypond-time-signature-print
   (assoc-get 'stencil (assoc-get 'TimeSignature all-grob-descriptions)))

%% The signature's fraction: 'time-signature on LilyPond 2.26, where
%% 'fraction is deprecated, 'fraction on 2.24.
#(define (cnb:time-signature-fraction grob)
   (if (ly:version? >= '(2 25 0))
       (ly:grob-property grob 'time-signature '(4 . 4))
       (ly:grob-property grob 'fraction '(4 . 4))))

%% TimeSignature.stencil: LilyPond's own, scaled about its origin to the
%% target height and moved to the target centre, each when set.
#(define (cnb:time-signature-stencil grob)
   (let* ((stencil (cnb:lilypond-time-signature-print grob))
          (staff-space (ly:staff-symbol-staff-space grob))
          (height (cnb:time-signature-target-height staff-space))
          (centre (cnb:time-signature-target-centre staff-space)))
     (if (or (not (ly:stencil? stencil))
             (ly:stencil-empty? stencil)
             (not (or height centre)))
         stencil
         (let* ((reference (grob-interpret-markup
                             grob (make-compound-meter-markup
                                    (cnb:time-signature-fraction grob))))
                (scale (if height
                           (/ height
                              (interval-length
                                (ly:stencil-extent reference Y)))
                           1))
                (scaled (if height
                            (ly:stencil-scale stencil scale scale)
                            stencil)))
           (if centre
               (ly:stencil-translate-axis
                 scaled
                 (- centre (interval-center (ly:stencil-extent scaled Y)))
                 Y)
               scaled)))))
