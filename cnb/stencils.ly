%% ============================================================================
%%
%%  CNB MODULE: stencils.ly
%%  Notehead stencil construction and caching
%%  (Refactored to use make-path-stencil for true pre-computation)
%%
%%  WHAT THIS FILE DOES:
%%    Builds the 12 notehead stencils (one per pitch class C through B)
%%    from the configuration's path, color, rotation, and hollow settings.
%%    Stencils are pre-built at initialization time and cached by
%%    (pitch-class, duration-category) for instant lookup during engraving.
%%
%%  DEPENDENCIES: utils.ly, colors.ly, config.ly, procedure.ly, path-geometry.ly
%%
%%  MODEL:
%%    Stencils are built on demand from the resolved config cache produced
%%    by the configuration procedure (cnb:get-notehead-config, see
%%    procedure.ly). Stencils are key-dependent — the cache is invalidated
%%    on key change. There is no rotation/scaling/offset step: rotation
%%    is baked into named shapes and scaling into the path coordinates;
%%    the config's optional x-offset field (staff spaces; pitch-axis
%%    disambiguation, backlog 6.2/E13-2) is applied by the notehead
%%    engraver via the grob's X-offset property, NOT here — see the
%%    note in cnb:get-note-stencil.
%%
%%  HOW NOTEHEAD RENDERING WORKS (the new pipeline):
%%
%%    OLD APPROACH (markup-based):
%%      1. Build 12 markup objects from config
%%      2. On first encounter of a note, call grob-interpret-markup
%%         (which REQUIRES a grob, preventing true pre-computation)
%%      3. Cache the resulting stencil
%%
%%    NEW APPROACH (make-path-stencil):
%%      1. Flatten the nested path data into the format make-path-stencil wants
%%      2. If hollow: ensure winding directions are opposite, then combine paths
%%      3. Call make-path-stencil to get a stencil DIRECTLY (no grob needed!)
%%      4. Apply color, rotation, scaling, and offset
%%      5. Cache the 12 base stencils as a vector — they're ready to use
%%      6. For each note, look up by pitch class, apply duration handling
%%         (repeating for half/whole notes), and apply magnification
%%
%%    The key insight: make-path-stencil doesn't need a grob.
%%    So we can build all 12 stencils at load time, before any music
%%    is even typeset. The per-note cost drops to a vector lookup,
%%    optional duplication for half/whole notes (and, for a breve or
%%    longer, tied semibreve groups), and a scale operation.
%%
%%  FILL RULE NOTE:
%%    make-path-stencil uses the "non-zero winding" fill rule.
%%    For hollows to work, the hollow cutout path MUST wind in the
%%    opposite direction from the outer shape. The path-geometry module
%%    handles this automatically via cnb:ensure-opposite-winding.
%%
%%  FALSE-HOLLOW MODE:
%%    When cnb:false-hollow is #t, we DON'T combine the paths.
%%    Instead we build two separate stencils (shape + an overlay in
%%    cnb:false-hollow-color, white by default)
%%    and stack them. This is used for angular shapes (diamonds/kites)
%%    where the winding-based hollow can produce visual artifacts at
%%    sharp corners.
%%
%% ============================================================================


%% cnb:false-hollow-color: a "#RRGGBB" string; another value warns once,
%% naming the variable, and reads as white (cnb:continued-line-checked,
%% cnb/continued-lines.ly). Read when a stencil is built.
#(define (cnb:false-hollow-color-setting)
   (cnb:continued-line-checked
     'cnb:false-hollow-color cnb:false-hollow-color
     (lambda (v) (and v (cnb:hex-color-or-false? v)))
     "a \"#RRGGBB\" string" "#ffffff"))


%% ---------------------------------------------------------------------------
%%  BUILD A SINGLE STENCIL FROM A RESOLVED CONFIG
%%
%%  Takes a resolved config alist (from the config cache) and builds
%%  a stencil using true-hollow / false-hollow / solid logic.
%%
%%  There is no rotation, scaling, or offset step: rotation is baked into
%%  path data (e.g. kite-up and kite-down are separate named shapes), and
%%  scaling is baked into the path coordinates.
%%
%%  PARAMETERS:
%%    config — a resolved config alist with keys:
%%      shape      — actual path data (list of drawing commands)
%%      color      — hex color string
%%      hollow     — #f or actual hollow path data
%%      attachment — actual attachment alist (not used here)
%%      off-key-mark — not used here
%%
%%  RETURNS: A stencil ready for use (before duration handling).
%% ---------------------------------------------------------------------------

#(define (cnb:build-stencil-from-config config)
   (let* ((shape-path  (assq-ref config 'shape))
          (color-hex   (assq-ref config 'color))
          (hollow-path (assq-ref config 'hollow))
          (rgb         (cnb:hex-to-rgb color-hex))
          (r (first rgb)) (g (second rgb)) (b (third rgb)))

     (cond

       ;; TRUE HOLLOW: combine paths with opposite winding
       ((and hollow-path (not cnb:false-hollow))
        (let* ((fixed-hollow (cnb:ensure-opposite-winding shape-path hollow-path))
               (combined     (append (cnb:flatten-path shape-path)
                                     (cnb:flatten-path fixed-hollow)))
               (raw          (make-path-stencil combined 0.0001 1 1 #t)))
          (ly:stencil-in-color raw r g b)))

       ;; FALSE HOLLOW: an overlay in the page's colour
       ;; (cnb:false-hollow-color) on top of the colored shape
       ((and hollow-path cnb:false-hollow)
        (let* ((shape-flat   (cnb:flatten-path shape-path))
               (hollow-flat  (cnb:flatten-path hollow-path))
               (shape-raw    (make-path-stencil shape-flat 0.0001 1 1 #t))
               (hollow-raw   (make-path-stencil hollow-flat 0.0001 1 1 #t))
               (shape-col    (ly:stencil-in-color shape-raw r g b))
               (hollow-col   (cnb:colorize-stencil
                               hollow-raw (cnb:false-hollow-color-setting))))
          (ly:stencil-add shape-col hollow-col)))

       ;; SOLID: no hollow at all
       (else
        (let* ((shape-flat (cnb:flatten-path shape-path))
               (raw        (make-path-stencil shape-flat 0.0001 1 1 #t)))
          (ly:stencil-in-color raw r g b))))))


%% ---------------------------------------------------------------------------
%%  DURATION-SPECIFIC STENCIL CACHE
%%
%%  The per-duration variants (single for quarter+, doubled for half,
%%  quadrupled for whole, tied semibreve groups for breve and longer) are
%%  cached by (pitch-class, duration-category, semibreve groups) since the
%%  combine-at-edge has some cost; the group count keeps the longa and
%%  the maxima apart from the breve, which share category 0, and a
%%  breve's key carries its cnb:breve-style index, so 'double and 'tied
%%  stay apart from 'single, from each other and from repeat mode.
%%
%%  Uses integer keys with hashq-ref (correctly matched by eq?).
%%
%%  This cache is invalidated on key change, because stencils may depend on
%%  key (via the config procedure).
%% ---------------------------------------------------------------------------

#(define cnb:note-stencil-cache (make-hash-table 60))


%% ---------------------------------------------------------------------------
%%  INVALIDATE STENCIL CACHE
%%
%%  Called when the key changes (procedure model only). Clears the
%%  duration-specific stencil cache so stencils are rebuilt from the
%%  new config cache entries.
%% ---------------------------------------------------------------------------

#(define (cnb:invalidate-stencil-cache)
   (set! cnb:note-stencil-cache (make-hash-table 60)))


%% ---------------------------------------------------------------------------
%%  BUILD A DURATION-SPECIFIC STENCIL
%%
%%  Takes a base stencil and creates the appropriate repetition:
%%    category  = 3 -> quarter or shorter: 1 copy (no repetition)
%%    category  = 2 -> half note: 2 copies side by side
%%    category <= 1 -> whole or longer: 4 copies (the semibreve group)
%%
%%  The copies overlap by cnb:multinote-padding (usually negative = overlap),
%%  or, when cnb:multinote-overlap is a number, by that share of the base
%%  stencil's X width: each copy starts (1 - overlap) head widths after
%%  the last, and the padding is not read.
%%
%%  TIED SEMIBREVES: a breve or longer passes GROUPS above 1
%%  (cnb:semibreve-groups: breve 2, longa 4, maxima 8). That many
%%  semibreve groups are laid left to right, 1 staff space apart, and
%%  one tie runs below them, bowing down from the bottom of the group's
%%  Y extent: from the centre of the first group's X extent to the
%%  centre of the last group's, as a tie joins two notes, with
%%  LilyPond's default height limit and ratio. The tie is added after
%%  the head is coloured, so it stays black.
%% ---------------------------------------------------------------------------

#(define* (cnb:build-duration-stencil base-stencil duration-category
                                      #:optional (groups 1))
   (let* ((stencil base-stencil)
          (padding (if (number? cnb:multinote-overlap)
                       (- (* cnb:multinote-overlap
                             (interval-length
                               (ly:stencil-extent base-stencil X))))
                       cnb:multinote-padding)))

      ;; Double once for a half or longer, and again for a whole or longer.
      ;; The second doubling joins at the same padding, so every copy
      ;; starts the same distance after the last.
      (for-each (lambda (threshold)
          (if (<= duration-category threshold)
              (set! stencil
                    (ly:stencil-combine-at-edge
                      stencil 0 1 stencil padding))))
        '(2 1))

      (if (> groups 1)
          (cnb:tie-groups stencil groups)
          stencil)))


%% ---------------------------------------------------------------------------
%%  TIED GROUPS
%%
%%  GROUPS copies of STENCIL laid left to right, each copy's left edge
%%  1 staff space after the last one's right edge, and one tie below
%%  them, bowing down from the bottom of STENCIL's Y extent: from the
%%  centre of the first copy's X extent to the centre of the last's,
%%  with LilyPond's default height limit and ratio. The tie is added
%%  after the head is coloured, so it stays black. A repeat-mode breve
%%  or longer ties its semibreve groups this way, and a shape-mode
%%  breve its two heads under cnb:breve-style 'tied.
%% ---------------------------------------------------------------------------

#(define (cnb:tie-groups group groups)
   (let* ((ext     (ly:stencil-extent group X))
          (step    (+ (interval-length ext) 1))
          (y0      (car (ly:stencil-extent group Y)))
          (xa      (interval-center ext))
          (xb      (+ xa (* (- groups 1) step)))
          (stencil group))
     (do ((k 1 (1+ k))) ((= k groups))
       (set! stencil
             (ly:stencil-add
               stencil
               (ly:stencil-translate-axis group (* k step) X))))
     (ly:stencil-add
       stencil
       (make-tie-stencil (cons xa y0) (cons xb y0) 0.12 DOWN))))


%% ---------------------------------------------------------------------------
%%  SHAPE-MODE STENCIL
%%
%%  The stencil of a note whose resolved notehead has (repeat . #f),
%%  one head a note, from its BASE stencil, its duration LOG and
%%  STYLE (cnb:breve-style):
%%    a breve (log -1): 'double is two copies spaced as a repeated
%%      minim's heads (cnb:build-duration-stencil, category 2); 'tied
%%      is two copies tied (cnb:tie-groups); 'single is the base, and
%%      so is any other value, with a warning naming it;
%%    a longa or maxima (log below -1): the base, as the breve's one
%%      head, so it reads shorter than it is; the first one a run
%%      warns, and sets cnb:shape-longa-warned so no other does;
%%    any other duration: the base.
%% ---------------------------------------------------------------------------

#(define cnb:shape-longa-warned #f)

#(define (cnb:shape-mode-stencil base duration-log style)
   (cond
     ((= duration-log -1)
      (case style
        ((double) (cnb:build-duration-stencil base 2))
        ((tied)   (cnb:tie-groups base 2))
        ((single) base)
        (else
         (ly:warning "cnb:breve-style is '~a, not 'single, 'double or 'tied -- drawn as 'single"
                     style)
         base)))
     ((< duration-log -1)
      (if (not cnb:shape-longa-warned)
          (begin
            (set! cnb:shape-longa-warned #t)
            (ly:warning "cnb: a longa or maxima in shape mode (repeat #f) draws as one head, like a breve, so it reads shorter than it is")))
      base)
     (else base)))


%% ---------------------------------------------------------------------------
%%  GET OR BUILD A NOTE STENCIL (MAIN ENTRY POINT)
%%
%%  Called by the notehead engraver for each note.
%%
%%    1. Extract pitch class and duration category from the grob
%%    2. Check cache for this (pitch-class, duration) combination
%%    3. On miss: look up resolved config from the procedure cache,
%%       build stencil from config, apply duration handling
%%       (unless repeat = #f in the config), cache it
%%    4. Apply magnification (font-size dependent, so done outside cache)
%%
%%  PERFORMANCE:
%%    - First occurrence of each (pitch, duration): build + cache store
%%    - All subsequent occurrences: hash lookup + scale
%% ---------------------------------------------------------------------------

#(define (cnb:get-note-stencil grob)
   (let* (
           (note-event      (ly:grob-property grob 'cause))
           (note-pitch      (ly:event-property note-event 'pitch))
           (note-semis      (ly:pitch-semitones note-pitch))
           (pitch-class     (modulo note-semis 12))
           (note-dur-prop   (ly:event-property note-event 'duration))
           (dur-cat         (cnb:duration-category note-dur-prop))
           (dur-log         (ly:duration-log note-dur-prop))
           (groups          (cnb:semibreve-groups dur-log))
           (mag             (magstep (ly:grob-property grob 'font-size 0.0)))
           ;; A breve's key carries its style, so the three stay apart
           ;; (every other key, and a 'single breve's, is as before).
           (cache-key       (cnb:make-cache-key
                              pitch-class dur-cat groups
                              (if (= dur-log -1)
                                  (cnb:breve-style-index cnb:breve-style)
                                  0)))
           (cached          (hashq-ref cnb:note-stencil-cache cache-key)))

      (if cached
          (ly:stencil-scale cached mag mag)

          ;; Cache miss — build the stencil from the resolved config
          ;;
          ;; NOTE: the config's x-offset field (backlog 6.2 / E13-2) is
          ;; deliberately NOT applied here as a stencil translation.
          ;; LilyPond's chord arrangement (Stem::calc_positioning_done)
          ;; re-derives head X from stencil EXTENTS — edge-aligning every
          ;; head to the support head and shifting reversed heads by
          ;; their own extent — so a translated stencil survives or is
          ;; absorbed depending on stem direction and which chord member
          ;; got reversed (measured this set, s2-evidence). The engraver
          ;; applies x-offset via the grob's X-offset property instead
          ;; (cnb/noteheads.ly), which LilyPond adds AFTER that
          ;; arrangement arithmetic.
          (let* ((base-and-repeat
                   (let ((config (cnb:lookup-config pitch-class dur-cat)))
                     (if config
                         (cons (cnb:build-stencil-from-config config)
                               (cnb:config-field config 'repeat))
                         ;; Fallback if cache miss (shouldn't happen)
                         (begin
                           (ly:warning "cnb: procedure config cache miss for pc=~a dur=~a"
                                       pitch-class dur-cat)
                           (cons empty-stencil #t)))))

                 (base   (car base-and-repeat))
                 (repeat (cdr base-and-repeat))
                 (result (if (not (eq? repeat #f))
                             (cnb:build-duration-stencil base dur-cat groups)
                             (cnb:shape-mode-stencil base dur-log
                                                     cnb:breve-style))))

            (hashq-set! cnb:note-stencil-cache cache-key result)
            (ly:stencil-scale result mag mag)))))


%% ---------------------------------------------------------------------------
%%  KEY SIGNATURE STENCIL LOOKUP
%%
%%  For key signatures, we always use the quarter-note (dur-cat 3) variant.
%%
%%  Key signatures use the config cache. The key signature is rendered in
%%  the context of the key it represents, so the config cache should already
%%  be built for that key.
%%
%%  The config's x-offset field is deliberately NOT applied here: whether
%%  the key-signature chord display adopts the pitch-axis horizontal
%%  disambiguation is decided with keysig-through-the-hook (backlog 6.3,
%%  set 008 session 3), not by the notehead field (6.2).
%% ---------------------------------------------------------------------------

#(define (cnb:get-keysig-note-stencil pitch-class grob)
   (let* ((mag (magstep (ly:grob-property grob 'font-size 0.0)))
          (config (cnb:lookup-config pitch-class 3)))
     (if config
         (let ((stencil (cnb:build-stencil-from-config config)))
           (ly:stencil-scale stencil mag mag))
         empty-stencil)))
