%% ============================================================================
%%
%%  CNB MODULE: collisions.ly
%%  Which heads of a chord, or of two voices, share a column
%%
%%  WHAT THIS FILE DOES:
%%    A notation's heads are sized so that two its own interval apart just
%%    touch, and a chord of that interval should stack them in one column.
%%    LilyPond decides by whole staff positions, half staff spaces, which
%%    cannot tell heads that far apart from heads a semitone closer on
%%    every staff. With cnb:collision-semitones (cnb/config.ly) set, the
%%    decision is made here, from the heads' exact heights in semitones:
%%
%%      - On one stem, LilyPond parts no head (its threshold is
%%        cnb:one-column) and cnb:arrange-close-heads parts the close ones
%%        after it, as LilyPond parts a second and by the same distance.
%%      - Between an up-stem and a down-stem voice, the threshold LilyPond
%%        reads keeps them in one column when no two of their heads are
%%        close, and otherwise leaves them to its own arrangement.
%%      - Heads that share a column may overlap: the higher is drawn over
%%        the lower, as a notehead key signature draws its stack.
%%
%%    With the setting #f, LilyPond arranges the heads by
%%    cnb:collision-threshold and nothing here moves one.
%%
%%  DEPENDENCIES: config.ly; noteheads.ly records each head's cnb-height
%%  and registers cnb-heads-arranged;
%%  continued-lines.ly's setting check, called only at engraving time.
%%  Wired in by layout.ly.
%%
%% ============================================================================


%% A threshold at which LilyPond parts no heads.
#(define cnb:one-column -1000)

%% cnb:collision-semitones: #f or a positive number; another value warns
%% once and reads as #f (cnb:continued-line-checked, cnb/continued-lines.ly).
#(define (cnb:collision-semitones-setting)
   (cnb:continued-line-checked
     'cnb:collision-semitones cnb:collision-semitones
     cnb:positive-or-false? "#f or a positive number" #f))


%% ---------------------------------------------------------------------------
%%  THE COMPARISON (pure)
%% ---------------------------------------------------------------------------

%% Whether heights A and B are less than APART from each other. The margin
%% is for a pitch axis's heights, which may be inexact.
#(define (cnb:heights-close? a b apart)
   (< (abs (- a b)) (- apart 1e-6)))

%% For HEIGHTS, one stem's heads in order from the stem's start, whether
%% each is parted: when it is close to the one before it and that one is
%% not parted itself, as LilyPond alternates a cluster.
#(define (cnb:parted-heads heights apart)
   (let loop ((previous (car heights)) (parted #f) (rest (cdr heights))
              (out '(#f)))
     (if (null? rest)
         (reverse out)
         (let ((part (and (not parted)
                          (cnb:heights-close? previous (car rest) apart))))
           (loop (car rest) part (cdr rest) (cons part out))))))


%% ---------------------------------------------------------------------------
%%  THE GROBS
%% ---------------------------------------------------------------------------

#(define (cnb:grob-list grob property)
   (let ((array (ly:grob-object grob property)))
     (if (ly:grob-array? array) (ly:grob-array->list array) '())))

#(define (cnb:head-height head)
   (ly:grob-property head 'cnb-height 0))

%% The stems, those with heads, of the note columns in COLLISION.
#(define (cnb:collision-stems collision)
   (filter (lambda (stem)
             (and (ly:grob? stem) (pair? (cnb:grob-list stem 'note-heads))))
           (map (lambda (column) (ly:grob-object column 'stem))
                (cnb:grob-list collision 'elements))))

%% The two chords LilyPond compares in COLLISION, as (up-heads . down-heads):
%% in each direction, the column with the least horizontal-shift.
#(define (cnb:facing-heads collision)
   (define (heads dir)
     (let ((stems (stable-sort
                    (filter (lambda (stem)
                              (eqv? dir (ly:grob-property stem 'direction)))
                            (cnb:collision-stems collision))
                    (lambda (a b)
                      (< (cnb:horizontal-shift a) (cnb:horizontal-shift b))))))
       (if (null? stems) '() (cnb:grob-list (car stems) 'note-heads))))
   (cons (heads UP) (heads DOWN)))

#(define (cnb:horizontal-shift stem)
   (let ((shift (ly:grob-property (ly:grob-parent stem X) 'horizontal-shift)))
     (if (number? shift) shift 0)))

%% The pairs (up-head . down-head) of COLLISION's facing chords that are
%% closer than APART.
#(define (cnb:close-pairs collision apart)
   (let ((facing (cnb:facing-heads collision)))
     (append-map
       (lambda (up)
         (filter-map
           (lambda (down)
             (and (cnb:heights-close? (cnb:head-height up)
                                      (cnb:head-height down) apart)
                  (cons up down)))
           (cdr facing)))
       (car facing))))

%% The whole staff positions, as LilyPond rounds them, between two heads.
#(define (cnb:rounded-distance a b)
   (abs (- (round (ly:grob-staff-position a))
           (round (ly:grob-staff-position b)))))


%% ---------------------------------------------------------------------------
%%  THE THRESHOLDS (Stem and NoteCollision, cnb/layout.ly)
%%
%%  Read when the score is engraved, so a value set after the engine is
%%  included takes effect.
%% ---------------------------------------------------------------------------

#(define (cnb:stem-collision-threshold stem)
   (if (cnb:collision-semitones-setting)
       cnb:one-column
       cnb:collision-threshold))

%% With cnb:collision-semitones set: cnb:one-column when no two heads of
%% the facing chords are close, else the greatest whole-position distance
%% of a close pair, at which LilyPond parts them.
#(define (cnb:voice-collision-threshold collision)
   (let ((apart (cnb:collision-semitones-setting)))
     (if apart
         (let ((close (cnb:close-pairs collision apart)))
           (if (null? close)
               cnb:one-column
               (inexact->exact
                 (apply max (map (lambda (pair)
                                   (cnb:rounded-distance (car pair) (cdr pair)))
                                 close)))))
         cnb:collision-threshold)))


%% ---------------------------------------------------------------------------
%%  THE ARRANGEMENT (from Stem.before-line-breaking, cnb/layout.ly)
%%
%%  From that plain hook, never from positioning-done, for the reasons
%%  given at cnb:apply-note-x-offsets (cnb/noteheads.ly). The first head
%%  is never moved, so every stem keeps one at relative X = 0.
%% ---------------------------------------------------------------------------

%% How far LilyPond moves HEAD, parted from the head before it on STEM
%% (Stem::calc_positioning_done): the head's right edge less a share of
%% the stem's thickness, which depends on the duration and on whether the
%% two are at one height (FIRST-UNISON).
#(define (cnb:parting-distance stem head first-unison)
   (let ((log (ly:grob-property stem 'duration-log 2))
         (thickness (* (ly:grob-property stem 'thickness 1.3)
                       (ly:staff-symbol-line-thickness stem))))
     (- (cdr (ly:grob-extent head head X))
        (* thickness
           (cond ((< log 0) 0)
                 ((= log 0) 2)
                 (first-unison 1.1)
                 (else 0.5))))))

%% Part STEM's close heads. A score that overrides
%% Stem.note-collision-threshold keeps LilyPond's arrangement.
#(define (cnb:part-stem-heads stem apart)
   (if (eqv? (ly:grob-property stem 'note-collision-threshold) cnb:one-column)
       (let* ((dir (ly:grob-property stem 'direction))
              (upward (stable-sort (cnb:grob-list stem 'note-heads)
                                   (lambda (a b)
                                     (< (cnb:head-height a) (cnb:head-height b)))))
              (heads (if (eqv? dir DOWN) (reverse upward) upward))
              (heights (map cnb:head-height heads)))
         ;; LilyPond's own alignment of the heads first.
         (ly:grob-property stem 'positioning-done)
         (for-each
           (lambda (head parted index)
             (if parted
                 (ly:grob-translate-axis!
                   head
                   (* dir (cnb:parting-distance
                            stem head
                            (and (= index 1)
                                 (= (first heights) (second heights)))))
                   X)))
           heads (cnb:parted-heads heights apart) (iota (length heads))))))

%% Draw each of HEADS over those lower than it.
#(define (cnb:layer-heads heads)
   (for-each
     (lambda (head)
       (let ((lower (count (lambda (other)
                             (< (cnb:head-height other) (cnb:head-height head)))
                           heads)))
         (if (> lower 0)
             (ly:grob-set-property! head 'layer
                                    (+ (ly:grob-property head 'layer 0) lower)))))
     heads))

%% LilyPond merges two voices' heads whose positions round to the same
%% one. Two close heads of different heights are no unison: give the up
%% chord's heads a style of their own, and LilyPond parts them.
#(define (cnb:keep-unmerged collision apart)
   (for-each
     (lambda (pair)
       (if (and (not (= (cnb:head-height (car pair)) (cnb:head-height (cdr pair))))
                (zero? (cnb:rounded-distance (car pair) (cdr pair))))
           (for-each (lambda (head)
                       (ly:grob-set-property! head 'style 'cnb-unmerged))
                     (car (cnb:facing-heads collision)))))
     (cnb:close-pairs collision apart)))

%% Arrange the heads of STEM and of every stem in collision with it, once.
%% All of them at once, because LilyPond places the voices when any
%% column's X is first read.
#(define (cnb:arrange-close-heads stem)
   (let ((apart (cnb:collision-semitones-setting)))
     (if (and apart
              (pair? (cnb:grob-list stem 'note-heads))
              (not (ly:grob-property stem 'cnb-heads-arranged #f)))
         (let* ((collision (ly:grob-parent (ly:grob-parent stem X) X))
                (voices? (and (ly:grob? collision)
                              (grob::has-interface collision
                                                   'note-collision-interface)))
                (stems (if voices? (cnb:collision-stems collision) (list stem))))
           (for-each (lambda (s)
                       (ly:grob-set-property! s 'cnb-heads-arranged #t)
                       (cnb:part-stem-heads s apart))
                     stems)
           (cnb:layer-heads
             (append-map (lambda (s) (cnb:grob-list s 'note-heads)) stems))
           (if voices? (cnb:keep-unmerged collision apart))))))
