%% ============================================================================
%%
%%  CNB MODULE: stems.ly
%%  Stem attachment points
%%
%%  WHAT THIS FILE DOES:
%%    Defines where stems connect to custom noteheads (attachment points).
%%
%%  DEPENDENCIES: config.ly, procedure.ly; continued-lines.ly's setting
%%  check, called only at engraving time
%%
%%  WHY STEM ATTACHMENT MATTERS:
%%    Standard LilyPond noteheads have built-in stem attachment points
%%    (left/right edges for up/down stems). Custom noteheads need
%%    custom attachment points, or stems will connect at wrong positions.
%%
%%    The attachment data is the resolved config's attachment alist for
%%    the note, which the notehead engraver captures on the grob at
%%    acknowledge time (cnb-attachment, cnb/noteheads.ly). A minim point
%%    the record leaves out is read as its crotchet point
%%    (cnb:attachment-point below). A record carrying points for both
%%    places, the middle of the head and its side, gives those that
%%    cnb:stem-place chooses (cnb:attachment-for-place below).
%%
%%    A repeated minim (cnb-repeat captured on the grob) attaches across
%%    its group of heads, or, with cnb:multinote-stem-on-head set, on one
%%    head of it (cnb:stem-on-head below).
%%
%%    Also the stem's drawing (cnb:clipped-stem-stencil, Stem.stencil in
%%    cnb/layout.ly): only outside the outline of every head on it.
%%
%% ============================================================================


%% ---------------------------------------------------------------------------
%%  STEM ATTACHMENT LOOKUP
%%
%%  Given a NoteHead grob, determine where the stem should connect.
%%  The attachment point depends on:
%%    1. The pitch class (for shape-dependent attachment)
%%    2. The stem direction (up or down)
%%    3. The duration (quarter note vs. half note)
%%
%%  Returns an (x . y) pair in notehead-relative coordinates.
%%
%%  The attachment alist is the one the notehead engraver captured on the
%%  grob (property cnb-attachment, cnb/noteheads.ly) from the note's
%%  resolved config at acknowledge time. It is NOT looked up in the config
%%  cache here: this runs at layout time, when the cache holds the last
%%  key of the score, so a later key change would rewrite earlier stems
%%  (audit 2026-11-02, M1).
%% ---------------------------------------------------------------------------

%% ---------------------------------------------------------------------------
%%  A REPEATED MINIM'S STEM ON ONE OF ITS HEADS
%%
%%  LilyPond reads an attachment point across the whole stencil, which
%%  for a repeated minim is the group of two heads. With
%%  cnb:multinote-stem-on-head set, the point is instead placed on one
%%  head of the group, as a single head's stem is: the last head when the
%%  stem is up, the first when it is down (a centred stem too).
%%
%%  POINT is (x . y) in normalised head coordinates (±1 = the head's
%%  edges), HEAD-WIDTH one head's X width. The second copy starts s after
%%  the first, as cnb:build-duration-stencil (cnb/stencils.ly) places it:
%%  (1 - overlap) head widths, or head-width + cnb:multinote-padding when
%%  the overlap is #f. With k = 1 for the last head and 0 for the first,
%%  the point's x on that head, rewritten relative to the group's X
%%  extent (width s + head-width), is
%%
%%    x' = (2ks + head-width (1 + x)) / (s + head-width) - 1
%%
%%  and y is unchanged.
%% ---------------------------------------------------------------------------

#(define (cnb:stem-on-head point dir head-width)
   (let ((s (if (number? cnb:multinote-overlap)
                (* (- 1 cnb:multinote-overlap) head-width)
                (+ head-width cnb:multinote-padding)))
         (k (if (eqv? dir UP) 1 0)))
     (cons (- (/ (+ (* 2 k s) (* head-width (+ 1 (car point))))
                 (+ s head-width))
              1)
           (cdr point))))

%% One head's X width, recovered from the unscaled X width of a repeated
%% minim's stencil, which is two heads, s + head-width wide:
%% (2 - overlap) head widths, or 2 head widths + cnb:multinote-padding.
#(define (cnb:repeated-minim-head-width group-width)
   (if (number? cnb:multinote-overlap)
       (/ group-width (- 2 cnb:multinote-overlap))
       (/ (- group-width cnb:multinote-padding) 2)))

%% A point of an attachment record, KEY one of crotchet-up, crotchet-down,
%% minim-up and minim-down. A minim point the record leaves out is read
%% as its crotchet point.
#(define (cnb:attachment-point record key)
   (or (assq-ref record key)
       (case key
         ((minim-up) (assq-ref record 'crotchet-up))
         ((minim-down) (assq-ref record 'crotchet-down))
         (else #f))))

%% ---------------------------------------------------------------------------
%%  THE STEM'S PLACE
%%
%%  cnb:stem-place (cnb/config.ly) chooses between a record's own points
%%  and its other set. Read when the score is engraved.
%% ---------------------------------------------------------------------------

%% cnb:stem-place: #f, 'middle or 'side; another value warns once and reads
%% as #f (cnb:continued-line-checked, cnb/continued-lines.ly).
#(define (cnb:stem-place-setting)
   (cnb:continued-line-checked
     'cnb:stem-place cnb:stem-place
     (lambda (v) (memq v '(#f middle side))) "#f, 'middle or 'side" #f))

%% The set of RECORD's points for PLACE: its other set when PLACE is set
%% and the record names another place and carries an other, else the
%% record itself.
#(define (cnb:attachment-for-place record place)
   (let ((own   (assq-ref record 'place))
         (other (assq-ref record 'other)))
     (if (and place own (not (eq? place own)) (pair? other))
         other
         record)))

#(define (cnb:stem-attachment grob)
   (let* (
           (stem      (ly:grob-object grob 'stem))
           (stem-dir  (ly:grob-property stem 'direction UP))
           (logdur    (note-head::calc-duration-log grob))

           ;; The captured attachment record; absent (no config, or an
           ;; unregistered attachment) falls back to a centered side
           ;; attachment. Its points are those cnb:stem-place chooses.
           (record
             (let ((captured (ly:grob-property grob 'cnb-attachment #f)))
               (if (pair? captured)
                   (cnb:attachment-for-place captured (cnb:stem-place-setting))
                   '((crotchet-up . (1 . 0)) (crotchet-down . (-1 . 0))
                     (minim-up . (1 . 0)) (minim-down . (-1 . 0)))))))

       (cond
         ((eq? logdur 2)
          (if (eq? stem-dir UP)
              (cnb:attachment-point record 'crotchet-up)
              (cnb:attachment-point record 'crotchet-down)))
         (#t
          (let ((point (if (eq? stem-dir UP)
                           (cnb:attachment-point record 'minim-up)
                           (cnb:attachment-point record 'minim-down))))
            ;; A repeated minim with cnb:multinote-stem-on-head set: on
            ;; one of its heads. Otherwise across the stencil, as before.
            (if (and cnb:multinote-stem-on-head
                     (eq? logdur 1)
                     (ly:grob-property grob 'cnb-repeat #f))
                (let* ((width  (interval-length
                                 (ly:stencil-extent
                                   (ly:grob-property grob 'stencil) X)))
                       ;; The grob's stencil is scaled by the magstep of
                       ;; its font-size; the padding is not, so unscale.
                       (mapped (cnb:stem-on-head
                                 point stem-dir
                                 (cnb:repeated-minim-head-width
                                   (/ width
                                      (magstep (ly:grob-property
                                                 grob 'font-size 0.0)))))))
                  ;; LilyPond moves a stem whose attachment x is not 0 by
                  ;; half its thickness, toward the head (Stem's offset
                  ;; callback), and leaves an x of 0 centred. A centred
                  ;; point is no longer 0 on the group, so undo that move:
                  ;; the stem then stands centred on its head, as the
                  ;; crotchet's does on its one head.
                  (if (and (zero? (car point)) (not (zero? (car mapped))))
                      (cons (+ (car mapped)
                               (/ (* stem-dir
                                     (ly:grob-property stem 'thickness 1.3)
                                     (ly:staff-symbol-line-thickness stem))
                                  width))
                            (cdr mapped))
                      mapped))
                point))))))


%% ---------------------------------------------------------------------------
%%  THE STEM CLIPPED TO ITS HEADS
%%
%%  Every stem is drawn behind its heads (Stem.layer, cnb/layout.ly), and
%%  only where it lies outside the outline of every notehead on it: its
%%  own head, each head of a chord, each head of a repeated minim's
%%  group. So nothing of it shows inside a true hollow or under a false
%%  one. The outline is the head's stencil as drawn (sized, magnified,
%%  moved by its reference point), each closed subpath filled, read
%%  before an off-key mark is added (cnb-head-outline, cnb/off-key.ly).
%%  Only the drawing changes: the stencil keeps LilyPond's extents, so the
%%  attachment, the length, the spacing, beams and flags are as before.
%% ---------------------------------------------------------------------------

%% Curves are flattened to within this many staff spaces.
#(define cnb:outline-flatness 0.0002)

%% Append to OUT, reversed, the end points of segments within the
%% flatness of the cubic Bezier P0 P1 P2 P3 (pairs), P0 excluded.
#(define (cnb:flatten-cubic p0 p1 p2 p3 out)
   (define (mid a b)
     (cons (/ (+ (car a) (car b)) 2) (/ (+ (cdr a) (cdr b)) 2)))
   (define (off p)
     (let* ((dx (- (car p3) (car p0))) (dy (- (cdr p3) (cdr p0)))
            (len (sqrt (+ (* dx dx) (* dy dy)))))
       (if (zero? len)
           (sqrt (+ (expt (- (car p) (car p0)) 2) (expt (- (cdr p) (cdr p0)) 2)))
           (/ (abs (- (* (- (car p) (car p0)) dy) (* (- (cdr p) (cdr p0)) dx)))
              len))))
   (if (<= (max (off p1) (off p2)) cnb:outline-flatness)
       (cons p3 out)
       (let* ((a (mid p0 p1)) (b (mid p1 p2)) (c (mid p2 p3))
              (d (mid a b)) (e (mid b c)) (m (mid d e)))
         (cnb:flatten-cubic m e c p3 (cnb:flatten-cubic p0 a d m out)))))

%% The closed subpaths of a path's flat command list (moveto, lineto,
%% curveto, closepath and their relative forms) as polygons, each point
%% mapped through PLACE.
#(define (cnb:path-polygons commands place)
   (let loop ((cmds commands) (cur #f) (start #f) (poly '()) (done '()))
     (define (finish)
       (if (>= (length poly) 3) (cons (reverse poly) done) done))
     (define (num k) (list-ref cmds k))
     (if (or (null? cmds) (not (symbol? (car cmds))))
         (reverse (finish))
         (case (car cmds)
           ((moveto rmoveto)
            (let ((p (if (and (eq? (car cmds) 'rmoveto) cur)
                         (cons (+ (car cur) (num 1)) (+ (cdr cur) (num 2)))
                         (cons (num 1) (num 2)))))
              (loop (list-tail cmds 3) p p (list (place p)) (finish))))
           ((lineto rlineto)
            (let ((p (if (eq? (car cmds) 'rlineto)
                         (cons (+ (car cur) (num 1)) (+ (cdr cur) (num 2)))
                         (cons (num 1) (num 2)))))
              (loop (list-tail cmds 3) p start (cons (place p) poly) done)))
           ((curveto rcurveto)
            (let* ((rel (eq? (car cmds) 'rcurveto))
                   (pt (lambda (k) (if rel
                                       (cons (+ (car cur) (num k)) (+ (cdr cur) (num (1+ k))))
                                       (cons (num k) (num (1+ k))))))
                   (p1 (pt 1)) (p2 (pt 3)) (p3 (pt 5)))
              (loop (list-tail cmds 7) p3 start
                    (cnb:flatten-cubic (place cur) (place p1) (place p2) (place p3)
                                       poly)
                    done)))
           ((closepath)
            (loop (cdr cmds) start start '() (finish)))
           (else (reverse (finish)))))))

%% The closed subpaths of every path in STENCIL's expression, as lists of
%% (x . y) in the stencil's coordinates. A primitive that is not a path
%% (a glyph, a box) gives none.
#(define (cnb:stencil-outlines stencil)
   (let walk ((expr (ly:stencil-expr stencil)) (sx 1) (sy 1) (tx 0) (ty 0))
     (define (place p)
       (cons (+ (* sx (car p)) tx) (+ (* sy (cdr p)) ty)))
     (if (not (and (pair? expr) (symbol? (car expr))))
         '()
         (case (car expr)
           ((combine-stencil)
            (append-map (lambda (e) (walk e sx sy tx ty)) (cdr expr)))
           ((translate-stencil)
            (let ((d (cadr expr)))
              (walk (caddr expr) sx sy (+ tx (* sx (car d))) (+ ty (* sy (cdr d))))))
           ((scale-stencil)
            (let* ((s (cadr expr))
                   (a (car s))
                   (b (if (pair? (cdr s)) (cadr s) (cdr s))))
              (walk (caddr expr) (* sx a) (* sy b) tx ty)))
           ((path)
            (cnb:path-polygons (caddr expr) place))
           ;; color, grob-cause, id and the other wrappers: the expression
           ;; they wrap is their last element.
           (else
            (let ((inner (last expr)))
              (if (and (pair? inner) (symbol? (car inner)))
                  (walk inner sx sy tx ty)
                  '())))))))

%% The parts of the rectangle [X0, X1] x [Y0, Y1] outside the union of
%% POLYGONS, each a list of four (x . y) corners. The rectangle is cut
%% into vertical slabs at every vertex x, every crossing of two edges and
%% every crossing of an edge with y = Y0 or Y1, so within a slab no two
%% boundaries cross and each part is a trapezoid; its cut follows the
%% polygons' edges exactly.
#(define (cnb:strip-outside x0 x1 y0 y1 polygons)
   (let* ((eps 1e-12)
          (edges-of
            (lambda (poly)
              (filter (lambda (e)
                        (let ((ax (car e)) (bx (caddr e)))
                          (and (not (= ax bx))
                               (> (max ax bx) x0) (< (min ax bx) x1))))
                      (map (lambda (a b) (list (car a) (cdr a) (car b) (cdr b)))
                           poly (append (cdr poly) (list (car poly)))))))
          (per-poly (filter pair? (map edges-of polygons)))
          (edges (apply append per-poly))
          (y-at (lambda (e x)
                  (let ((ax (car e)) (ay (cadr e)) (bx (caddr e)) (by (cadddr e)))
                    (+ ay (* (- x ax) (/ (- by ay) (- bx ax)))))))
          (inside (lambda (x) (and (> x (+ x0 eps)) (< x (- x1 eps)))))
          (crossing
            (lambda (e f)
              ;; x where E and F cross within both, or #f
              (let* ((lo (max (min (car e) (caddr e)) (min (car f) (caddr f))))
                     (hi (min (max (car e) (caddr e)) (max (car f) (caddr f)))))
                (and (< lo hi)
                     (let ((dlo (- (y-at e lo) (y-at f lo)))
                           (dhi (- (y-at e hi) (y-at f hi))))
                       (and (< (* dlo dhi) 0)
                            (+ lo (* (- hi lo) (/ dlo (- dlo dhi))))))))))
          (level-crossing
            (lambda (e y)
              (let ((ay (cadr e)) (by (cadddr e)))
                (and (< (* (- ay y) (- by y)) 0)
                     (+ (car e) (* (- (caddr e) (car e)) (/ (- y ay) (- by ay))))))))
          (xs (sort
                (delete-duplicates
                  (filter inside
                    (append
                      (list x0 x1)
                      (map car edges) (map caddr edges)
                      (filter-map (lambda (e) (level-crossing e y0)) edges)
                      (filter-map (lambda (e) (level-crossing e y1)) edges)
                      (let pairs ((es edges) (acc '()))
                        (if (null? es)
                            acc
                            (pairs (cdr es)
                                   (append (filter-map (lambda (f) (crossing (car es) f))
                                                       (cdr es))
                                           acc)))))))
                <))
          (xs (append (list x0) xs (list x1))))
     (append-map
       (lambda (a b)
         (if (< (- b a) eps)
             '()
             (let* ((m (/ (+ a b) 2))
                    (clamp (lambda (y) (max y0 (min y1 y))))
                    ;; A boundary: its y at a and b, clamped to the rectangle.
                    (bound (lambda (e) (cons (clamp (y-at e a)) (clamp (y-at e b)))))
                    (at-m (lambda (bd) (/ (+ (car bd) (cdr bd)) 2)))
                    ;; Each polygon's inside intervals in the slab, as
                    ;; (lower . upper) boundaries, then their union.
                    (intervals
                      (sort
                        (append-map
                          (lambda (poly-edges)
                            ;; Sorted by height before clamping, so edges
                            ;; clamped to the same y stay in order.
                            (let loop ((es (map bound
                                                (sort (filter (lambda (e)
                                                                (and (<= (min (car e) (caddr e)) (+ a eps))
                                                                     (>= (max (car e) (caddr e)) (- b eps))))
                                                              poly-edges)
                                                      (lambda (e f) (< (y-at e m) (y-at f m))))))
                                       (acc '()))
                              (if (or (null? es) (null? (cdr es)))
                                  acc
                                  (loop (cddr es) (cons (cons (car es) (cadr es)) acc)))))
                          per-poly)
                        (lambda (p q) (< (at-m (car p)) (at-m (car q))))))
                    (floor-bound (cons y0 y0))
                    (trapezoid
                      (lambda (lo hi)
                        (if (and (<= (- (car hi) (car lo)) eps) (<= (- (cdr hi) (cdr lo)) eps))
                            '()
                            (list (list (cons a (car lo)) (cons b (cdr lo))
                                        (cons b (cdr hi)) (cons a (car hi))))))))
               (let loop ((ivs intervals) (cur floor-bound) (acc '()))
                 (if (null? ivs)
                     (reverse (append (trapezoid cur (cons y1 y1)) acc))
                     (let ((lo (caar ivs)) (hi (cdar ivs)))
                       (if (> (at-m lo) (at-m cur))
                           (loop (cdr ivs) hi (append (trapezoid cur lo) acc))
                           (loop (cdr ivs) (if (> (at-m hi) (at-m cur)) hi cur) acc))))))))
       (list-head xs (1- (length xs)))
       (cdr xs))))

%% The area of a trapezoid from cnb:strip-outside.
#(define (cnb:trapezoid-area t)
   (let ((a (car (first t))) (b (car (second t))))
     (* (- b a) 0.5
        (+ (- (cdr (fourth t)) (cdr (first t)))
           (- (cdr (third t)) (cdr (second t)))))))

%% A head's outline polygons in the coordinates of STEM's stencil.
#(define (cnb:head-outlines-for-stem stem head)
   (let* ((outline (ly:grob-property head 'cnb-head-outline #f))
          (stencil (if (ly:stencil? outline) outline (ly:grob-property head 'stencil)))
          (cx (ly:grob-common-refpoint stem head X))
          (cy (ly:grob-common-refpoint stem head Y))
          (dx (- (ly:grob-relative-coordinate head cx X)
                 (ly:grob-relative-coordinate stem cx X)))
          (dy (- (ly:grob-relative-coordinate head cy Y)
                 (ly:grob-relative-coordinate stem cy Y))))
     (if (ly:stencil? stencil)
         (map (lambda (poly)
                (map (lambda (p) (cons (+ (car p) dx) (+ (cdr p) dy))) poly))
              (cnb:stencil-outlines stencil))
         '())))

%% Stem.stencil: LilyPond's stem, drawn only outside its heads' outlines.
%% A stem meeting no outline keeps LilyPond's stencil; one wholly inside
%% its heads draws nothing, with LilyPond's extents, and warns nothing.
#(define (cnb:clipped-stem-stencil grob)
   (let ((stem (ly:stem::print grob)))
     (if (not (ly:stencil? stem))
         stem
         (let* ((xe (ly:stencil-extent stem X))
                (ye (ly:stencil-extent stem Y))
                (heads (ly:grob-object grob 'note-heads))
                (polygons (if (ly:grob-array? heads)
                              (append-map (lambda (h) (cnb:head-outlines-for-stem grob h))
                                          (ly:grob-array->list heads))
                              '())))
           (if (or (null? polygons) (interval-empty? xe) (interval-empty? ye))
               stem
               (let ((parts (cnb:strip-outside (car xe) (cdr xe) (car ye) (cdr ye)
                                               polygons)))
                 (if (< (abs (- (apply + (map cnb:trapezoid-area parts))
                                (* (interval-length xe) (interval-length ye))))
                        1e-9)
                     stem
                     (ly:make-stencil
                       (if (null? parts)
                           '()
                           (ly:stencil-expr
                             (make-path-stencil
                               (append-map
                                 (lambda (t)
                                   (append (list 'moveto (car (first t)) (cdr (first t)))
                                           (append-map (lambda (p) (list 'lineto (car p) (cdr p)))
                                                       (cdr t))
                                           (list 'closepath)))
                                 parts)
                               0.0001 1 1 #t)))
                       xe ye))))))))
