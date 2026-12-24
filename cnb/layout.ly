%% ============================================================================
%%
%%  CNB MODULE: layout.ly
%%  Engraver registration, layout overrides, and paper settings
%%
%%  WHAT THIS FILE DOES:
%%    This is the "wiring" module that connects all the other modules
%%    to LilyPond's typesetting engine. It:
%%      1. Registers our custom engravers in the Staff context
%%      2. Sets grob property overrides (accidentals, stems, noteheads)
%%      3. Configures paper margins and system spacing
%%
%%  DEPENDENCIES: All other CNB modules (this is loaded last)
%%
%%  HOW ENGRAVER REGISTRATION WORKS:
%%    LilyPond processes music through a chain of "engravers" that
%%    create and modify graphical objects ("grobs"). We add our custom
%%    engravers to the Staff context with \consists:
%%
%%      \consists \cnb-clef-engraver
%%        → Replaces clef symbols with dozenal numbers
%%
%%      \consists \cnb-notehead-engraver
%%        → Replaces noteheads with chromatic pitch-colored shapes
%%
%%      \consists \cnb-key-signature-engraver
%%        → Replaces key signatures with notehead chord displays
%%
%%      \consists \cnb-staff-symbol-engraver
%%        → Sets staff line and ledger line positions
%%
%%  HOW GROB OVERRIDES WORK:
%%    \override Grob.property = value
%%    Changes a default property for all instances of that grob type.
%%    These run at Staff creation time, not at parse time.
%%
%% ============================================================================


\layout {
  \context {
    \Staff

    %% --- REGISTER CUSTOM ENGRAVERS ---

    \consists \cnb-clef-engraver
    \consists \cnb-notehead-engraver
    \consists \cnb-key-signature-engraver
    \consists \cnb-staff-symbol-engraver


    %% --- ACCIDENTAL HANDLING ---
    %% LilyPond's built-in accidentals (♯ ♭ ♮) are always suppressed on the
    %% chromatic staff: every pitch has its own staff position, so accidental
    %% symbols are never needed to specify pitch. Out-of-key notes are marked
    %% instead by the off-key engraver, driven per note by the config's
    %% off-key-mark field. LilyPond draws cautionary accidentals (c?) with
    %% the separate AccidentalCautionary grob, as parenthesised glyphs, and
    %% suggested ones (suggestAccidentals) with AccidentalSuggestion, so
    %% those are suppressed the same way; forced ones (c!) are plain
    %% Accidental grobs.
    \override Accidental.stencil = ##f
    \override AccidentalCautionary.stencil = ##f
    \override AccidentalSuggestion.stencil = ##f


    %% --- OFF-KEY NOTE FLAGS ---
    %% The off-key engraver reads each note's off-key-mark from the config
    %% cache and attaches a visual flag when it is not #f.
    \consists \cnb-off-key-engraver


    %% --- TIME SIGNATURE ---
    %% LilyPond's own, scaled and moved by cnb:time-signature-size-semitones
    %% and cnb:time-signature-centre-semitones when set, untouched when
    %% both are #f (cnb/time-signature.ly). Read when the score is
    %% engraved, so a file that sets them after the engine is honoured.
    \override TimeSignature.stencil = #cnb:time-signature-stencil


    %% --- NOTEHEAD PROPERTIES ---

    %% Use our custom stem attachment function instead of the default.
    %% This ensures stems connect to the right point on custom noteheads.
    \override NoteHead.stem-attachment =
      #(lambda (grob) (cnb:stem-attachment grob))

    %% Draw noteheads ABOVE staff lines and ledger lines.
    %% layer 999 = very high (drawn last = drawn on top).
    \override NoteHead.layer = #999

    %% Draw ledger lines just below noteheads.
    \override LedgerLineSpanner.layer = #998

    %% The staff extensions' continued lines (cnb/continued-lines.ly):
    %% the engraver records the heads, the stencil draws the lines under
    %% LilyPond's own ledgers, which it leaves untouched.
    \consists \cnb-continued-lines-engraver
    \override LedgerLineSpanner.stencil = #cnb:ledger-line-spanner-print


    %% --- STEM PROPERTIES ---

    %% Draw every stem BEHIND the noteheads (997): below NoteHead 999 and
    %% LedgerLineSpanner 998, above the staff lines. A stem has a
    %% thickness, and drawn over a coloured head it hides part of the
    %% head, even at the head's side.
    \override Stem.layer = #997

    %% And draw each stem only outside the outline of every head on it,
    %% so none of it shows inside a true hollow or under a false one; its
    %% extents, and so the spacing, stay LilyPond's (cnb/stems.ly).
    \override Stem.stencil = #cnb:clipped-stem-stencil

    %% Prevent stems from extending beyond the staff for short notes.
    %% (In chromatic notation, the "natural" stem extension rules from
    %% standard notation don't apply because the staff geometry is different.)
    \override Stem.no-stem-extend = ##t

    %% Apply per-note pitch-axis x-offsets AFTER LilyPond's chord
    %% arrangement — from this plain hook, NOT from a positioning-done
    %% wrapper: mutating grobs while that property is being evaluated
    %% segfaults LilyPond 2.24.2 on multi-voice scores (see the X-OFFSET
    %% SUPPORT block in cnb/noteheads.ly). It is a no-op when no note
    %% carries an x-offset.
    %%
    %% Before them, part a chord's close heads when
    %% cnb:collision-semitones is set (cnb/collisions.ly).
    \override Stem.before-line-breaking =
      #(lambda (stem)
         (cnb:arrange-close-heads stem)
         (cnb:apply-note-x-offsets stem))


    %% --- COLLISION THRESHOLDS ---
    %% How close notes can be before LilyPond shifts them horizontally.
    %% cnb:collision-threshold, or, with cnb:collision-semitones set, what
    %% cnb/collisions.ly answers from the heads' semitones. Read when the
    %% score is engraved, so a file that sets either after the engine is
    %% honoured; a score's own override of either property wins.
    \override Stem.note-collision-threshold = #cnb:stem-collision-threshold
    \override NoteCollision.note-collision-threshold =
      #cnb:voice-collision-threshold


    %% --- DOT POSITION CORRECTION ---
    %% Prevent augmentation dots from landing on ledger lines.
    %% LilyPond's built-in avoidance handles staff lines, but not
    %% ledger lines. This callback catches the ledger case.
    \override Dots.before-line-breaking = #cnb:dots-avoid-ledgers
  }
}


%% ---------------------------------------------------------------------------
%%  PAPER SETTINGS
%%  Controls page layout, margins, and vertical spacing between systems.
%% ---------------------------------------------------------------------------

\paper {
  indent = #cnb:indent
  left-margin = #5
  right-margin = #5

  %% Vertical spacing between systems (groups of staves).
  %% basic-distance: ideal distance between system reference points
  %% minimum-distance: hard minimum (systems won't be closer than this)
  %% padding: extra space added around systems
  %% stretchability: how much LilyPond can stretch to fill the page
  system-system-spacing =
    #'((basic-distance . 12)
       (minimum-distance . 8)
       (padding . 4)
       (stretchability . 60))
}
