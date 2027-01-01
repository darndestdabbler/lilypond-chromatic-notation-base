%% The built-in sample sheet of tools/sample_sheet.py: what a notation looks
%% like, on one page. It is included after a notation, whose label, staff
%% and key signature style it reads; \score blocks only, so that any
%% notation the engine accepts can be shown.

#(define sheet-sharps '((0 . 0) (0 . 1/2) (1 . 0) (1 . 1/2) (2 . 0) (3 . 0)
                        (3 . 1/2) (4 . 0) (4 . 1/2) (5 . 0) (5 . 1/2) (6 . 0)))
#(define sheet-flats '((0 . 0) (1 . -1/2) (1 . 0) (2 . -1/2) (2 . 0) (3 . 0)
                       (4 . -1/2) (4 . 0) (5 . -1/2) (5 . 0) (6 . -1/2) (6 . 0)))

%% The notation's range, in semitones from middle C: from the C at or below
%% the lowest staff line to the C at or above the highest. The middle of
%% the staff is the C an octave above middle C. Under a pitch axis the
%% lines do not say their semitones, so the range is the two octaves from
%% middle C.
#(define sheet-range
   (if cnb:get-pitch-staff-position
       '(0 . 24)
       (let ((semitone (lambda (position)
                         (+ 12 (* position 1/2 cnb:semitones-per-staff-space)))))
         (cons (* 12 (floor (/ (semitone (apply min cnb:staff-line-positions)) 12)))
               (* 12 (ceiling (/ (semitone (apply max cnb:staff-line-positions)) 12)))))))

%% A crotchet on each of the semitones, spelled from the table, with a bar
%% line (where a line may break) after every twelve.
#(define (sheet-scale semitones spelling)
   (make-sequential-music
    (append-map
     (lambda (semitone index)
       (let ((note (list-ref spelling (modulo semitone 12))))
         (cons (make-music 'NoteEvent
                 'duration (ly:make-duration 2)
                 'pitch (ly:make-pitch (1- (floor-quotient (+ semitone 12) 12))
                                       (car note) (cdr note)))
               (if (= 11 (modulo index 12)) (list #{ \bar "|" #}) '()))))
     semitones (iota (length semitones)))))

#(define sheet-semitones
   (iota (1+ (- (cdr sheet-range) (car sheet-range))) (car sheet-range)))

%% Small enough for two octaves and a clef on one line.
#(set-global-staff-size 15)

\paper {
  page-breaking = #ly:one-page-breaking
  indent = 0
  short-indent = 0
  ragged-right = ##t
}

\header {
  title = #cnb:notation-label
  tagline = ##f
}

\layout {
  \context {
    \Score
    \omit BarNumber
  }
}

%% A row of examples has no metre and no key signature.
sheetRow = \with {
  \remove "Key_engraver"
  \remove "Time_signature_engraver"
}

\score {
  \new Staff \with \sheetRow {
    \cadenzaOn
    \stemUp #(sheet-scale sheet-semitones sheet-sharps)
    \bar "||" \break
    \stemDown #(sheet-scale (reverse sheet-semitones) sheet-flats)
    \bar "|."
  }
  \header { piece = "The chromatic scale, up and down" }
}

\score {
  \new Staff \with \sheetRow {
    \cadenzaOn
    g'\breve r\breve \bar "|" g'1 r1 \bar "|" g'2 r2 \bar "|"
    g'4 r4 \bar "|" g'8 r8 \bar "|" g'16 r16
    \bar "|."
  }
  \header { piece = "Durations, breve to sixteenth, each with its rest" }
}

\score {
  \new Staff \with \sheetRow {
    \cadenzaOn
    <c' des'>4 <c' d'> <c' es'> <c' e'> <c' f'> <c' fis'>
    <c' g'> <c' as'> <c' a'> <c' bes'> <c' b'> <c' c''>
    \bar "||"
    << { des'4 d' es' e' } \\ { c'4 c' c' c' } >>
    \bar "|."
  }
  \header {
    piece = "Intervals, minor second to octave; the close ones in two voices"
  }
}

#(define (sheet-key name tonic)
   #{ \key #tonic \major $tonic 4 ^\markup \small #name \bar "|"
      #(if (equal? name "B") #{ \break #} (make-music 'Music)) #})

%% The signature of each major key, in the style the notation sets.
$(if (not (eq? 'none (cnb:keysig-resolved-style)))
  #{
    \score {
      \new Staff {
        \omit Staff.TimeSignature
        \cadenzaOn
        \set Staff.printKeyCancellation = ##f
        \set Staff.explicitKeySignatureVisibility = #end-of-line-invisible
        #(make-sequential-music
          (map sheet-key
               '("C" "G" "D" "A" "E" "B" "F♯" "D♭" "A♭" "E♭" "B♭" "F")
               (list #{ c'' #} #{ g' #} #{ d'' #} #{ a' #} #{ e'' #} #{ b' #}
                     #{ fis' #} #{ des'' #} #{ as' #} #{ es'' #} #{ bes' #}
                     #{ f' #})))
      }
      \header { piece = "Key signatures, the major keys" }
    }
  #})

\score {
  \new Staff \relative {
    \key d \major
    \time 4/4
    fis'4 fis g a | a g fis e | d d e fis | fis4. e8 e2 | \break
    fis4 fis g a | a g fis e | d d e fis | e4. d8 d2 \bar "|."
  }
  \header { piece = "Beethoven, Ode to Joy, eight bars" }
}
