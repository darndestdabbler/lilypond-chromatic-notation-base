%% ============================================================================
%%
%%  CNB MODULE: continued-lines.ly
%%  The staff extensions: the staff's own lines continued beyond it
%%
%%  WHAT THIS FILE DOES:
%%    Reads the continued-line settings (cnb/config.ly), each validated:
%%    a malformed value warns once, naming the variable and the value, and
%%    the setting reads as its default.
%%
%%  DEPENDENCIES: config.ly
%%
%% ============================================================================


%% ---------------------------------------------------------------------------
%%  SETTING READERS
%% ---------------------------------------------------------------------------

%% The (variable . value) pairs already warned about, so a bad value warns
%% once a run, not once a read.
#(define cnb:continued-lines-warned '())

%% VALUE when (ok? value), else DEFAULT, warning once that VARIABLE's value
%% is not EXPECTED.
#(define (cnb:continued-line-checked variable value ok? expected default)
   (if (ok? value)
       value
       (let ((key (cons variable value)))
         (if (not (member key cnb:continued-lines-warned))
             (begin
               (set! cnb:continued-lines-warned
                     (cons key cnb:continued-lines-warned))
               (ly:warning "~a is ~s, not ~a; using ~s"
                           variable value expected default)))
         default)))

#(define (cnb:continued-lines-table-ok? table)
   (and (list? table)
        (every (lambda (entry)
                 (and (pair? entry)
                      (integer? (car entry))
                      (exact? (car entry))
                      (list? (cdr entry))
                      (every real? (cdr entry))))
               table)))

#(define (cnb:positive-or-false? value)
   (or (not value) (and (real? value) (> value 0))))

#(define (cnb:hex-color-or-false? value)
   (or (not value)
       (and (string? value)
            (= (string-length value) 7)
            (char=? (string-ref value 0) #\#)
            (string-every char-set:hex-digit value 1))))

%% cnb:continued-lines-by-semitone: a list of (semitone . positions).
#(define (cnb:continued-lines-table)
   (cnb:continued-line-checked
     'cnb:continued-lines-by-semitone cnb:continued-lines-by-semitone
     cnb:continued-lines-table-ok?
     "a list of (semitone . (staff-position ...)) entries" '()))

%% cnb:continued-line-thickness: staff spaces, or #f for the staff line's.
#(define (cnb:continued-line-thickness-setting)
   (cnb:continued-line-checked
     'cnb:continued-line-thickness cnb:continued-line-thickness
     cnb:positive-or-false? "a positive number or #f" #f))

%% cnb:continued-line-color: "#RRGGBB", or #f for the staff line's.
#(define (cnb:continued-line-color-setting)
   (cnb:continued-line-checked
     'cnb:continued-line-color cnb:continued-line-color
     cnb:hex-color-or-false? "a \"#RRGGBB\" string or #f" #f))

%% cnb:continued-line-length: notehead widths; #f reads as the default 2.
#(define (cnb:continued-line-length-setting)
   (or (cnb:continued-line-checked
         'cnb:continued-line-length cnb:continued-line-length
         cnb:positive-or-false? "a positive number or #f" 2)
       2))

%% cnb:continued-line-join: a boolean.
#(define (cnb:continued-line-join-setting)
   (cnb:continued-line-checked
     'cnb:continued-line-join cnb:continued-line-join
     boolean? "#t or #f" #t))


%% ---------------------------------------------------------------------------
%%  THE RUNS (pure)
%%
%%  COLUMNS is the system piece's note columns in order, each a list
%%    (left right heights break-before width)
%%  in staff spaces along the piece: its heads' X extent, the staff
%%  positions of the continued lines its heads take, whether a run breaks
%%  before it (a rest in every voice, a clef or key change, a double or
%%  final bar), and its widest head's width.
%%
%%  Returns the lines to draw, each (height left right), by height and
%%  then from left to right. A line overhangs its end columns' heads by
%%  (LENGTH - 1)/2 head widths. With JOIN, at each height a run of
%%  neighbouring columns that all take it is one line; without, each
%%  column has its own, and where two neighbours' lines would come
%%  closer than GAP they are cut back to leave GAP between them, though
%%  never to less than MIN-FRACTION of a head width beyond the heads (as
%%  LilyPond shortens neighbouring ledgers).
%% ---------------------------------------------------------------------------

#(define (cnb:continued-line-runs columns length join gap min-fraction)
   (let* ((over (/ (- length 1) 2))
          (col-left   (lambda (c) (first c)))
          (col-right  (lambda (c) (second c)))
          (col-takes? (lambda (c h) (memv h (third c))))
          (col-break? (lambda (c) (fourth c)))
          (col-width  (lambda (c) (fifth c)))
          (heights (sort (delete-duplicates (append-map third columns)) <))
          ;; One height's runs, each a list of its columns.
          (runs-at
            (lambda (h)
              (let loop ((cs columns) (run '()) (runs '()))
                (define (close) (if (null? run) runs (cons (reverse run) runs)))
                (cond
                  ((null? cs) (reverse (close)))
                  ((not (col-takes? (car cs) h)) (loop (cdr cs) '() (close)))
                  ((or (not join) (col-break? (car cs)))
                   (loop (cdr cs) (list (car cs)) (close)))
                  (else (loop (cdr cs) (cons (car cs) run) runs))))))
          (line-of
            (lambda (h run)
              (let ((a (first run)) (b (last run)))
                (list h (- (col-left a) (* over (col-width a)))
                        (+ (col-right b) (* over (col-width b)))))))
          ;; Without join: cut back neighbours closer than GAP.
          (shorten
            (lambda (lines runs)
              (if (or join (null? lines))
                  lines
                  (let loop ((ls (cdr lines)) (rs (cdr runs))
                             (prev (car lines)) (prev-col (caar runs)) (out '()))
                    (if (null? ls)
                        (reverse (cons prev out))
                        (let* ((line (car ls)) (col (caar rs)))
                          (if (< (- (second line) (third prev)) gap)
                              (let* ((m (/ (+ (col-right prev-col) (col-left col)) 2))
                                     (pe (max (- m (/ gap 2))
                                              (+ (col-right prev-col)
                                                 (* min-fraction (col-width prev-col)))))
                                     (ns (min (+ m (/ gap 2))
                                              (- (col-left col)
                                                 (* min-fraction (col-width col))))))
                                (loop (cdr ls) (cdr rs)
                                      (list (first line) ns (third line)) col
                                      (cons (list (first prev) (second prev) pe) out)))
                              (loop (cdr ls) (cdr rs) line col (cons prev out))))))))))
     (append-map
       (lambda (h)
         (let ((runs (runs-at h)))
           (shorten (map (lambda (run) (line-of h run)) runs) runs)))
       heights)))


%% ---------------------------------------------------------------------------
%%  THE ENGRAVER
%%
%%  LilyPond's ledger collector skips a head with no ledgers of its own
%%  (no-ledgers), which is most heads that take continued lines, so this
%%  Staff engraver records every time step's heads itself, on the staff's
%%  LedgerLineSpanner: each entry (heads . break-before), heads a list of
%%  (head . heights). A step with a rest and no note sounding in any voice,
%%  a clef or key change, and a double or final bar break the runs before
%%  the next step's heads. All the voices' heads at one step are one
%%  column, so a note of one voice never breaks another's line. It records nothing while the table is '().
%% ---------------------------------------------------------------------------

%% The recorded steps of a LedgerLineSpanner, latest first.
#(define cnb:continued-steps (make-object-property))

#(define cnb:continued-line-break-bars '("||" "|." ".|" "|.|"))

#(define (cnb-continued-lines-engraver context)
   (let ((table '())
         (spanner #f)
         (heads '())
         (rest? #f)
         (break? #f)
         (sounding-until (ly:make-moment 0)))
     (make-engraver
       ((initialize engraver)
        (set! table (cnb:continued-lines-table)))
       (acknowledgers
         ((ledger-line-spanner-interface engraver grob source-engraver)
          (set! spanner grob))
         ((note-head-interface engraver grob source-engraver)
          (if (pair? table)
              (let* ((ev (event-cause grob))
                     (pitch (and ev (ly:event-property ev 'pitch #f)))
                     (len (and ev (ly:event-property ev 'length #f)))
                     (entry (and pitch (assv (ly:pitch-semitones pitch) table))))
                (if (ly:moment? len)
                    (let ((end (ly:moment-add (ly:context-current-moment context) len)))
                      (if (ly:moment<? sounding-until end)
                          (set! sounding-until end))))
                (set! heads (cons (cons grob (if entry (cdr entry) '())) heads)))))
         ((rest-interface engraver grob source-engraver)
          (set! rest? #t))
         ;; LilyPond makes a clef and a key signature at every bar line,
         ;; shown only at a line start; a change is one with non-default.
         ((clef-interface engraver grob source-engraver)
          (if (eq? #t (ly:grob-property grob 'non-default #f))
              (set! break? #t)))
         ((key-signature-interface engraver grob source-engraver)
          (if (eq? #t (ly:grob-property grob 'non-default #f))
              (set! break? #t))))
       ((stop-translation-timestep engraver)
        (if (pair? table)
            (begin
              (if (member (ly:context-property context 'whichBar #f)
                          cnb:continued-line-break-bars)
                  (set! break? #t))
              (if (and rest? (null? heads)
                       (not (ly:moment<? (ly:context-current-moment context)
                                         sounding-until)))
                  (set! break? #t))
              (if (and (pair? heads) spanner)
                  (begin
                    (set! (cnb:continued-steps spanner)
                          (cons (cons (reverse heads) break?)
                                (or (cnb:continued-steps spanner) '())))
                    (set! break? #f)))))
        (set! heads '())
        (set! rest? #f)))))


%% ---------------------------------------------------------------------------
%%  THE STENCIL
%%
%%  LedgerLineSpanner.stencil: LilyPond's own ledgers (the gap ledgers),
%%  untouched where the piece has no continued line, else with the
%%  continued lines under them. The lines are part of the spanner's
%%  stencil, so its vertical skylines, and with them the layout, take
%%  their extent.
%% ---------------------------------------------------------------------------

%% A procedure (grob stencil height index) returning the stencil to draw
%% for a continued line at HEIGHT, the INDEXth at that height on the piece,
%% or #f to draw the line as it is. cnb/test-ids.ly tags the lines with it.
#(define cnb:tag-continued-line #f)

%% A procedure (grob stencil) returning the stencil to draw for LilyPond's
%% own ledgers on a piece of a staff whose table is set, or #f to draw
%% them as they are. cnb/test-ids.ly tags each gap ledger with it.
#(define cnb:tag-gap-ledgers #f)

%% The system piece's columns (see cnb:continued-line-runs) from the
%% recorded STEPS, earliest first, X relative to X0 along SYSTEM.
#(define (cnb:continued-columns steps system x0)
   (let loop ((steps steps) (pending-break #f) (out '()))
     (if (null? steps)
         (reverse out)
         (let* ((step (car steps))
                (heads (filter (lambda (h)
                                 (and (ly:grob? (car h))
                                      (eq? (ly:grob-system (car h)) system)))
                               (car step)))
                (break? (or pending-break (cdr step))))
           (if (null? heads)
               (loop (cdr steps) break? out)
               (let ((exts (map (lambda (h) (ly:grob-extent (car h) system X)) heads)))
                 (loop (cdr steps) #f
                       (cons (list (- (apply min (map car exts)) x0)
                                   (- (apply max (map cdr exts)) x0)
                                   (delete-duplicates (append-map cdr heads))
                                   break?
                                   (apply max (map interval-length exts)))
                             out))))))))

#(define (cnb:ledger-line-spanner-print grob)
   (let* ((native (ly:ledger-line-spanner::print grob))
          (original (ly:grob-original grob))
          (steps (cnb:continued-steps (if (ly:grob? original) original grob)))
          (system (ly:grob-system grob)))
     (if (not (and (pair? steps) (ly:grob? system)))
         native
         (let* ((native (or (and (procedure? cnb:tag-gap-ledgers)
                                 (ly:stencil? native)
                                 (cnb:tag-gap-ledgers grob native))
                            native))
                (columns (cnb:continued-columns
                           (reverse steps) system
                           (ly:grob-relative-coordinate grob system X)))
                (lines (cnb:continued-line-runs
                         columns
                         (cnb:continued-line-length-setting)
                         (cnb:continued-line-join-setting)
                         (ly:grob-property grob 'gap 0.1)
                         (ly:grob-property grob 'minimum-length-fraction 0.25))))
           (if (null? lines)
               native
               (let* ((head (caar (caar steps)))
                      (staff-symbol (ly:grob-object head 'staff-symbol))
                      (space (ly:staff-symbol-staff-space head))
                      (setting (cnb:continued-line-thickness-setting))
                      (thickness (if setting
                                     (* setting space)
                                     (ly:staff-symbol-line-thickness head)))
                      (color (or (cnb:continued-line-color-setting)
                                 (and (ly:grob? staff-symbol)
                                      (ly:grob-property staff-symbol 'color #f))))
                      (drawn
                        (let loop ((lines lines) (h #f) (i 0) (out '()))
                          (if (null? lines)
                              (reverse out)
                              (let* ((line (car lines))
                                     (index (if (eqv? (first line) h) i 0))
                                     (y (* (first line) space 1/2))
                                     (box (make-filled-box-stencil
                                            (cons (second line) (third line))
                                            (cons (- y (/ thickness 2))
                                                  (+ y (/ thickness 2)))))
                                     (box (if (and color (not (null? color)))
                                              (stencil-with-color box color)
                                              box))
                                     (box (or (and (procedure? cnb:tag-continued-line)
                                                   (cnb:tag-continued-line
                                                     grob box (first line) index))
                                              box)))
                                (loop (cdr lines) (first line) (+ index 1)
                                      (cons box out)))))))
                 (apply ly:stencil-add
                        (append drawn
                                (if (ly:stencil? native) (list native) '())))))))))
