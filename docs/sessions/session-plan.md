# Session plan

> **Purpose:** the numbered sessions this repository runs, in order. The
> first two set the project up; everything after them is the work.
> **Workflow:** Full

---

## Sessions

### Session 1: Author or import the solution plan

1. Register.
2. The brief is the prompt this session was started with, or
   `docs/planning/brief.md`: what the solution is — its purpose, who uses
   it, what it must do and what is out of scope, what success looks like,
   and whether a plan or notes already exist. With neither, ask the person
   who started the session for it and write their answer to that path
   before any work. The plan's substance is theirs: do not search
   neighbouring directories for one, and do not draft one from the folder
   name. Before any module is proposed, ask them how production is split:
   what runs separately in production, and which part may talk to the
   database? Offer the default -- an application tier that calls an API
   tier, and only the API tier talks to the database. Then create — or
   import — `docs/planning/solution-plan.md`: the
   objective a reader can act on; the *Production split* they answered;
   the *Handoff artifacts*, what each separately running part is handed
   over as, with the standard command for its form -- for .NET an IIS site
   package (`dotnet publish`) or a Windows Service (a Worker Service
   published for a service host), for Java a runnable jar or a war (`mvn
   package` writing into `{output}`, which `packaging.pack` requires --
   say through a property the POM's jar or war plugin takes as its
   output directory, `-Dhandoff.dir={output}`) or an image (Spring
   Boot's `build-image`), for the database a
   SQL migration script (`dotnet ef migrations script --idempotent`); the
   real form is produced later, and a tutorial produces the easiest one to
   test; the modules, with what each is
   responsible for, the contract each exposes (what must be true going
   in, what is guaranteed coming out, how it fails), the dependency
   direction, the reason for each cut and the cuts deferred — one module
   is a fine answer, and most small solutions are one; and the phases or
   feature areas with their key deliverables, each scoped to a handful of
   focused AI sessions. A repository that already has
   `docs/planning/project-plan.md` amends that file instead.
3. Where the plan has several modules, say in it how each is a project:
   a `.csproj` listed in the root solution file for .NET, or a Maven module
   listed in the parent `pom.xml`, each reaching a sibling by project
   reference -- a `<ProjectReference>`, or a dependency at
   `${project.version}`. The first numbered session, the skeleton, writes
   the projects.

The framework then verifies the work cross-provider, runs the suites as
the run of record and closes the session. These are the framework's,
not steps to plan.

This session writes the plan and nothing else: it creates, edits or
deletes no code, project, build file, test, `dabbler.yaml` suite or
packaging.

**Creates:** `docs/planning/solution-plan.md`. A later revision is just
another plan session that amends the same file.

### Session 2: Challenge the plan, then break it into numbered sessions

1. Register.
2. Read `docs/planning/solution-plan.md` (or `docs/planning/project-plan.md`
   where that is the file this repository keeps its plan in) and challenge
   its cuts: for each
   module, whether it should exist, whether its contract is a promise
   something can prove, and whether the dependency direction hides the
   decisions most likely to change; decide each deferred cut or say why it
   stays deferred. Record the answers in the plan's rationale.
3. Break the plan into numbered sessions appended to this file. Each
   session is a focused unit of
   work one AI coding session can complete: one
   `### Session <N>: <title>` heading, and its steps as a top-level
   ordered list. Step 1 registers the session and the rest are the
   work: cross-provider verification, the run of record and the close
   are the framework's, never steps to plan. Never
   write a step that says "run the tests" without saying which run it
   means. Order sessions so earlier ones unblock later ones — a module
   before the modules that depend on it — and keep at most ~3 work steps
   per session.

   The first numbered session is the skeleton. For .NET it writes the
   solution file and every project the plan names, with their
   references; for Maven or Gradle, the parent build and every module.
   Either way it declares the test suite in `dabbler.yaml` under
   `testing.suites`, even before any tests exist, with `expensive: true`
   where its run is the run of record and a hang limit in its command --
   `dotnet test --blame-hang-timeout 5m`, or Surefire's
   `forkedProcessTimeoutInSeconds` -- so every later run inherits it,
   and adds the architecture test the plan requires -- where only the
   API tier may reach the database, that rule. Later sessions fill the
   modules in and never re-create what the skeleton made.

   Packaging and releases are sessions of their own. Where the plan
   names *Handoff artifacts*, plan one packaging session -- early, with
   project files only, or later -- that writes the `packaging:` block in
   `dabbler.yaml` and does nothing else; its check is `dabbler packaging
   --rehearse`, which runs the pack and pushes nothing. A release is a
   session with no steps, headed `### Session <N>: Release <version> (release:
   <version>)`; propose its version -- patch, minor or major by what the
   sessions it releases change -- for the person to approve with the plan.

The framework then verifies the work cross-provider, runs the suites as
the run of record and closes the session. These are the framework's,
not steps to plan.

This session writes the plan and nothing else: it creates, edits or
deletes no code, project, build file, test, `dabbler.yaml` suite or
packaging.

**Creates:** the numbered session list the rest of this repository runs,
starting with the skeleton session.

> Do NOT hand-author `sessions.json`. The first `session start`
> bootstraps it from this plan — state files are the writers' job.

### Session 3: Make the test tooling portable and gate honestly

Phase E1 of `docs/planning/project-plan.md` §7.5; the skeleton-equivalent
session (§7.7): there is nothing to scaffold, so its skeleton part is the
second suite declaration.

1. Register.
2. In `tools/run_tests.py` and `tools/harvest_svg.py`, reconfigure stdout
   and stderr to UTF-8 (falling back to ASCII where that fails), open every
   file with an explicit `encoding="utf-8"` while keeping the bytes the
   harvests are written with, render with `-dno-point-and-click`, and warn
   (without failing) when `lilypond --version` is not 2.24.x. Make golden
   drift a test failure: before writing a regenerated
   `tests/*.harvested.json`, `run_tests.py` compares it with the tracked
   copy and, when they differ, leaves the tracked file untouched, names the
   differing element ids and properties, and exits non-zero; a new
   `--update-baselines` flag writes the regenerated harvest instead, for an
   intended change. A spec with no tracked harvest yet writes one and
   passes. Prove it by running the engine-integration suite whole, as
   `python tools/run_tests.py` with no `-X utf8` and no environment
   variable set: it passes, and
   `git diff --exit-code -- "tests/*.harvested.json"` shows no change. The
   tracked `tests/*.svg` are re-baselined once, losing their `textedit://`
   links; a second run leaves `git status -- tests` clean.
   Tests for the comparison go in a new `tools/test_run_tests.py` (stdlib
   `unittest`, no LilyPond needed): identical harvests pass, a changed
   property fails naming the element, and `--update-baselines` writes the
   file.
3. Add `tools/run_unit.py`: it runs `lilypond test-unit.ly` with its output
   in an ignored folder (add the folder to `.gitignore`) and a time limit
   on the LilyPond process, parses
   `TEST RESULTS: N passed, M failed`, and exits non-zero on any failure,
   a missing line, a LilyPond error or the time limit. Declare it in
   `dabbler.yaml` as a second suite, `engine-unit`, in `command:` form
   (`python tools/run_unit.py`), covering `cnb/`, `test-unit.ly`,
   `ChromaticNotationBase.ly` and `tools/run_unit.py`. Declare a third
   suite, `engine-tooling`, for the tooling's own tests
   (`command: python -m unittest discover -s tools -p "test_*.py"`,
   `runs_whole: true`, `covers: [tools/]`, `test_roots: [tools]`,
   `test_glob: "test_*.py"`, `test_name: "test_{name}.py"`, so a change to
   `tools/run_tests.py` names `tools/test_run_tests.py`). Drop `-X utf8`
   from the engine-integration suite's command and its comment. Prove it
   by running the engine-unit suite (`python tools/run_unit.py`): it exits
   0 and reports 303 passed.
4. Write `tests/example-notes.json` from `tests/example-notes.harvested.json`,
   pruned to assertions that pin what the score is for, delete
   `tests/TODO.md`, and update the README's test counts and status banner
   to what the two suites now report. Prove it by running the
   engine-integration suite whole: it passes with the new spec counted.

### Session 4: Remove cruft and record LilyPond compatibility

Phase E2 of `docs/planning/project-plan.md` §7.5.

1. Register.
2. Delete `tools/old/` and `tools/to-transition-to-python/` (or move them
   to `docs/archive/` with a short note on what the JSX inspector was),
   stop tracking `tools/__pycache__/*.pyc` (already ignored), and stop
   tracking `test-unit.pdf` and ignore it. Prove nothing depended on them
   by running both suites, engine-integration whole and engine-unit.
3. Mark `docs/planning/configurator-coordination-backlog.md` as closed at
   the top, naming the session sets that resolved it.
4. Render one score (`tests/c-major-scale.ly`) on the newest LilyPond
   stable release and record the result — works, fails (with the first
   error), or untested and why — in the README's Requirements section. No
   engine or tooling change; 2.24.x stays the supported version. On the
   operator's machine LilyPond 2.26.0 is unpacked at
   `D:\lilypond-2.26.0-mingw-x86_64\lilypond-2.26.0\bin\lilypond.exe`
   (checked 2026-10-30: it reports "GNU LilyPond 2.26.0 (running
   Guile 3.0)"). Call it by that full path and never put it on `PATH`,
   where it would displace the 2.24.2 the suites use. Write its output to
   the ignored output folder from session 3 (`-o`), never beside the
   tracked `tests/c-major-scale.svg`. Record any `\version` or
   `convert-ly` warning it prints.

### Session 5: Clean up the guidance and README for 1.0.0

Phase E3 of `docs/planning/project-plan.md` §7.5.

1. Register.
2. Replace the placeholder `docs/planning/lessons-learned.md` with real
   lessons harvested from the `docs/session-sets/*/change-log.md` files, or
   delete it together with `lessons-archive.md` and `project-guidance.md`;
   remove the v1 `ai_router` instructions from whatever is kept.
3. README: status 1.0.0; a "Known limitations" section (LilyPond 2.24.x
   only, tested on Windows, configs are generated by the Configurator,
   clefs and key signatures follow the score); and a "Running the tests"
   section naming the two declared suites, engine-integration
   (`python tools/run_tests.py`) and engine-unit (`python tools/run_unit.py`),
   exactly as `dabbler.yaml` declares them.
4. Add a root `version.json` reading `{ "version": "1.0.0" }`; the release
   session checks its version against it.

### Session 6: Declare the source-archive packaging

1. Register.
2. Write the `packaging:` block in `dabbler.yaml` and nothing else: a
   `pack` with no `push`, whose argv is
   `["git", "archive", "--format=zip", "--output={output}/lilypond-chromatic-notation-base-1.0.0.zip", "HEAD"]`
   — or the same with `{version}` in place of `1.0.0` if the rehearsal
   accepts it (§7.7). Replace the commented example block with it. Its
   check is `dabbler packaging --rehearse`, which runs the pack and pushes
   nothing.

### Session 7: Release 1.0.0 (release: 1.0.0)

### Session 8: Let the test runners choose a LilyPond version

**Why.** 1.0.0 supports LilyPond 2.24.x only, and 2.26 is the current
stable release, so a new user is likely to have it. Measured on
2026-10-31 in a scratch worktree: with the session 9 fixes, every
engine-unit and engine-integration assertion passes on 2.26.0, but 11
of the tracked harvests differ in layout coordinates. Supporting both
versions needs a harvest baseline set per version, and suites that
prove each one. On the operator's machine 2.24.2 is on `PATH` and 2.26.0
is at `D:\lilypond-2.26.0-mingw-x86_64\lilypond-2.26.0\bin\lilypond.exe`,
named by the user environment variable `CNB_LILYPOND_2_26`.

1. Register.
2. Give `tools/run_tests.py` and `tools/run_unit.py` a
   `--lilypond-version X.Y` option. It uses the executable named by
   `CNB_LILYPOND_X_Y` (dots become underscores), or else the `lilypond`
   on `PATH` if its `--version` reports X.Y. Otherwise it exits non-zero
   with a message naming the variable to set. Without the option, both
   behave as today. The supported set is 2.24 and 2.26. The 2.24
   harvest baselines stay at `tests/*.harvested.json`, and 2.26's go in
   `tests/lilypond-2.26/`. For any version other than 2.24, renders go
   to the ignored `out/lilypond-X.Y/`, so the tracked `tests/*.svg`
   are never rewritten by a 2.26 run. For a version outside the
   supported set, warn and skip the drift comparison; assertions still
   run. Replace the "baselined on 2.24" warning with this. Tests in
   `tools/test_run_tests.py` cover: resolution from the variable, from
   `PATH`, and the failure message; the baseline path for 2.24 and for
   2.26; and the unsupported-version skip. Prove it by running the
   engine-tooling suite, then
   `python tools/run_tests.py --lilypond-version 2.24` and
   `python tools/run_unit.py --lilypond-version 2.24`. Both pass, and
   `git status -- tests` is clean.
3. Add `--lilypond-version 2.24` to the engine-integration and
   engine-unit suite commands in `dabbler.yaml`, so the run of record
   names the version it proves.

### Session 9: Make the engine and the harvester work on LilyPond 2.26

1. Register.
2. Fix the three 2.26 breaks found on 2026-10-31:
   - **`duration-length`:** `cnb:duration-category` in `cnb/utils.ly`
     calls `duration-length`, which 2.26 removed in favour of
     `ly:duration->number`, which 2.24 lacks. Pick whichever is defined,
     once at load time and not on every call.
   - **Colours:** 2.26 writes `rgba(R%, G%, B%, 100.0000%)` where 2.24
     wrote `rgb(R%, G%, B%)`, and sometimes `0%` for `0.0000%`.
     `tools/harvest_svg.py` (`extract_color_deep`) normalises an opaque
     `rgba` to the 2.24 `rgb` form, with every component at four
     decimals. A colour that is not opaque keeps its alpha. Test this in
     a new `tools/test_harvest_svg.py`.
   - **Gutter test:** `tests/clef-custom.json` asserts the first
     notehead at an absolute x of 14.762, measured on 2.24. On 2.26 the
     same note sits at 15.349. Restate the assertion so it proves the
     same 1.5-unit gutter on both versions, for example relative to the
     clef's right edge, or against a no-gutter twin spec. Do not widen
     the tolerance.

   Prove nothing changed on 2.24: all three suites pass, and
   `git diff --exit-code -- "tests/*.harvested.json"` shows no drift.
3. Run `python tools/run_tests.py --lilypond-version 2.26 --update-baselines`
   to write `tests/lilypond-2.26/*.harvested.json`. Every spec
   assertion must pass before any baseline is written. Spot-check that
   the coordinate shifts against the 2.24 baselines are consistent
   layout changes, not misplaced glyphs, and record what changed in
   §7.7 of `docs/planning/project-plan.md`. Declare two suites in
   `dabbler.yaml`:
   - `engine-integration-2.26`: `python tools/run_tests.py --lilypond-version 2.26`
   - `engine-unit-2.26`: `python tools/run_unit.py --lilypond-version 2.26`

   Both take the same fields and covers as their 2.24 counterparts.
   Prove it by running both 2.26 suites: they pass, and
   `git status -- tests` shows only the new `tests/lilypond-2.26/`
   files.

### Session 10: Document LilyPond 2.26 support and bump to 1.1.0

1. Register.
2. README:
   - Requirements says LilyPond 2.24.x or 2.26.x. Replace the "2.26 is
     not supported yet" paragraph, and the Known limitations bullet, with
     what was measured.
   - "Running the tests" names all five suites exactly as `dabbler.yaml`
     declares them. Explain `--lilypond-version` and the
     `CNB_LILYPOND_X_Y` variable, and say that a contributor with only
     one version installed runs that version's suites.
3. Set `version.json` to `{ "version": "1.1.0" }`. Add a short
   `CHANGELOG.md` with 1.0.0 (first release) and 1.1.0 (LilyPond 2.26
   support; harvest baselines per version).

### Session 11: Release 1.1.0 (release: 1.1.0)

### Session 12: Engrave durations and dots correctly

**Why.** A whole-repository audit on 2026-11-02
(`docs/planning/audit-2026-11-02.md`; finding IDs below refer to it)
found visible engraving errors that every suite passed:

- `cnb:duration-category` is computed from the full duration length, so
  dots and tuplets change the category (H2).
- It is off by one against the engine's own documented scale in
  `cnb/procedure.ly`: 0 = breve or longer, 1 = whole, 2 = half, 3 = quarter
  or shorter. The scale is also the export spec's, so a Configurator rule
  for minims hollows quarter notes (Configurator audit H4).
- Dots on ledger-line notes land 6–8 staff spaces away (H3).

1. Register.
2. Compute the category from the duration *log* alone, as
   `clamp(log + 1, 0, 3)`. That maps breve → 0, whole → 1, half → 2, and
   quarter or shorter → 3, ignoring dots and the tuplet factor. Update
   every consumer to that scale: `noteheads.ly` (repeat counts must still
   give 2 heads for a half and 4 for a whole), `off-key.ly`, `stems.ly`,
   `stencils.ly` and the cache key. Add unit tests to `test-unit.ly` for
   every duration log from −1 to 4, with and without dots, for triplets,
   and for the cache key.

   Add an integration spec, `tests/duration-rules.ly` plus its `.json`.
   It uses a small config whose procedure gives each category a different
   colour, and engraves a breve, a whole, a half, a quarter, an eighth,
   dotted versions and triplets. It asserts the colour and head count of
   each note.
3. H3: in `cnb/dots.ly`, count the notehead offset once. Add an
   integration spec with dotted notes on and off ledger lines above and
   below the staff, asserting each dot's distance from its notehead.
4. M1: stem attachment uses the config the note was engraved with, not
   the global cache at layout time, so a later `\key` change no longer
   rewrites earlier stems. Add a spec with a key-dependent config and a
   mid-score key change.

   Run all five suites. Where an existing harvest drifts, re-baseline it
   with `--update-baselines` on both versions only after checking that
   every difference is one of these three fixes. Record each re-baselined
   file and why in §7.7 of `docs/planning/project-plan.md`.

### Session 13: The test runner cannot pass a broken render

1. Register.
2. H1: before rendering, `run_tests.py` deletes any earlier output for the
   spec, including tracked `tests/{base}.svg` when rendering in place, so
   it can only harvest what this run wrote. A multi-page render
   (`{base}-1.svg`, `{base}-2.svg`, …) is harvested page by page, or fails
   with a message; it never falls back to a stale file. M5: "No test specs
   found" exits non-zero. L3: without `--lilypond-version`, detect the
   version on `PATH`, and for anything but 2.24 write to
   `out/lilypond-X.Y/` and compare against that version's baselines.
3. M3, L6: drift comparison keys repeated ids by `id` plus occurrence
   index, so an edit to the second `staff-symbol` or a duplicated ledger
   id shows as drift. An absence check passes only for a declared absence,
   never because an expression contains `is None`.
4. M4: verify that the executable named by `CNB_LILYPOND_X_Y` reports X.Y,
   and fail otherwise. L4: add `tools/run_tests.py` and
   `tools/harvest_svg.py` to the engine-unit suites' `covers:`. Each fix
   gets a test in `tools/test_run_tests.py`. Check the result the way the
   audit did, by re-running its probes: the key-signature regression plus
   `\pageBreak`, the edited duplicate ids, and the env var pointed at 2.24.
   Each must now fail.

### Session 14: Harvest what is drawn, and claim only what works

1. Register.
2. M2: `tools/harvest_svg.py` harvests the geometry of `circle`,
   `ellipse`, `polygon`, `polyline` and `text`, plus beam bounding boxes
   and shape hashes, so off-key rings and beams can drift. Add tests in
   `tools/test_harvest_svg.py`. Re-baseline both versions, and confirm the
   only changes are the newly harvested properties.
3. M6: the articulation correction never changes anything, and beam and
   stem compensation never apply on the engine's own staff. Either make
   each one work, with a spec that fails without it, or delete the dead
   code and its README claims. No half measures: what the README
   advertises must be tested.
4. M7, L1, L2: the README reports real counts (assertions, not `_comment`
   markers, for 2.24 and 2.26) and the real project tree;
   `docs/INTEGRATION-TESTING.md` describes per-version baselines and
   `--lilypond-version`; `--generate` refuses to overwrite a tracked
   baseline without `--update-baselines`; and `--keep-svg` works or is
   removed.

### Session 15: A clean public archive, and 1.1.1

1. Register.
2. L5:
   - Add `.gitattributes` `export-ignore` for `.vscode/`, `AGENTS.md`,
     `CLAUDE.md`, `docs/sessions/`, `docs/transcripts/` and
     `docs/planning/`.
   - Re-render any tracked SVG that still carries a
     `textedit://D:/Projects/...` link with `-dno-point-and-click`.
   - Replace the `c:\Users\...` path in the findings file with a
     repository-relative one.
   - Prove it with `dabbler packaging --rehearse`: list the zip, and
     `grep` it for `textedit://`, `D:\` and `Users\`. None may appear.
3. Set `version.json` to `1.1.1`, and add a `CHANGELOG.md` entry. Note
   that duration categories now follow the documented scale, so a
   hand-written config that relied on the old off-by-one numbering must
   change.

### Session 16: Release 1.1.1 (release: 1.1.1)

### Session 17: Stems attached at the notehead centre

**Why.** The operator's second reference notation, 45deg-369 (plan:
`D:\projects\chromatic-notation-musicxml-and-45deg-plan.md`, §3), attaches
every stem at the centre of a 45°-tilted ellipse, so the stem crosses the
head and, on a hollow head, the hole. The toolkit already exports a centre
anchor (`'(0 . 0)`) when the `stem-up` rect's bottom edge and the
`stem-down` rect's top edge sit on the origin, and `cnb:stem-attachment`
passes any point through. Nothing has proved what the engine draws with
it: whether the stem's far end still reaches the standard length past
the head's far edge or shrinks by half a head, and whether the stem is
drawn over the head or hidden under a false-hollow white overlay.

1. Register.
2. Add an integration spec, `tests/stem-centre.ly` plus its `.json`,
   on both versions. Its small config registers one solid and one
   true-hollow ellipse (a 4-semitone head, like Kite) whose attachment
   alist is `(0 . 0)` for all four points, and it engraves stems up and
   down, a minim, a beamed pair and a chord. Assert, per stem: its x is
   the head's centre x; its near end is at the head's centre y; its far
   end is the normal stem length beyond the head's far edge, not beyond
   the centre (lengthen when the anchor is inside the head, never
   shorten); and the stem is visible across a hollow head (draw order
   or `Stem.layer`, and the false-hollow overlay must not cover it).
   Fix what fails. Re-baseline nothing else: if an existing harvest
   drifts, the fix is wrong.
3. README, under the attachment-registration row: the anchor may be
   anywhere, including the centre; what the engine does with length and
   draw order. Note the toolkit rule (rect bottom-centre for up,
   top-centre for down) so a designer can place one.

### Session 18: One include makes any LilyPond score chromatic

**Why.** On 2026-11-04 musicxml2ly output (Frescobaldi's *Import
MusicXML* defaults, `--nd --nrp --npl --no-beaming`) engraved in Kite on
2.24.2 and 2.26.0 with one `\include` added after `\version`: 20 of 20
real scores that musicxml2ly turned into valid LilyPond, and 9 of 9
LilyPond regression files (plan §1.2–1.3). But a plain score renders the
heads at default staff size, small, and clips the instrument names at
the left margin, because `\magnifyStaff #cnb:default-magnify` and
`indent = #cnb:indent` are set by hand in every example score and not by
the engine.

1. Register.
2. Add `cnb/score-defaults.ly`, included by `ChromaticNotationBase.ly`
   unless `cnb:score-defaults` is `#f` before the include: a `\layout`
   that applies `\magnifyStaff #cnb:default-magnify` to every `Staff`,
   and a `\paper` with `indent = #cnb:indent` and whatever else every
   example score sets that a converted score lacks (compare
   `joy-to-the-world.ly`). A score's own `\paper` and `\layout` still win.
   Run both integration suites: a spec that drifts set a different value
   by hand, so that spec opts out with the flag rather than the baseline
   moving. Add a spec `tests/from-musicxml.ly` whose music is the
   committed musicxml2ly output of the Kainhofer file
   `21d-Chords-SchubertStabatMater.xml` with only the include line
   added; assert the magnified staff height and that the system's left
   edge leaves room for the instrument name.
3. README, new section "Starting from MusicXML" before the walkthrough:
   Frescobaldi *File → Import/Export → Import MusicXML* with its default
   boxes (page layout, beaming, rest positions and articulation
   directions all unchecked), the one include line, the engine's
   defaults and the opt-out flag; the three musicxml2ly failures seen on
   real scores (`cresc. = #(make-dynamic-script …)`, note names like
   `fisisisisisis`, the nested-tuplet crash) with the fix for each; and
   MusicFormats `xml2ly` as the fallback converter.

### Session 19: MusicXML smoke tier and the corpus gate

**Why.** The Kainhofer "Unofficial MusicXML test suite" (MIT; the
cuthbertLab fork is at `D:\musicxmlTestSuite-main`) exercises what the
engine touches with files small enough to run on every close. Real
scores (`D:\MusicXML`, 30 MuseScore, Finale and music21 exports, mostly
unlicensed, so never committed) take up to 82 s each and belong to a
gate run before a release. Plan §1.3 is the first corpus table.

1. Register.
2. Vendor the subset into `tests/musicxml/`, with the suite's `LICENSE`
   beside it: pitches (01a–01e), rests (02a–02c), rhythm (03a–03d),
   clefs (12a, 12b), key signatures (13a–13e), chords (21a–21h),
   noteheads (22a–22d), tuplets (23a–23f), grace notes (24a–24h), ties
   and slurs (33b, 33c, 33g, 33i, 33k), multi-part (41a–41d), multi-voice
   (42a, 42b) and lyrics (61a–61k). Not the page-layout, direction or
   notation-marking files. `tools/run_musicxml.py --lilypond-version X.Y`
   finds musicxml2ly beside the chosen `lilypond` (on Windows
   `bin\python.exe bin\musicxml2ly.py`, elsewhere `musicxml2ly` on
   `PATH`; otherwise exit non-zero naming what is missing), converts each
   file with `--nd --nrp --npl --no-beaming`, adds the Kite include,
   engraves to the ignored `out/musicxml/`, and passes a file when both
   exit 0 and the LilyPond log has no `error:` or `programming error`
   line other than those listed for that file in `tests/musicxml/expect.json`.
   A file listed there as a known musicxml2ly defect must still fail,
   and passing is reported as an error, so the list cannot go stale.
   musicxml2ly's own warnings are never failures. Declare the suite
   `engine-musicxml` in `dabbler.yaml` (`expensive`, `whole_at_close`,
   `runs_whole`, covering `cnb/`, `tests/musicxml/` and the tool), and
   its 2.26 twin. Tests in `tools/test_run_musicxml.py` cover
   resolution, the allowlist, the stale-expectation error and a missing
   converter.
3. `tools/run_corpus.py DIR [--max-bytes N] [--lilypond-version X.Y]`
   runs the same pipeline over a directory of real scores and writes
   `docs/runs/corpus-<date>.md`: file, convert exit, engrave exit,
   seconds, musicxml2ly warning count, `-inf` count, pages. It compares
   with the newest earlier table and exits non-zero when a file that
   passed before fails now. Commit plan §1.3 as
   `docs/runs/corpus-2026-11-04.md`, in that format, as the first
   baseline. `docs/INTEGRATION-TESTING.md` names this the step before
   every release session, run on `D:\MusicXML`, and says why the corpus
   itself is not in the repository.

### Session 20: Fix what the corpus found

**Why.** Two defects are the engine's, not musicxml2ly's (plan §1.3):
the plain conversions are clean of both.

1. Register.
2. `programming error: Improbable offset for stencil: -inf staff space`
   appears only with a config, in 5 of 20 scores (Ave Maria, Spring
   Waltz, Arabesque, Ständchen, BWV 140/1), always a multiple of 8, and
   not from cautionary accidentals (those files have none). Reproduce
   from the smallest (Ave Maria, 2 pages, in `D:\MusicXML`), bisect the
   converted score to a minimal spec, fix the stencil, and add the spec
   to `tests/`. Record what the trigger was in the session notes and
   the CHANGELOG.
3. Cautionary and forced accidentals (`gis?`, `c!`) print as
   parenthesised traditional glyphs: `cnb/layout.ly` blanks
   `Accidental.stencil` only, and LilyPond draws cautionary ones with
   the separate `AccidentalCautionary` grob (and suggestions with
   `AccidentalSuggestion`). Suppress those the same way, in the same
   place, and extend the accidentals spec with `?` and `!` notes
   asserting that nothing is drawn. Re-run the corpus gate
   (`tools/run_corpus.py D:\MusicXML`) and commit its table: the `-inf`
   column must be zero everywhere.

### Session 21: Document 1.2.0

1. Register.
2. README: the "Starting from MusicXML" section is final; the test
   section reports the smoke tier's real counts on 2.24 and 2.26 and
   names the corpus gate; the stem-attachment paragraph from session 17.
   `dabbler.yaml`'s header comment describes `engine-musicxml` the way it
   describes the others. `docs/INTEGRATION-TESTING.md` covers
   `run_musicxml.py` and `run_corpus.py`.
3. `CHANGELOG.md` 1.2.0: score defaults now applied by the engine and
   how to opt out (a score that set its own magnification may now be
   magnified twice: say so); `AccidentalCautionary` suppressed; the
   `-inf` stencil fix and its trigger; centre-anchored stems; the
   MusicXML tier and the corpus gate. `version.json` to `1.2.0`.

### Session 22: Work around LilyPond issue 2383 (beam quanting on magnified staves)

**Why.** Three smoke files (24c, 24d, 24e) log `programming error: No
viable beam quanting found. Using unquanted y value.`, and
`tests/musicxml/expect.json` allows it as "engine, not yet triaged". It
is LilyPond's own defect, open upstream since 2012 as
[issue 2383](https://gitlab.com/lilypond/lilypond/-/work_items/2383).
Plain LilyPond logs it whenever `StaffSymbol.staff-space` is about 1.75
or more (`\magnifyStaff #7/4` sets that), the stems point away from the
staff, and the heads sit well outside it: `\new Staff \with {
\magnifyStaff #7/4 } { \grace { a''16 a''16 } e'2 }` on 2.24.2 and 2.26.0.
The cause is in `lily/beam-quanting.cc`. `quant_range_` is computed in
global units, but the quants it filters are in staff spaces, so the
bound is scaled by the staff-space and can rise above every candidate. The
upstream fix goes to LilyPond as a merge request, outside this
repository. It would land in 2.27 or later, not in 2.24 or 2.26, so CNB
needs a workaround. Every CNB staff is magnified, by hand or by
`cnb/score-defaults.ly`. `\override Beam.details.region-size = #4`
(LilyPond's default is 2) makes the quanter generate candidates high
enough to clear the inflated bound. On 2.24 that clears the error.

1. Register.
2. Apply `Beam.details.region-size = #4` where the engine sets its own
   layout (`cnb/layout.ly`), so it holds whether or not a score uses the
   score defaults. Keep it only if all of these hold:
   - the three files engrave without the error on both versions;
   - the integration suites show no harvest drift on either version;
   - the beams it chooses for 24c–24e are no farther from the heads
     than LilyPond's unquanted fallback, measured from the harvested or
     rendered beam and stem ends and stated in the step notes.
   If any of these fails, add nothing to the engine. Instead re-label the
   three entries as LilyPond issue 2383 and go straight to step 3.
3. Remove the three `allow` entries from `tests/musicxml/expect.json`,
   so the smoke tier enforces the workaround (or, without it, re-label
   them as LilyPond issue 2383). Add a CHANGELOG 1.2.0 line. Add a
   README Known Issues entry that links issue 2383 and names the
   workaround and when it can be dropped (a LilyPond release that
   carries the fix).

### Session 23: Release 1.2.0 (release: 1.2.0)

### Session 24: Clefs and key signatures engrave where the Configurator draws them

**Why.** The Configurator's session 34 (2026-11-07) closes every gap between
its preview and the engraving that it can close on its own side. Three
remain that only the engine can close. Its LY export spec 1.3.8 records
them as known divergences (§5.4d, §5.5):

- **A text clef ignores its height.** `'custom` clefs are placed by
  `anchor-semitones`, but `'text` clefs sit at a fixed height of the
  engine's own. The Configurator draws a text clef with its top edge at
  the definition's `anchorSemi`, as it does a glyph.
- **The clef gutter is padded on one side.** `cnb:clef-gutter-semitones`
  adds blank space after the clef only. The Configurator pads both sides
  of the clef by the same amount (`clef.gutter.paddingH`).
- **The key-signature octave under a pitch axis.** With the hook set, the
  engine takes one octave for every key: `cnb:keysig-tonic-octave`, or
  else `middleCPosition`. The Configurator's automatic rule picks, for each
  tonic, the octave whose span from the tonic to the octave above is centred
  on the staff's middle, with ties going up (`CNBKeySignature.tonicSemi`).
  For the Twinline fixture (middle G) the tonics G♯, A, A♯ and B land an
  octave apart.

Every new setting defaults to today's behaviour, so every existing golden
and harvest stays byte-identical.

1. Register.
2. **Text clef anchor.** Add a setting, say `cnb:clef-anchor-semitones`
   (`#f` = today's fixed placement). It puts a `'text` clef's top edge at
   that semitone through the same path a `'custom` clef's `anchor-semitones`
   takes (the hook under an axis, `middleCPosition` otherwise), fractional
   values included. Add an integration spec on both LilyPond versions,
   linear and with the hook, that asserts the label's top edge.
3. **Padding before the clef.** Add a setting, say
   `cnb:clef-gutter-left-semitones` (`#f` = none), that adds blank space
   before the clef, in the same units as `cnb:clef-gutter-semitones`. Add a
   spec asserting the gap on each side.
4. **Key-signature octave per tonic.** Add an automatic mode for
   `cnb:keysig-tonic-octave`, say `'centred`, that picks each key's octave
   as the Configurator's rule does, around the semitone the staff centres
   on: the semitone the hook sends to staff position 0, or the middle line
   on a linear staff. Add a spec on the Twinline geometry checking all
   twelve tonics against the Configurator's choice.
5. README rows for the three settings, and a CHANGELOG line. Write
   `docs/session-sets/024-configurator-gaps/configurator-handoff.md`, in
   the form of the earlier handoffs. It gives each setting's name, default,
   units and measured behaviour, so the Configurator can export them (its
   plan's "Export what engine session 24 adds").

### Session 25: The breve as tied semibreves

**Why.** In repeat mode the semibreve and the breve both engrave as 4
heads (`cnb:build-duration-stencil`, `cnb/stencils.ly`), so the two cannot
be told apart. Doubling to 8 heads for the breve strings too many heads
together. The Configurator's operator prefers a breve written as tied
semibreves (Configurator session 42), and chose (Configurator session 44,
2026-11-10) to keep the breve as one note whose stencil is the composite,
not to split the music into real tied notes. Dots, spacing, the per-pitch
`repeat` field and the duration category the procedure gets all stay as
they are. Configurator session 44 draws the same composite in its preview,
and its engine round trip waits on this session.

This deliberately changes what a breve engraves in repeat mode, so the
goldens and harvests that contain one change.

1. Register.
2. **The composite.** In repeat mode (the config's `repeat` is not `#f`), a
   note of duration log L ≤ −1 (breve −1, longa −2, maxima −3) engraves as
   2^(−L) of today's semibreve stencils (the 4-copy whole-note stencil),
   left to right, 1 staff space apart. Each gap holds
   `(make-tie-stencil (cons x1 0) (cons x2 0) 0.12 DOWN)`, from the left
   group's right edge x1 to the right group's left edge x2, at the head's
   centre line, bowing down, with LilyPond's default height limit (1.0) and
   ratio (0.33). The procedure still gets duration category 0 for all
   three. The stencil cache keeps the longa and the maxima apart from the
   breve. With `repeat` `#f` nothing changes, and whole notes and shorter
   values are unchanged.
3. **Specs.** Add an integration spec on 2.24 and 2.26 asserting the
   engraved width of a breve (2 groups and 1 gap) and a longa (4 groups and
   3 gaps), and that a whole note keeps its width. Regenerate the harvests
   and goldens that contain breves (`tests/duration-rules.ly` among them) on
   both versions. Add a `test-unit.ly` case for the composite's group count
   by duration log.
4. A README line beside the repeat counts, and a CHANGELOG line. Write
   `docs/session-sets/025-breve-tied-semibreves/configurator-handoff.md`, in
   the form of the earlier handoffs. It gives the composite's measured
   geometry for the default Configurator notehead at 4 semitones per staff
   space: each group's width, the gap, the tie's end points, its bow height
   and thickness, and the whole stencil's X and Y extents.

### Session 26: Document 1.3.0

**Why.** A release packs what is on the trunk and never bumps the
version, so `version.json` must read the release's version before the
release session starts (the start of session 27 refuses otherwise). 1.3.0
is a minor release: sessions 24 and 25 add behaviour (three settings, the
breve as tied semibreves) and change no default but the breve's repeat-mode
stencil.

1. Register.
2. `version.json` to `1.3.0`. Confirm the `CHANGELOG.md` 1.3.0 section
   covers sessions 24 and 25, and make the two Configurator handoffs
   (`docs/session-sets/024-configurator-gaps/`,
   `docs/session-sets/025-breve-tied-semibreves/`) name session 27 as the
   release.

### Session 27: Release 1.3.0 (release: 1.3.0)

### Session 28: The breve's tie below the noteheads

**Why.** In the Configurator's session-45 try-out the operator found the
breve's tie wrong (2026-11-11, Configurator session 46): it should be
below the noteheads, not in the gap between the two semibreve groups on
the heads' centre line. Ideally one tie spans from the centre of the first
notehead of the first group to the centre of the last notehead of the last
group. Configurator session 46 draws the same tie in its preview, and its
engine round trip waits on this session.

This changes what a breve (and a longa or maxima) engraves in repeat mode,
so the goldens and harvests that contain one change.

1. Register.
2. **The tie.** In `cnb:build-duration-stencil` (`cnb/stencils.ly`), for
   `groups` above 1, one
   `(make-tie-stencil (cons xa y0) (cons xb y0) 0.12 DOWN)` replaces the
   ties in the gaps: `xa` is the centre of the first head of the first
   group, `xb` the centre of the last head of the last group, and `y0` the
   bottom of the group stencil's Y extent, so the tie runs below the heads
   and curves down as LilyPond's ties under a note do, with LilyPond's
   default height limit (1.0) and ratio (0.33). The groups and the 1 staff
   space gaps between them are unchanged, so the X extent is too. The tie
   stays black (it is added after the head is coloured). With `repeat`
   `#f`, and for whole notes and shorter values, nothing changes.
3. **Specs.** The integration specs on 2.24 and 2.26 assert that the
   breve's and the longa's width are unchanged and give their new lower Y
   extent. Regenerate the harvests and goldens that contain breves on both
   versions, and update the `test-unit.ly` case.
4. A README line beside the repeat counts, a `CHANGELOG.md` 1.3.1 section,
   and `version.json` to `1.3.1`: a patch release, one stencil corrected
   and nothing added. Write
   `docs/session-sets/028-breve-tie-below/configurator-handoff.md`, in the
   form of the earlier handoffs. It gives the measured tie for the default
   Configurator notehead at 4 semitones per staff space (its end points,
   lowest point and thickness, and the whole stencil's X and Y extents) and
   names session 29 as the release.

### Session 29: Release 1.3.1 (release: 1.3.1)

### Session 30: Key signatures from a mark list

**Why.** The Configurator's key-signature designer (its session 47, the
operator-approved design `docs/planning/key-signature-designer-design.md`
§9 in the Configurator repository) lets a designer choose a signature once
for every key: scale notes with their own looks, four stacking rules, gold
stems between the stacks, and the signature on the staff's middle, its
bottom or top line set, or every line set; later, traditional sharps or
flats. The engine's `'chord` style draws only today's two-column stack.
Configurator session 48 computes every other signature as an explicit list
of marks (`CNBKeySignature.marks`), so the engine needs the **mark-list
hook** this repository's backlog §2.3 says such signatures need
(`docs/planning/configurator-coordination-backlog.md`). Configurator
session 49 exports it and its engine round trip waits on this session.

The key's identity is settled: Configurator session 48's probe read, from
real `\key` events with an engraver acknowledging each KeySignature grob,
the context's `tonic` (note name and alteration) and the seven pitch
classes from `keyAlterations`, for F♯ and G♭ major (one set of pitch
classes, two spellings), B♭ major, a key change, the signature repeated at
a system start and a `\transpose`d score.

This adds a style and changes no existing output.

1. Register.
2. **The setting.** `cnb:keysig-style 'marks` and `cnb:keysig-marks`, a
   list with one entry per key. An entry's key is the tonic's note name and
   alteration (as `\key` gives them) and the key's sorted pitch classes, so
   C major and A minor are told apart by their tonic, and F♯ and G♭ major
   by their spelling. An entry gives its **columns** (each one's x offset
   in staff spaces from the signature's start), its **bars** (each one's x,
   its two ends in engine semitones, its colour and thickness in staff
   spaces) and its **marks** (each one's engine semitone, middle C = 0, its
   column, and either `head` with the shape, hollow and colour names
   Section A registers, a sized variant where it has a size, or `sharp` or
   `flat`). Two marks at one semitone in neighbouring columns are a double
   notehead and need nothing of their own. The engine computes no layout:
   the offsets are the Configurator's.
3. **Drawing.** The key-signature engraver draws the entry for the score's
   `\key`: each head through its registered stencil, with each head
   column's ledger lines beneath it, sharps and flats from Emmentaler
   (`accidentals.sharp`, `accidentals.flat`) with no ledgers, and the bars
   beneath the marks. A key change draws the new key's marks and no
   cancelling naturals. A key not in the table draws no signature, and the
   engine warns naming it; it does not fall back to the scale stack.
   `'chord` and `'none` are unchanged.
4. **The space around it.** Measure the space before the signature and
   after its last column with the mark list, for two, three and four
   columns, and give it in the handoff, so the Configurator's preview puts
   the first note where the engraving does (its 0.75, 3.5 and 4.8636 staff
   spaces are measured for `'chord`'s two columns).
5. **Tests.** Unit and integration specs for a key change, an enharmonic
   pair, a transposed score, the signature at each system start, a double
   notehead, three and four columns with their bars, sharps and flats, and
   a key the table lacks; goldens and integration specs on LilyPond 2.24
   and 2.26. Existing goldens stay byte-identical.
6. A README section, a `CHANGELOG.md` 1.4.0 section, and `version.json` to
   `1.4.0`: a minor release, a setting added and no existing output
   changed. Write
   `docs/session-sets/030-keysig-mark-list/configurator-handoff.md`, in the
   form of the earlier handoffs: the format as landed, a worked entry, the
   measured spacing of item 4, and session 31 as the release.

### Session 31: A key's pitch classes with double sharps and flats

**Why.** Session 30 found that `cnb:get-key-pitch-classes`
(`cnb/procedure.ly`) misreads a key with double sharps or flats: `\key
dis \major` gives `(2 2 3 7 7 8 10)`, with repeated pitch classes, in place
of `(0 2 3 5 7 8 10)`. It changes the list in place, replacing every pitch
class equal to a letter's natural one, so an alteration that lands on
another letter's natural pitch class (E♯ on F, F𝄪 on G) can be overwritten
by a later one, depending on the order of `keyAlterations`. Every key with
at most seven sharps or flats happens to read correctly in the order
LilyPond gives (session 30 checked C♯, C♭, F♯ and G♭ major and A♯, A♭ and
G♯ minor from real `\key` events). A key with double sharps or flats is
read wrongly. That reaches the configuration procedure's `key` argument
(and so off-key marks), and a missing key's warning under `'marks`. The
operator asked for the fix before the release.

1. Register.
2. **The fix.** `cnb:get-key-pitch-classes` gives each of the seven
   letters its pitch class from its own alteration (natural when the alist
   has none), `(natural + 2 × alteration) mod 12`, in letter order C to B
   as today, accepting the `((octave . step) . alteration)` form it
   accepts now. No other function changes.
3. **Tests.** `test-unit.ly`'s `cnb:get-key-pitch-classes` group keeps its
   cases and adds D♯ major and its order-reversed alist, a double-flat key
   (F♭ major), C♯ and C♭ major in LilyPond's order and reversed, and
   `cnb:keysig-marks-key` for D♯ major. Every existing golden stays
   byte-identical on LilyPond 2.24 and 2.26 (no existing spec has a
   double-sharp or double-flat key).
4. A line in `CHANGELOG.md`'s unreleased 1.4.0 section. Correct
   `docs/session-sets/030-keysig-mark-list/configurator-handoff.md`: every
   key's pitch classes are now read correctly (D♯ major's warning gives
   `(0 2 3 5 7 8 10)`), and session 32 is the release.

### Session 32: Release 1.4.0 (release: 1.4.0)

### Session 33: Key-signature ledgers from the notation's ledger rules

**Why.** The Configurator's session 49 engine round trip
(`cnb/tests/cnb-lilypond-tests.js`, "mark table (engine)") found that a key
signature's noteheads take their ledger lines from the engine's own rule,
`cnb:notehead-ledgers` (`cnb/keysig.ly`): `cnb:proximity-rule` on the
head's staff position rounded to a whole number. Since the Configurator's
LY spec 1.3.9 §5.7 every export carries the notation's ledgers by pitch,
`cnb:ledgers-by-semitone` (engine semitone, middle C = 0, → ledger staff
positions), and every note's head takes its entry through
`NoteHead.ledger-positions`. The signature does not, so it disagrees with
the notes and with the Configurator's canvas: on the default 4-8 staff the
engraved C-major signature gives B a ledger above the staff and C and D
none, where the notes, and the canvas's signature, give C and D their
in-gap ledgers and B none. This holds for `'chord` and `'marks` alike, and
a ledger past the marks also moves the signature's ink and so the first
note. The operator chose to fix it here rather than copy the engine's rule
into the canvas (Configurator session 49).

1. Register.
2. **The fix.** A key-signature head whose engine semitone has an entry in
   `cnb:ledgers-by-semitone`, when the export defines it, takes exactly
   that entry's ledgers (half staff spaces from the middle line, scaled by
   the magnification as today), none for an empty entry. A head with no
   entry, or a score with no table, keeps today's rule. This covers
   `'chord`'s heads (their semitones from `cnb:keysig-pitches`) and
   `'marks`'s (each mark's `semi`). Lengths, thickness, caps and layering
   are unchanged: 4/3 of the head's width, 0.2 staff spaces, round caps.
   `cnb:ledgers-by-semitone` keeps its format; if the engine needs to read
   it before the export defines it, give it a default of `'()` in
   `cnb/config.ly` and say in the handoff whether the export should `set!`
   rather than `define` it.
3. **Tests.** Unit specs for a signature head with an entry, one with an
   empty entry, one with none (today's rule), and no table at all;
   integration specs for the default 4-8 staff's C major under `'chord` and
   `'marks` (C and D with their in-gap ledgers, B with none). Goldens on
   LilyPond 2.24 and 2.26 without a table stay byte-identical; any golden
   whose score defines the table and whose signature ledgers change is
   named in the handoff.
4. A `CHANGELOG.md` section and `version.json` to `1.4.1`: a patch, the
   signature following the notation's ledger rules that every export
   already carries. Write
   `docs/session-sets/033-keysig-ledgers-by-semitone/configurator-handoff.md`:
   what changed, a worked case, and session 34 as the release.

### Session 34: Release 1.4.1 (release: 1.4.1)

### Session 35: Sized sharps and flats, and the magnification a config sets

**Why.** The Configurator's session 51 draws a traditional signature's
sharps and flats through the mark table, `(semi column sharp)` and
`(semi column flat)`, and the engine draws each one as Emmentaler's glyph at
the staff's size. A sharp is then 3 staff spaces tall. On the default 4-8
staff, at 4 semitones a staff space, that is 12 semitones, an octave, far
too big beside the noteheads (operator, 2026-11-11). Configurator session 52
sizes the signs in semitones, by default the least of the noteheads' mean
height, one staff space and 3 semitones, measured as the gap between the
sharp's bars. It needs the engine to draw a sign at a given scale.

The same session's round trips found that `cnb/score-defaults.ly` reads
`cnb:default-magnify` when the engine is included, before an exported config
`set!`s it. A plain score therefore engraves every staff at 7/4, whatever the
config says. Only a staff that magnifies itself with `\magnifyStaff
#cnb:default-magnify` gets the config's value. This affects every glyph, not
only the signs, and it decides the optical size the signs come from.

1. Register.
2. **Sized signs.** A sign mark takes an optional fourth element, a
   positive number: `(semi column sharp 0.6473)`. The glyph is scaled by it
   about its origin, on both axes (the sharp's centre line or the flat's bowl
   line stays at the semitone's height), before its X extent is centred on
   its column, as today. Without the element, or with 1, a sign draws exactly
   as today. Another value (not a positive number) is a warning naming the
   key, and the sign draws unscaled. The format note in `cnb/config.ly`
   gains the element.
3. **The magnification a config sets.** A staff in a plain score engraves
   at `cnb:default-magnify` as it stands when the score is engraved, so a
   config included after the engine, which `set!`s it, takes effect. A
   staff's own `\magnifyStaff` still wins, `\magnifyStaff` stays idempotent,
   and opting out with `cnb:score-defaults #f` still works. How to get there
   is the engine's choice, for example reading the variable when each staff
   starts rather than when the file is included. The handoff says whether the
   Configurator's round trips can drop the `\magnifyStaff
   #cnb:default-magnify` they now prefix to their music.
4. **Tests.** Unit specs: a sign with no scale, with 1 and with 0.5, whose
   box is half as wide and tall and whose origin stays at the semitone; a
   flat likewise; a bad scale warns. Integration specs: the default 4-8 staff
   in D and B♭ major with scaled signs, and a plain score including a config
   that `set!`s `cnb:default-magnify` to 1 and 5/2, each engraving at that
   magnification. Goldens on LilyPond 2.24 and 2.26 without scaled signs stay
   byte-identical. A golden whose config `set!`s a magnification other than
   7/4 may change; name each one in the handoff.
5. A `CHANGELOG.md` section and `version.json` to `1.5.0`: a minor, since
   the mark table gains a field. Write
   `docs/session-sets/035-sized-signs-and-magnify/configurator-handoff.md`:
   what changed, a worked case for each item, and session 36 as the release.

### Session 36: Release 1.5.0 (release: 1.5.0)

### Session 37: Placed, coloured and layered key-signature marks

**Why.** The Configurator's session 53 designed one model for every key
signature (its `docs/planning/key-signature-designer-design.md` §13), and
its session 54 draws it on the canvas. A mark is a base symbol (a notehead,
Emmentaler's sharp or flat, or an imported shape) and up to two added
symbols, such as a dot with a tail. Each symbol is placed by a reference
point plus an offset, so a one-sided symbol needs no hidden geometry to keep
its dot on its stack. Signs can take a colour. Clairnote's signatures need
all of it: a dot solid on a line and hollow in a space, a tail up for flats
and down for sharps. The mark table's format (engine 1.4.0, sessions 30 and
33; the scale of engine 1.5.0, session 35) keeps its shape and gains fields
(the design's §13.10). The Configurator's session 55 writes them.

1. Register.
2. **Placed marks.** `head`, `symbol`, `sharp` and `flat` marks take an
   optional last element, `(at dx . dy)`, in staff spaces. With it, the
   stencil's origin goes to the column plus `dx` and the semitone's height
   plus `dy`, and its box is not centred on the column. A mark without it is
   placed exactly as today, so every table exported today engraves as
   before. A head's ledgers move with it.
3. **Coloured signs.** A `sharp` or `flat` mark may carry a colour symbol
   after its scale, registered as a head's colour is:
   `(13 1 sharp 0.6473 red-cc0000 (at 0.1 . 0.25))`. A black sign writes no
   colour, and a sign with a colour or `at` writes its scale even when it is
   1, so the elements keep their positions. A sign without a colour draws
   black, as today.
4. **The `symbol` kind.** `(semi column symbol <shape> <cutout> <color>
   [at])` is drawn as `head` is, through the registered stencils, solid or
   hollow by its cutout (`#f` for solid), but takes no ledgers. It serves
   added symbols and any symbol that takes no ledger lines.
5. **Drawing order.** The bars, then every ledger, then the marks in the
   table's order, so the marks layered at one semitone and column (a dot
   and its tail) draw in order and no ledger covers a mark. A mark's ledgers
   come from its `head` only, so a `symbol` beside it adds none.
6. **Tests.** Unit specs for each item: a mark with and without `at`, in x
   and y; a coloured sharp and flat, a black one, and a sign with `at` at
   scale 1; a solid and a hollow `symbol` with no ledgers; a dot and tail
   layered at one semitone; the drawing order. Integration specs on the
   default 4-8 staff in D and B♭ major with placed, coloured and layered
   marks. Goldens and integration specs on LilyPond 2.24 and 2.26; the
   key-change, transposition and system-start tests stay, and every golden
   without the new fields stays byte-identical.
7. A `CHANGELOG.md` section and `version.json` to `1.6.0`: a minor, since
   the mark table gains fields and no existing output changes. Write
   `docs/session-sets/037-placed-keysig-marks/configurator-handoff.md`: what
   changed, a worked case for each item, and session 38 as the release.

### Session 38: Release 1.6.0 (release: 1.6.0)

### Session 39: The repeated noteheads' overlap and the breve's tie

**Why.** In the Configurator's session-57 try-out the operator found the
repeated heads overlap a little too much and the breve's tie, under all
eight heads, a little odd. In its session 58 (2026-11-12) the operator
picked, from mock-ups, an overlap set as a share of each head's own width,
1/3 by default, one fraction for every shape, and a tie from the middle of
the first semibreve group to the middle of the second, as a tie joins two
notes. Today `cnb:multinote-padding` (−0.5 staff spaces) overlaps 58% of the
default Configurator notehead but 37–38% of the Kite and 45deg heads, which
sit on a staff of 3 semitones per staff space. Configurator session 58
draws both in its preview and writes `cnb:multinote-overlap` in repeat
mode; its engine round trip waits on this session.

This changes what a breve (and a longa or maxima) engraves in repeat mode,
so the goldens and harvests that contain one change. The overlap changes
nothing unless it is set.

1. Register.
2. **The overlap.** A new `cnb:multinote-overlap` (`cnb/config.ly`),
   default `#f`, so every export written today engraves as before. When it
   is a number, `cnb:build-duration-stencil` (`cnb/stencils.ly`) puts each
   copy (1 − overlap) times the base stencil's X width after the last, in
   place of `cnb:multinote-padding`, which it then does not read: at 1/3
   each copy starts 2/3 of a head's width after the last. The repeat counts
   (minim 2, semibreve 4, and a breve as two semibreve groups, a longa 4, a
   maxima 8) and the 1 staff space between groups are unchanged.
3. **The tie.** For `groups` above 1, the one
   `(make-tie-stencil (cons xa y0) (cons xb y0) 0.12 DOWN)` runs from the
   centre of the first group's X extent to the centre of the last group's,
   still at `y0`, the bottom of the group stencil's Y extent, with
   LilyPond's default height limit (1.0) and ratio (0.33), and still black.
   With `repeat` `#f`, and for whole notes and shorter values, nothing
   changes.
4. **Specs.** Unit specs: with the overlap `#f` the stencil is as today;
   at 1/3 the minim's and semibreve's widths are (1 + 2/3) and (1 + 3 × 2/3)
   head widths; the breve's tie ends at the two groups' centres and its
   lowest point. Integration specs on 2.24 and 2.26 for an overlap of 1/3
   and for the tie (breve and longa). Regenerate the harvests and goldens
   that change on both versions, and update the `test-unit.ly` case.
5. A README line beside the repeat counts, a `CHANGELOG.md` 1.7.0 section,
   and `version.json` to `1.7.0`: a minor release, since a setting is
   added. Write `docs/session-sets/039-repeat-overlap/configurator-handoff.md`,
   in the form of the earlier handoffs. It gives, for the default
   Configurator notehead at 4 semitones per staff space at an overlap of
   1/3, the measured minim, semibreve and breve widths, and the breve's tie
   (its end points, lowest point and thickness, and the whole stencil's X
   and Y extents), and names session 40 as the release.

### Session 40: Release 1.7.0 (release: 1.7.0)

### Session 41: The dozenal clef sized about the middle line

**Why.** In the Configurator's session-57 try-out the operator found the
clefs too big, as the sharps and flats were, and asked that a clef's height
be adjustable without the clef leaving its pitch. In its session 59
(2026-11-13) the operator picked, from mock-ups, an automatic size that
follows the staff as the signs' does (LilyPond's size with each staff space
drawn as the least of the noteheads' mean height, one staff space and 3
semitones: 68% of LilyPond's size on the default Configurator staff of 4
semitones per staff space), each clef scaled about an anchor point; the
dozenal clef's is its middle, on the staff's middle line. A glyph clef needs
nothing new: the Configurator registers its top and height. The dozenal
clef does: `cnb:clef-size-semitones` already sets its height, but its
vertical offsets stay fixed, so a numeral of another height leaves its
place. Configurator session 59 writes `cnb:clef-size-semitones` for the
dozenal clef; its engine round trip waits on this session.

Nothing changes unless `cnb:clef-size-semitones` is set with the dozenal
clef, so every export written today engraves as before.

1. Register.
2. **The size about the middle line.** In `cnb/clefs.ly`, when
   `cnb:clef-size-semitones` is a number, the dozenal numeral's vertical
   offsets (`cnb:build-dozenal-clef-stencil`'s −0.5 translate of the left
   digit, and the engraver's −1 staff-space `Y-offset` for the
   `'dozenal` style) are multiplied by its target height divided by 3
   staff spaces, so the numeral is scaled about the middle line: at a
   height of H staff spaces its top is 1.4418 × H/3 and its bottom
   −1.5582 × H/3 staff spaces from the middle line. With `#f`, or at
   exactly 3 staff spaces, it engraves as today. The `'text` style is
   unchanged.
3. **Specs.** Unit specs: with the size `#f` the stencil and offset are as
   today; at a size of 8.172 semitones on a staff of 4 semitones per staff
   space (2.043 staff spaces) the numeral's top and bottom are the values
   above. Integration specs on LilyPond 2.24 and 2.26 for a dozenal clef at
   a set size. Regenerate the harvests and goldens that change on both
   versions (none is expected).
4. A README line beside the clef settings, a `CHANGELOG.md` 1.8.0 section,
   and `version.json` to `1.8.0`: a minor release, since a setting gains a
   behaviour. Write
   `docs/session-sets/041-dozenal-clef-size/configurator-handoff.md`, in the
   form of the earlier handoffs. It gives the dozenal numeral's measured top,
   bottom and width at 3 staff spaces and at the Configurator's automatic
   size on its default staff (8.172 semitones, 2.043 staff spaces), and
   names session 42 as the release.

### Session 42: Release 1.8.0 (release: 1.8.0)

### Session 43: A repeated minim's stem on one of its noteheads

**Why.** In the Configurator's session-69 try-out (2026-11-14) the operator
found that a repeated minim's stem misses its noteheads. With a centred
stem, as on the Configurator tutorial's diamonds, it stops in the notch
where the two heads meet, in the air. `cnb:stem-attachment`
(`cnb/stems.ly`) hands LilyPond the head's attachment point, and LilyPond
reads it across the whole stencil, which in repeat mode is the group of
heads, so the point lands at the same share of the group as of one head.
The operator's engravings show what reads right
(`JoyToTheWorld-denici.svg`, Kite 4-369: the last note's up stem stands on
the first of its two heads; `JoyToTheWorld.svg`, Oval 2-3579: on the right
edge of the last), and from their study of stem placements they proposed
the rule: the stem attaches to one head of the group, as a single head's
stem does, the last head when the stem is up and the first when it is
down. Configurator session 72 settles, from mock-ups, where a centred stem
goes (by the same rule, or a side chosen once) and writes a brief for this
session in its `docs/planning/`; its preview draws the rule and its export
writes the setting below. Its engine round trip, in its session 73, waits
on this session's release.

Nothing changes unless the setting is set, so every export written today
engraves as before.

**The name (2026-11-14).** Configurator session 72 had not yet run, so no
brief was written; by the operator's decision of 2026-11-14 the engine
named the setting `cnb:multinote-stem-on-head`, a boolean, with a centred
stem following the same rule (no side chosen once). Configurator session
72 writes this name and value.

1. Register.
2. **The setting.** A new variable in `cnb/config.ly`,
   `cnb:multinote-stem-on-head` (see above), default `#f` (today's
   placement). When
   it is set, `cnb:stem-attachment` maps the head's attachment point onto
   one head of a repeated group rather than across the group: for a group
   of n copies, each (1 − overlap) head widths after the last
   (`cnb:build-duration-stencil`, `cnb/stencils.ly`; or
   `cnb:multinote-padding` when the overlap is `#f`), the point's x is the
   head's own relative x placed on the chosen head and rewritten relative
   to the group's X extent; its y is unchanged. A single head (`repeat`
   `#f`, or a crotchet) is unchanged. Semibreves and longer have no stem.
3. **Specs.** Unit specs: with the setting `#f` the attachment is as today;
   set, a minim group's up and down points, for a side stem and a centred
   one, at overlaps 1/3 and `#f`, are the values the rule gives. Integration
   specs on LilyPond 2.24 and 2.26: the stem of a repeated minim, up and
   down, on its chosen head. Regenerate the harvests and goldens that
   change on both versions (none is expected, since the default is `#f`).
4. A README line beside the stem attachment, a `CHANGELOG.md` 1.9.0
   section, and `version.json` to `1.9.0`: a minor release, since a
   setting is added. Write
   `docs/session-sets/043-repeat-minim-stem/configurator-handoff.md`, in
   the form of the earlier handoffs. It gives, for the default Configurator
   notehead at 4 semitones per staff space, Kite 4-369 and the tutorial's
   diamonds, at an overlap of 1/3, each repeated minim's measured stem
   x and ends, up and down, and names session 44 as the release.

### Session 44: Release 1.9.0 (release: 1.9.0)

### Session 45: The breve in shape mode, a double notehead or two tied semibreves

**Why.** The Configurator's Noteheads step gains three designs
(Configurator session 74, 2026-11-17; its
`docs/planning/notehead-duration-design.md`, B.i, sections 1 and 6.3). In
one, B.i (*hollows*), the designer's own notehead shows duration by fill,
in shape mode (`(repeat . #f)`, one head a note): a crotchet solid with a
stem, a minim hollow with a stem, a semibreve hollow without one. For the
breve the designer chooses a double notehead (two copies of the hollow
head, overlapping as a repeated minim's two heads do) or two tied
semibreves (two hollow heads 1 staff space apart, tied below from the
middle of the first to the middle of the second, as engine 1.7.0 ties a
repeat-mode breve's two groups). Today a shape-mode breve engraves as one
head, so neither reaches the engraving. The brief is the Configurator's
`docs/planning/shape-mode-breve-brief.md`; this session follows it.
Configurator session 76 draws and exports the setting, and its engine round
trip waits on this session's release: on engine 1.9.0 the variable is
unbound and LilyPond stops.

Nothing changes unless the setting is set, so every export written today
engraves as before.

1. Register.
2. **The setting.** A new `cnb:breve-style` (`cnb/config.ly`), a symbol,
   `'single` by default (one head, as today), `'double` or `'tied`. It is
   read only for a breve itself (duration log -1) whose resolved notehead
   has `(repeat . #f)`. In repeat mode a breve stays two tied groups of
   four whatever the setting, and a shape-mode longa or maxima stays one
   head. Any other value draws as `'single` with a warning naming
   `cnb:breve-style` and the value. (The brief asks for an error, "as the
   engine's other style settings do"; the engine's settings warn and fall
   back, and none stops LilyPond, so by the operator's decision of
   2026-11-18 this follows the engine.) A longa or maxima engraved in
   shape mode, under any style, gives one warning a run, not one a note:
   it draws as the breve's one head, so it reads shorter than it is
   (backlog section 7,
   `docs/planning/configurator-coordination-backlog.md`). The warning
   changes no output.
3. **`'double`.** In `cnb/stencils.ly`, two copies of the notehead's
   stencil, its cutout and colour included, the second starting
   (1 - overlap) x w after the first, w one head's X width and the overlap
   `cnb:multinote-overlap`; when that is `#f`, the copies are
   w + `cnb:multinote-padding` apart, as repeat mode spaces them. No tie.
4. **`'tied`.** Two copies of the stencil, the second's left edge 1 staff
   space after the first's right edge, and one
   `(make-tie-stencil (cons xa y0) (cons xb y0) 0.12 DOWN)`, xa and xb the
   two heads' centres and y0 the bottom of the head's Y extent, added
   after the head is coloured, so it stays black, as the repeat-mode
   breve's tie is.
5. **One note.** The breve stays one NoteHead grob, and only its stencil
   changes, as in repeat mode: dots, spacing, ledgers (each head's
   `cnb:ledgers-by-semitone` entry, 1.5 times the whole stencil's width, as
   LilyPond sizes them) and the per-pitch fields behave as for any
   notehead. A shape's reference point (the `-ref` registrations) moves
   both heads, and the tie runs below the moved heads. The stencil cache
   keeps the three styles apart from each other and from repeat mode.
   Stems are untouched (a breve has none).
6. **Specs.** Unit specs (`test-unit.ly`): `'single` is the base stencil;
   `'double` and `'tied` have the widths, head positions and tie ends the
   rules give, at overlaps 1/3, 0.25 and `#f`; repeat mode, a shape-mode
   semibreve and a shape-mode longa are as today under each style; an
   unknown symbol draws as `'single`; a shape-mode longa warns once, and
   a repeat-mode one does not. Integration specs on LilyPond 2.24
   and 2.26, both styles, on the default notehead (`crotchet-minim`,
   4 semitones a staff space, the 4-8 staff) and the tutorial's diamond
   (2 semitones a staff space, the 3-5-7-9 staff; the diamond path is in
   `tests/stem-repeat-minim.ly`): each head's box, fill and colour, with
   the tutorial's red on C sharp and black elsewhere; the tie black; a
   breve on a ledger (C and D on the 4-8 staff, B and C sharp on the
   3-5-7-9) with its ledgers where `cnb:ledgers-by-semitone` puts them
   and 1.5 times the whole width long; a dotted breve's dot after the
   whole stencil. Every existing golden and harvest stays byte-identical
   on both versions.
7. A README line beside the breve and a row in the settings table, a
   `CHANGELOG.md` 1.10.0 section, and `version.json` to `1.10.0`: a minor
   release, since a setting is added. Write
   `docs/session-sets/045-shape-mode-breve/configurator-handoff.md`, in the
   form of the earlier handoffs. It gives, measured on 2.24.2 and 2.26.0
   at an overlap of 1/3, for each of the two notations and each style, the
   figures of the brief's table (the head's width and height; the
   `'double` width and heads' centres; the `'tied` width, the tie's ends,
   its bow and lowest ink, and the height from the top of the heads to the
   tie's ink) beside the preview's figures from the brief, says where the
   two differ, gives the ledgers and the dot as measured, and names
   session 46 as the release.

### Session 46: Release 1.10.0 (release: 1.10.0)

### Session 47: The README, with example scores and its place among the four projects

**Why.** The README describes the engine as the last of a three-tool
pipeline, and says nothing of the purpose the tools share or of the fourth
project, the Chromatic Notation Trainer. It shows no engraved music at
all: a reader must install LilyPond to learn what the engine draws. Its
status line still says 1.2.0, with test counts measured on 2026-11-11,
while `version.json` says 1.10.0. The operator asked for a session that
updates it (2026-12-03), as Configurator session 86 does for that
repository: the context that the engine is one of four projects meant to
make custom chromatic notations easier to create and to help people learn
them, and PDFs of public domain scores engraved by the engine with a
variety of noteheads: *Joy to the World*, an excerpt from *Für Elise*, and
the operator's Liszt excerpt, brought up to the present engine in the
colour-blind-safe scheme (rose, sky blue, black). Release version
proposed: none of its own, since no engine behaviour changes; it goes out
with the next release.

1. Register.
2. **The configs.** A new `examples/` folder holds the Configurator's four
   reference notations as it exports them today, copied byte for byte from
   its `cnb/fixtures/` (`kite-4-369-export-baseline.ly`,
   `oval-3-3579-export-baseline.ly`, `oval-3-48-export-baseline.ly`,
   `oval-4-369-export-baseline.ly`, at
   `d:\Projects\chromatic-notation-configurator`) under the names
   `kite-4-369.ly`, `oval-3-3579.ly`, `oval-3-48.ly` and `oval-4-369.ly`.
   `examples/README.md` names the Configurator commit they come from. The
   root's `kite-4-369-from-configurator.ly` is an earlier export that the
   golden specs render, and it stays as it is.
3. **The music.** Three public domain pieces, each written once as music
   only (`examples/music/*.ily`: no include, no colour, no staff size, no
   `\magnifyStaff`, since `cnb/score-defaults.ly` sets those), with a
   header comment naming the composer, the bars and the source:
   - *Joy to the World* (Watts and Mason), the melody of the root's
     `joy-to-the-world.ly`;
   - *Für Elise* (Beethoven, WoO 59), the opening through bar 8 with its
     upbeat, on two staves, transcribed in this session from a public
     domain edition that the header names, not copied from another
     engraver's LilyPond source unless that source is itself public
     domain;
   - Liszt's Hungarian Rhapsody No. 2, bars 345–348, from the operator's
     `C:\Users\denmi\OneDrive\Documents\Music\LilyPond\HungarianRhapsody2Excerpt.ly`.
     That file includes a config written by hand before the procedure
     model (`Kite-4-369-Notation.ly`), sets the engine's label variables
     before the include and magnifies each staff itself. The notes, the
     ottava, the dynamics and the bar number stay; the rest goes, and the
     accidental tweaks go if they change nothing in the engraving.
4. **The scores.** One thin file for each engraving, which includes one
   config and one piece and sets the title, the composer and the
   notation's name: *Joy to the World* in all four notations, so that one
   melody can be compared across them; the Liszt in Kite 4-369 and
   Oval-3-3579; *Für Elise* in Oval-3-48 and Oval-4-369. Eight scores,
   each notation used at least twice. The Kite scores use sky blue, rose
   and black (`#50b4e9`, `#cc79a7`, black), the Kite export's own palette;
   if the copied export's primary palette is another, the score sets
   `cnb:use-accessible-colors` before the include. Each oval score uses
   its export's palette as exported, and `examples/README.md` says which
   that is.
5. **The builder.** `tools/build_examples.py --lilypond-version X.Y`
   engraves every `examples/*.ly` score with the repository root on
   LilyPond's include path (the exports include `ChromaticNotationBase.ly`
   by name), and fails on a non-zero exit or an `error:` or
   `programming error` line in the log, as `tools/run_musicxml.py` does.
   By default it writes to the ignored `out/examples/lilypond-X.Y/`.
   `--write` puts the PDFs in `examples/pdf/` and a cropped PNG of each
   score's first system in `docs/images/examples/`. Its tests are
   `tools/test_build_examples.py`. Two suites in `dabbler.yaml`,
   `engine-examples` (2.24) and `engine-examples-2.26`, run it without
   `--write`, cover `examples/` and are `expensive` and `whole_at_close`,
   as the MusicXML tier is, so an example that stops engraving on a later
   engine fails a session. A PDF carries its creation date, so no suite
   compares the committed PDFs; they are engraved once in this session
   with LilyPond 2.24.2, and `examples/README.md` gives the command that
   makes them again.
6. **The README: the four projects.** In place of *Three-Tool Pipeline*,
   a section near the top: why the projects exist (conventional notation
   is built around the diatonic scale; people have proposed chromatic
   notations for a long time, and the Music Notation Project collects
   them), and the four projects, each with what it does and its
   repository, in the words of Configurator session 86 so the READMEs
   agree: the Inkscape Music Glyph Toolkit, the Chromatic Notation
   Configurator, this engine, and the Chromatic Notation Trainer (a work
   in progress, which reads the same configuration and drills a student a
   bar or two at a time). The tools are separate, each usable by itself,
   and are not a pipeline (operator, 2026-12-03: a processing pipeline was
   the first idea, and the tools ended up separate). The boxed diagram
   and the word *pipeline* go, here and wherever else the README uses it
   (the walkthrough's opening, the status line). In their place, a short
   account of the files that pass between the tools: the Toolkit's SVG
   into the Configurator, the Configurator's `.ly` config into this
   engine, and the same configuration into the Trainer. What each tool
   knows and does not know, which the diagram's boxes carried, stays as
   prose or a table. One line points to the container repository, which
   links to the three tools that build a notation, if it is public by
   then; it is not counted as a project. The
   operator's blog-post draft, `D:\the-notion-of-a-new-notation.md`, is
   the source for the purpose; the README states facts, and links to the
   post only if it is published by then. *Related Projects* gains the
   Trainer's row. If Configurator session 86 has landed, its wording for
   the purpose and the four descriptions is the reference; if not, this
   plan's is. On the pipeline, this plan's is the reference either way.
7. **The README: the examples.** An *Examples* section directly after the
   opening: the first system of *Joy to the World* in each of the four
   notations, one picture of the Liszt and one of *Für Elise*, each with
   alt text that says what it shows and a link to its PDF and its source,
   and a sentence on reading them (what a chromatic staff is, and what
   the shapes and colours carry in each notation). *Quick Start* and the
   walkthrough point to `examples/` for a complete score.
8. **The README: the rest, against the engine at 1.10.0.** The status
   line (the version, and the unit, integration and MusicXML counts as
   this session's runs give them, with the date), *What CNB Provides*,
   Requirements, Quick Start, the settings table against
   `cnb/config.ly`, Project Structure (with `examples/` and the new tool),
   Running the tests (the two new suites), Known limitations and Known
   Issues. Each section is made accurate, and gains detail only where a
   newcomer would need it. Each stale claim found is listed in the
   session's notes.
9. A link check: every relative link and anchor in `README.md` and
   `examples/README.md` resolves, and every picture's file exists.

**Non-goals.** No change to `cnb/`, to `ChromaticNotationBase.ly`, or to
any existing score, spec, golden or harvest: every one stays byte for
byte. No new notation is designed here, and no export is edited by hand.
No change to the other projects' READMEs. No `CHANGELOG.md` entry and no
`version.json` change, since nothing is released.

### Session 48: The staff extensions, continued lines beyond the staff

**Why.** On a staff whose lines come in one group per octave (4-369's
3 6 9, 3-48's 4 8, 3-3579's 3 5 7 9), a note beyond the staff is read by
where it falls in the next group. The Configurator's design (its
`docs/planning/lines-beyond-the-staff-design.md`, approved 2026-12-12)
continues the staff's own lines beyond it, as the staff itself shown where
it is needed: the staff line's thickness and colour, square ends, and one
line across the neighbouring notes that need it, as Dodeka and Muto draw
them. Today the export hands those lines to LilyPond as ledgers through
`cnb:ledgers-by-semitone`, one per head, 0.2 staff spaces thick and 1.5
head widths long, never joined, and `LedgerLineSpanner` cannot draw them
otherwise. The brief is the Configurator's
`docs/planning/ledger-group-lines-brief.md` (completed in its session 93,
marked ready to send); this session follows it. Configurator session 96
exports the new table and settings and holds the engraving to its preview;
it waits on this session's release: on engine 1.10.0 the variables are
unbound and LilyPond stops. Release version proposed: **1.11.0**, a minor
version, since settings are added and nothing that sets none of them
changes.

1. Register.
2. **The settings** (`cnb/config.ly`), as the brief's table gives them:
   `cnb:continued-lines-by-semitone`, `'()` by default, keyed by engine
   semitone as `cnb:ledgers-by-semitone` is, each entry a list of staff
   positions (half staff spaces from the middle line);
   `cnb:continued-line-thickness` and `cnb:continued-line-color`, `#f` by
   default (the staff line's, live); `cnb:continued-line-length`, 2 (an
   isolated line's length in notehead widths); `cnb:continued-line-join`,
   `#t`. A malformed value warns naming the variable and falls back to the
   default, as the engine's other settings do.
3. **What the engine draws.** The `LedgerLineSpanner` stencil is replaced,
   as the brief's *How* says: on each system's piece, the heads grouped by
   note column, the columns in order; at each height, a run of
   neighbouring columns that all take the line drawn as one line, from
   half a head width before the first head's left edge to half after the
   last's right edge (2 head widths for a column alone, a chord's heads
   either side of the stem included); heights joined independently. A run
   breaks at a column with no note in any voice, at a column that does not
   take the line, at a clef or key change, a double or final bar and a
   system break; it does not break at an ordinary bar line, an accidental
   or between voices; no distance cap. Each line takes the staff line's
   thickness (the `StaffSymbol`'s, so `\magnifyStaff` and
   `StaffSymbol.thickness` follow) and colour unless set, with square
   ends. With join off, each column's own line of the isolated length,
   shortened where neighbours would touch as LilyPond shortens
   neighbouring ledgers. The lines' vertical extent is reserved in layout.
   The gap ledgers (`cnb:ledgers-by-semitone`) are drawn as today, and the
   key signature's marks keep their ledgers as today. If the native
   collector does not hand the spanner every head the rules need, a
   staff-level grob of the engine's own takes its place (the brief).
4. **Nothing else changes.** With `'()` and the four style settings at
   their defaults every score engraves byte for byte as engine 1.10.0
   does: every existing golden and harvest stays byte-identical on 2.24
   and 2.26. Under a pitch axis nothing changes.
5. **Specs.** Unit specs (`test-unit.ly`) for each setting's default,
   validation and fallback. Integration specs on LilyPond 2.24 and 2.26,
   the tables built from the Configurator's
   `cnb/fixtures/lines-beyond-the-staff.json` (its per-pitch `continued`
   and `gapLedgers`, at its default settings) for Kite 4-369, Oval-3-48
   and Oval-3-3579: a single note on every engine semitone from −39 to 48,
   each line's height, thickness and length, continued lines and gap
   ledgers (3-48's C, 3-3579's B and C♯) where the tables put them; 3-48's
   B at −1 with its gap ledger and a continued line together (the
   fixture's `gapLedgersHold` false); chords in the next group; a run of
   eighths and sixteenths; each break and non-break of item 3; a styled
   staff line copied; the vertical extent reserved against a staff close
   below; join off, and a custom thickness, colour and length. The
   figures at `cnb:default-magnify` 1, 7/4 and 5/2 and under
   `\magnifyStaff`.
6. A README row for each setting in the settings table and a line on the
   staff extensions, a `CHANGELOG.md` 1.11.0 section, and `version.json`
   to `1.11.0`. Write
   `docs/session-sets/048-continued-lines/configurator-handoff.md`, in the
   form of the earlier handoffs: what was measured, on 2.24.2 and 2.26.0,
   beside the brief's *figures to measure* table (head width, isolated
   line, ledger, staff positions), where the engraving differs from them,
   and session 49 as the release.

**Non-goals.** No rule of the engine's own for which lines a note takes:
the tables say so. No dash pattern (staff lines have none today). No change
to the key signature's marks, stems, the ledgers' own thickness and length,
or the examples.

### Session 49: Release 1.11.0 (release: 1.11.0)

### Session 50: Stems behind the noteheads

**Why.** The operator's consultation of 2026-12-19 (in the Trainer)
engraved Joy to the World in a new notation, Oval-4-48: 4-semitone ovals
in three colours on the 4-8 staff, the hollows white-filled. It read best
with each stem drawn behind its notehead, and the operator asked for both.
False hollows are a setting already (`cnb:false-hollow`). The stem's layer
is not: `cnb/layout.ly` sets `Stem.layer` to 1000, above the heads at 999,
so that a stem anchored at a head's centre is seen (session 17), and the
consultation's trial overrode it to 997 in the score. This session makes
it a setting. The Configurator's sessions 99 and 101 export it and make
Oval-4-48 its fifth reference notation; they wait on the release
(session 52): on engine 1.11.0 the variable is unbound and LilyPond stops.
Release version proposed: **1.12.0**, a minor version, since a setting is
added and nothing that leaves it unset changes.

1. Register.
2. **The setting** (`cnb/config.ly`): `cnb:stems-behind-heads`, `#f` by
   default, documented beside `cnb:false-hollow`. A value that is not a
   boolean warns naming the variable and falls back to the default, as the
   engine's other settings do.
3. **What the engine draws** (`cnb/layout.ly`). With the setting `#t`, a
   note's stem is drawn under its notehead and under a false hollow's
   white overlay, on a layer below the heads' and the ledgers' (the trial
   used 997) and above the staff lines. With `#f` it is drawn at 1000 as
   today. The setting is read when the score is engraved, so a file that
   sets it after including the engine is honoured. A repeated minim's stem
   on one of its heads (`cnb:multinote-stem-on-head`), a chord's stem and
   a beamed note's stem follow the same rule. Flags, beams, the key
   signature's marks, the stem's attachment, length and thickness do not
   change. A stem anchored at a head's centre is then hidden by its head;
   the README says so, and that the setting is meant for stems anchored at
   a head's edge.
4. **Nothing else changes.** With the setting unset every score engraves
   byte for byte as engine 1.11.0 does: every existing golden and harvest
   stays byte-identical on 2.24 and 2.26.
5. **Specs.** Unit specs (`test-unit.ly`) for the default, the validation
   and the fallback. An integration spec, `tests/stems-behind-heads.ly`,
   on LilyPond 2.24 and 2.26: solid and hollow heads, in true-hollow and
   false-hollow mode, stems up and down, a chord, a beamed run and a
   repeated minim, the stem found before its head in the engraved output's
   drawing order with the setting on and after it with the setting off;
   and no stem's position, length or thickness differing between the two.
6. A README row for the setting in the settings table, a `CHANGELOG.md`
   1.12.0 section, and `version.json` to `1.12.0`. Write
   `docs/session-sets/050-stems-behind-heads/configurator-handoff.md`, in
   the form of the earlier handoffs: the variable, its values, what was
   checked on 2.24.2 and 2.26.0, and session 52 as the release.

**Non-goals.** No Oval-4-48 example score or notation file here: the
examples take their notation files from the Configurator's exports, and
the Configurator exports this setting only from its 1.4.0. A later
session, not yet numbered, adds `examples/notations/oval-4-48.ly`, Joy to
the World in it and its README picture once that release is out. No
change to the default layer, to stems under a pitch axis, or to the key
signature's marks.

**Tests.** Suites `engine-unit`, `engine-unit-2.26`, `engine-integration`
and `engine-integration-2.26`, whole; `engine-examples` and
`engine-examples-2.26`, the examples byte for byte as before.

### Session 51: The time signature's size and placement

**Why.** The same consultation (the operator, 2026-12-19): on Oval-4-48
the time signature is LilyPond's own, its two digits filling the staff
from the lowest line to the highest and centred on the middle, heavy
beside the 4-semitone heads. Clairnote sets it otherwise
(`clairnote.ly`, `cn-time-signature-grob-callback`): the digits keep
their size on a staff compressed to three quarters, so they stand about
two thirds of the staff high, and a `Y-offset` moves them down, into the
lower octave. The engine sets neither: nothing in `cnb/` overrides
`TimeSignature`. The consultation's trial set
`TimeSignature.font-size` to −3.5 and `Y-offset` to −0.7 in the score and
the operator asked for the size and the placement as settings, as the
clef has them (`cnb:clef-size-semitones`). The Configurator's session 100
edits, previews and exports them. Part of **1.12.0**.

1. Register.
2. **The settings** (`cnb/config.ly`), in semitones as the clef's are:
   `cnb:time-signature-size-semitones`, the height of the whole
   signature, both digits, `#f` by default (LilyPond's own size); and
   `cnb:time-signature-centre-semitones`, the height of the signature's
   centre above the staff's middle, negative below it, `#f` by default
   (LilyPond's own placement). A value that is not a number or `#f`, or a
   size that is not positive, warns naming the variable and falls back to
   the default.
3. **What the engine draws.** With a size set, the time signature is
   scaled so that its two digits together span that many semitones, and
   with a centre set, it is moved so that its centre stands at that
   height; each alone works. Both follow `cnb:default-magnify` and
   `\magnifyStaff`, as the clef's size does, and hold on every staff of a
   score and at a time change in mid-line. A single-digit signature and a
   common-time or cut-time sign are scaled and placed by the same rule,
   the size being the height the two-digit signature would take. The
   space the signature takes in the line follows its drawn width, so a
   smaller one sets the first note nearer.
4. **Nothing else changes.** With both unset every score engraves byte
   for byte as engine 1.11.0 does: every existing golden and harvest stays
   byte-identical on 2.24 and 2.26.
5. **Specs.** Unit specs (`test-unit.ly`) for each setting's default,
   validation and fallback. An integration spec,
   `tests/time-signature-size-placement.ly`, on LilyPond 2.24 and 2.26:
   2/4, 3/4, 6/8 and 12/8 measured (the test ids already name a time
   signature `ts-{measure}`), the signature's height and centre within
   0.001 staff spaces of the settings, for a size alone, a centre alone
   and both; on the 4-8 and the 3-6-9 staves; at `cnb:default-magnify` 1,
   7/4 and 5/2 and under `\magnifyStaff`; a time change in mid-line; and
   the first note's distance smaller with a smaller signature.
6. A README row for each setting, a line in `CHANGELOG.md`'s 1.12.0
   section, and the handoff
   (`docs/session-sets/051-time-signature/configurator-handoff.md`): the
   variables, what a size and a centre of 0 mean, what was measured on
   2.24.2 and 2.26.0, and session 52 as the release.

**Non-goals.** No new digits or signs: LilyPond's own glyphs, scaled. No
horizontal placement or padding settings. No change to the clef or the
key signature. No example score.

**Tests.** Suites `engine-unit`, `engine-unit-2.26`, `engine-integration`
and `engine-integration-2.26`, whole; `engine-examples` and
`engine-examples-2.26`, the examples byte for byte as before.

### Session 52: Release 1.12.0 (release: 1.12.0)

The framework packs and publishes what is on the trunk.

### Session 53: The stem's place, two attachment sets for one notehead

**Why.** The operator's consultation of 2026-12-21 and 2026-12-22 (in
the Trainer, with Sol's and Argon's advice) rebuilt the sample notations'
noteheads and settled that a stem's place, in the middle of the notehead
or at its side, is a choice within a notation, not a notation of its own:
the Inkscape toolkit names the stems it places (`stem-up-side`,
`stem-down-side`, `stem-up-middle`, `stem-down-middle`), the
Configurator carries both sets and exports both, and one line of the
exported file chooses. Today an attachment record holds one set
(`cnb:register-attachment!`, `cnb/procedure.ly`; `cnb:stem-attachment`,
`cnb/stems.ly`), so a second place means a second file. The minim points
stay, as optional (the operator, 2026-12-21). Release version proposed:
**1.13.0**, a minor version, since settings are added; session 54
changes what every score draws, and says so.

1. Register.
2. **The record** (`cnb/procedure.ly`, `cnb/noteheads.ly`). An attachment
   record keeps `crotchet-up` and `crotchet-down` and may leave out
   `minim-up` and `minim-down`, each then read as its crotchet point. It
   may carry `place`, `'middle` or `'side`, naming where its points are,
   and `other`, a record of the same four keys for the other place. A
   record written for an earlier engine, with neither, reads as today.
   `cnb:register-attachment!` warns once, naming the attachment and the
   key, for a `place` that is neither symbol, an `other` without a
   `place`, or an `other` missing a crotchet point, and reads the record
   without the faulty part.
3. **The setting** (`cnb/config.ly`): `cnb:stem-place`, `#f` by default
   (each record's own points), or `'middle` or `'side`. Set, a notehead
   whose record has that place, as its own or as its `other`, takes those
   points; a record without that place keeps its own, so a notation with
   one shape that has a single set still engraves. A value that is none
   of the three warns naming the variable and reads as `#f`. It is read
   when the score is engraved, as `cnb:stems-behind-heads` is.
4. **What follows the place** (`cnb/stems.ly`): the stem's attachment on
   a single head, a chord, a beamed note, and a repeated minim across its
   group or on one of its heads (`cnb:multinote-stem-on-head`). The stem's
   length and thickness, flags and beams do not change; a key signature's
   marks have no stems and are untouched.
5. **Nothing else changes.** With the setting unset and no record carrying
   the new keys, every score engraves byte for byte as engine 1.12.0
   does: every existing golden and harvest stays byte-identical on 2.24
   and 2.26.
6. **Specs.** Unit specs (`test-unit.ly`): a record with both sets, with
   one, without minim points; each warning; the setting's default,
   validation and fallback. An integration spec, `tests/stem-place.ly`,
   on LilyPond 2.24 and 2.26: one notehead with both sets engraved with
   the setting unset, `'middle` and `'side`, stems up and down, crotchet
   and minim, a chord, a beamed run and a repeated minim; each stem's
   attachment within 0.001 staff spaces of the set's point; a shape with
   one set beside it, unmoved by the setting.
7. A README row for the setting and a paragraph on the record's new keys,
   a `CHANGELOG.md` 1.13.0 section, and
   `docs/session-sets/053-stem-place/configurator-handoff.md`, in the
   form of the earlier handoffs: the record, the setting, the fallbacks,
   what was measured on 2.24.2 and 2.26.0, and session 55 as the release.

**Non-goals.** No stem drawn at both places. No place per pitch class or
per duration: one setting for the score. No change to the layer a stem
is drawn on (session 54). No example score.

**Tests.** Suites `engine-unit`, `engine-unit-2.26`, `engine-integration`
and `engine-integration-2.26`, whole; `engine-examples` and
`engine-examples-2.26`, the examples byte for byte as before.

### Session 54: Every stem behind its notehead and clipped to it, and the false hollow's colour

**Why.** The same consultation. The operator: a stem is always drawn
behind its notehead, with no setting, since a stem has a thickness and,
drawn over a coloured head, hides part of it even at the side. Session
50 made that a setting, `cnb:stems-behind-heads`, `#f` by default; this
session makes it the rule. Behind is not enough for a stem in the middle
of a true hollow, or for a chord's stem passing behind the hollow heads
below its end: it shows through the hollow (Sol and Argon, 2026-12-21).
So the stem is also clipped to the outside of every notehead it passes,
which the operator approved. And a false hollow is filled with the
page's colour, not always white, for a score set on a tinted page. Part
of **1.13.0**.

1. Register.
2. **Always behind** (`cnb/stems.ly`, `cnb/layout.ly`). `Stem.layer` is
   997 in every score, under the noteheads and the ledgers and over the
   staff lines. `cnb:stems-behind-heads` stays bound, so a file exported
   by Configurator 1.4.0 that sets it still compiles, and is no longer
   read; its entry in `cnb/config.ly` and the README says it is retired
   and that every stem is behind.
3. **Clipped to the notehead.** A stem is drawn only where it lies outside
   the outline of every notehead on it: its own head, each head of a
   chord, each head of a repeated minim's group. The outline is the
   shape's outer path as it is drawn (sized, magnified, moved by a shape's
   reference point), whatever the hollow mode, so nothing of the stem
   shows inside a true hollow or under a false one. Only the stem's
   drawing changes: its extent, its attachment, its length, and the
   spacing, beams and flags that depend on them are as before. A stem
   that would be wholly inside its heads draws nothing and warns nothing.
   A conventional LilyPond notehead, where the engine draws none of its
   own, is left as LilyPond draws it.
4. **The false hollow's colour** (`cnb/config.ly`, `cnb/stencils.ly`,
   `cnb/keysig.ly`): `cnb:false-hollow-color`, `"#ffffff"` by default, a
   colour written as the registered colours are. It fills a false
   hollow's overlay on a notehead and on a key signature's mark. A value
   that is not such a colour warns naming the variable and reads as
   white.
5. **What changes in the goldens.** Every score with a stem changes in
   its drawing order and, where a stem crossed a head, in the stem's
   drawn shape; no position, extent or spacing changes. The goldens and
   harvests are regenerated on 2.24 and 2.26 and the report says which
   changed and that none moved: a check over the old and the new
   harvests holds every grob's position and extent to the old within
   0.001 staff spaces. `tests/stems-behind-heads.ly` (session 50) is
   rewritten to hold the stem before its head whether the old setting is
   `#t`, `#f` or unset.
6. **Specs.** An integration spec, `tests/stem-clipped.ly`, on 2.24 and
   2.26: a middle stem and a side stem on a solid head, a true-hollow
   head and a false-hollow head, up and down; a chord of four heads, two
   of them hollow, the stem passing behind three; a beamed run; a
   repeated minim; a sized and a magnified head; each stem's drawn
   pieces lying outside every head's outline within 0.001 staff spaces
   and together covering the rest of the stem. Unit specs for the
   colour's default, validation and fallback, and an integration check
   of the overlay's colour.
7. README: the stems section and the settings table; `CHANGELOG.md`'s
   1.13.0 section, saying that every score's stems now draw behind the
   heads; `version.json` to `1.13.0`; and
   `docs/session-sets/054-stems-clipped/configurator-handoff.md`: the
   rule, the retired variable, the colour setting, and session 55 as the
   release.

**Non-goals.** No clipping of beams, flags, ledgers or staff lines. No
setting to draw a stem over its head again. No change to true and false
hollows beyond the overlay's colour. No new example notations: the
examples take their notation files from the Configurator's exports, and
a later session, not yet numbered, replaces them with the nine sample
notations once Configurator 1.5.0 is out.

**Tests.** Suites `engine-unit`, `engine-unit-2.26`, `engine-integration`
and `engine-integration-2.26`, whole; `engine-examples` and
`engine-examples-2.26`, whole, their goldens regenerated in this session
and named in its report.

### Session 55: Release 1.13.0 (release: 1.13.0)

The framework packs and publishes what is on the trunk.

### Session 56: Heads that just touch, in one column

**Why.** The operator, 2026-12-24, planning a sheet of each of the nine
sample notations (a chromatic scale, then minor and major thirds;
Configurator session 112): a notation's heads are sized so that two a
given interval apart just touch, a minor third on Oval-3-369, a major
third on Oval-4-48, a whole tone on Oval-2-3579, and a chord of that
interval should stack its heads in one column, as two heads a third
apart do on a conventional staff, while heads closer than that part.
Today it does so on Oval-4-369 and Oval-3-3579 only. The Configurator
measured two causes on engine 1.13.0 (its session 107, recorded in its
plan under *Heads that just touch, in one column*):

- `cnb:collision-threshold` has no effect from an exported file.
  `cnb/layout.ly` reads it into `Stem.note-collision-threshold` and
  `NoteCollision.note-collision-threshold` when the engine is included,
  before the export sets it, so every score engraves with the default 2.
  Read live, the 1 that Oval-2-3579 and Oval-3-48 already export stacks
  their heads and still parts closer ones.
- LilyPond compares whole staff positions, half staff spaces. On a
  staff of 3 semitones to the staff space a semitone is a third of a
  staff space, so on Oval-3-369 and Oval-4-48 no threshold stacks heads
  the notation's own interval apart and parts heads a semitone closer.
  The engine needs a comparison of its own, in semitones.

Part of **1.14.0**, a minor version: one setting is new, and one that
was never read from an export now is.

1. Register.
2. **The threshold read live** (`cnb/layout.ly`, `cnb/score-defaults.ly`).
   `cnb:collision-threshold` is read when each score's contexts start,
   as session 35 made `cnb:default-magnify`, so a value set after the
   include takes effect, in a plain score and in one with its own
   `\layout`. A score's own override of either property still wins. The
   report names every golden and example this changes, each one a file
   that sets the variable after the include.
3. **The comparison in semitones** (`cnb/config.ly`, and where the
   investigation of step 4 puts it): `cnb:collision-semitones`, `#f` by
   default, or a positive number. With a number, two heads on one stem,
   and two heads of different voices in one note column's collision,
   stay in one column when their pitches are that many semitones apart
   or more, and part, the upper to the right of an up stem and to the
   left of a down stem as LilyPond parts a second, when they are closer.
   The distance is the heads' pitches in semitones, exact, never a
   rounded staff position; under a pitch axis it is the distance between
   their axis positions, in axis units. `#f` keeps LilyPond's comparison
   and `cnb:collision-threshold`, so every score without the setting
   engraves as before. With a number `cnb:collision-threshold` is not
   read. A value that is not `#f` or a positive number warns naming the
   variable and reads as `#f`.
4. **How it is done is found first**, and written into the report before
   the code: LilyPond arranges a chord's heads in
   `Stem::calc_positioning_done` from its rounded staff positions and
   its threshold (the engine's set 008 handoff, §3), and voices in
   `NoteCollision`. Candidates are a threshold computed for each stem
   from its own heads' semitones, where one value serves the stem, and
   the engine's own arrangement after LilyPond's, as the pitch axis's
   x-offsets are applied (`cnb:apply-note-x-offsets`, from a plain
   `before-line-breaking` hook, never from inside `positioning-done`,
   which crashes 2.24.2 on scores of several voices). Whichever is
   taken, the stem, its flag, the ledgers, the continued lines, the dots
   and the accidentals follow the heads as they do for a parted second
   today, and a repeated minim's group counts as one head at its pitch.
   **Heads that overlap in one column** (the operator, 2026-12-24). The
   number may be less than the heads' height: 3 on a notation whose
   heads are 4 semitones tall stacks its minor thirds, each head
   overlapping the one below, as two neighbouring heads of one stack of
   a notehead key signature already do. That is supported, not warned
   about. The overlap is drawn as the key signature draws it
   (`cnb:keysig-markup-list`, `cnb:keysig-marks-layers`: the marks from
   the lowest up, each added over the last): the higher head over the
   lower, whole, its false hollow's overlay covering what it covers of
   the head below, whatever the stem's direction and in every voice. The
   session measures the key signature's order first and follows what it
   finds, and a spec holds a chord's order to a signature's. The stem
   stays clipped to the outside of every head (session 54).
   If no way holds on both 2.24 and 2.26, the session stops with what it
   measured and the setting is not added.
5. **Specs.** Unit specs for the default, validation and fallback. An
   integration spec, `tests/heads-that-touch.ly`, on 2.24 and 2.26, on
   staffs of 2, 3 and 4 semitones to the staff space: chords a
   semitone, a whole tone, a minor third and a major third apart, stem
   up and stem down, with the setting at 2, 3 and 4 and unset; a chord
   of three and of four heads, some at the interval and some closer; two
   voices; a beamed run; a repeated minim and a semibreve; a sized head
   and a magnified staff; a pitch-axis staff; heads 4 semitones tall
   with the setting at 3 and at 2, solid, true hollow and false hollow,
   in chords of two, three and four, up and down and in two voices,
   each head drawn after the one below it, as the same notes are in a
   notehead key signature. Each holds which heads
   share a column and where the parted ones stand, within 0.001 staff
   spaces, and that with the setting unset every position is as on
   1.13.0. A spec holds a threshold set after the include to its effect.
6. README: the settings table and a short section on chords of close
   notes; `CHANGELOG.md`'s 1.14.0 section, saying that an exported
   `cnb:collision-threshold` now takes effect, which changes the
   engraving of a file that set it to anything but 2; `version.json` to
   `1.14.0`; and
   `docs/session-sets/056-heads-that-touch/configurator-handoff.md`: both
   changes, the setting's units and default, the order overlapping heads
   are drawn in, what a chord looks like on
   each of the nine notations at its own interval, and session 57 as
   the release.

**Non-goals.** No change to how far a parted head moves, or to
LilyPond's arrangement of a second on a conventional staff. No change to
accidental or dot placement beyond following the heads. No new example
notations (the later session session 54 names still replaces them). No
change to the Configurator: its session 111 exports the setting once
1.14.0 is out.

**Tests.** Suites `engine-unit`, `engine-unit-2.26`, `engine-integration`
and `engine-integration-2.26`, whole; `engine-examples` and
`engine-examples-2.26`, whole, any golden step 2 changes regenerated in
this session and named in its report.

### Session 57: What session 56 left, before the release

**Why.** The operator, 2026-12-24: fix what needs fixing before 1.14.0.
Session 56 closed with one wrong sentence in the README, specs narrower
than its plan, and two faults of the integration runner that cost it two
refusals. Part of **1.14.0**; nothing in `cnb/` changes.

1. Register.
2. **README**, *Chords of close notes*: it reads as if the upper of two
   close heads stood on the right in two voices too. On one stem the upper
   head stands on the right; in two voices the up stem's head stands on
   the left and the down stem's on the right, as
   `docs/session-sets/056-heads-that-touch/configurator-handoff.md` §4
   says. That handoff names session 58 as the release.
3. **The specs' stems** (`tests/heads-that-touch-music.ily`): session 56
   asked for stems up and down on staffs of 2, 3 and 4 at every setting,
   and the shared chord stands one way on each. `\touchChords` gives it
   both ways on all three, in the renders at 3, 2, 4 and unset, each head
   held within 0.001 staff spaces on 2.24 and 2.26. The unset render is
   compared with engine 1.13.0's again. Only the `heads-that-touch`
   goldens change.
4. **The integration runner** (`tools/run_tests.py`), each with a test in
   `tools/test_run_tests.py`:
   - It deletes `x-2.svg` before rendering `x.ly`, as an old page of it,
     even when `x-2.ly` is a spec of its own. A file whose own `.ly`
     stands beside the input is no page of it, and is neither deleted nor
     counted.
   - LilyPond 2.24.2 rarely dies with an access violation (exit
     3221225477) on any score, with engine 1.13.0's too (session 56's
     report). A render that ends so is tried once more, and the run says
     so. A second crash fails, and any other failure is never retried.

**Non-goals.** No change to the engine or to a setting. No retry in the
other suites' runners.

**Tests.** Suites `engine-tooling`, `engine-integration` and
`engine-integration-2.26`, whole, and the others as the close runs them.

### Session 58: Release 1.14.0 (release: 1.14.0)

The framework packs and publishes what is on the trunk.

---

## 1.15.0: used by hand or by an AI, and open to contributors (sessions 59–62)

From the operator's consultation of 2027-01-01, held in the Trainer with a
survey of the four repositories. The operator wants each of the four tools
usable in two ways: by a person working in the application, and by an AI
that works from published formats, documents and commands. And the four
are to be a community's: people contribute, or clone them and make
something better. What the survey found here: a score engraves from the
command line with stock LilyPond, and the examples are good; but no
command takes a notation and shows what it looks like
(`tools/build_examples.py` engraves only the fixed examples, and
overwrites the committed pictures with `--write`); the copy of the export
spec here (`docs/CNB-LY-EXPORT-SPEC-v1_2.md`) leaves out more than twenty
settings the README documents; the README's status says 1.10.0 where
`version.json` says 1.14.0, and it is one page of 760 lines for the user
and the maintainer alike; there is no guide for an AI, no CONTRIBUTING, no
CI, and `AGENTS.md` tells a visitor's AI that it is the orchestrator.
Proposed as **1.15.0**, a minor version: a tool and documents are added
and nothing in `cnb/` changes. The toolkit's sessions 19–22, the
Configurator's 116–123 and the Trainer's 141–146 are the same work in
those repositories; session 60 here waits for the Configurator's session
120, and the Trainer's session 143, the page that joins the four, waits
for this release.

### Session 59: A sample sheet for any notation

**Why.** A designer, or an AI working for one, has a notation's
LilyPond file and wants to see it: the scale, the accidentals, the
chords, the clef and the key signatures, on one page, before engraving a
piece. Today that takes writing a score by hand. The Configurator's
`render --engrave` (its session 117) calls this. No release: session 62
publishes.

1. Register.
2. **`tools/sample_sheet.py <notation.ly>`**, with `--out <folder>`
   (default the ignored `out/sample-sheet/`), `--format png|svg|pdf`
   (default `png`), `--lilypond-version` as the other tools take it, and
   `--music <file.ily>` to engrave a piece of the designer's in place of
   the built-in one. It writes a small score that includes the engine
   and the notation, with the repository root on the include path, and
   engraves it. The built-in sheet, `tools/sample-sheet-music.ily`,
   shows: the chromatic scale over the notation's range, up and down
   stems; each duration from the breve to the sixteenth, with a rest;
   the intervals from a minor second to an octave as chords, and the
   close ones in two voices; each key signature style the notation sets;
   and eight bars of a tune. It prints the files it wrote, and exits 1
   with LilyPond's own lines on an error or a `programming error`.
   Nothing under `examples/` or `docs/images/` is written.
3. **From MusicXML, in one command.** `--musicxml <file>` converts with
   the `musicxml2ly` beside the chosen LilyPond, with the options
   `tools/run_musicxml.py` uses, adds the notation's include, and
   engraves it, so the README's four hand steps are one.
4. The README's *Quick Start* gains the command, with the picture it
   makes for Kite 4-369, in `docs/images/`.

**Non-goals.** No change to the engine. No reading of the Configurator's
JSON: its own command exports it. No comparison of the sheet with a
golden: a picture is looked at.

**Tests.** `tools/test_sample_sheet.py` (suite `engine-tooling`): the
score it writes for each of `examples/notations/`, the arguments, the
refusals. A new step in `engine-examples` and `engine-examples-2.26`
engraves the sheet for each example notation and fails on an error line.
Suites `engine-tooling`, `engine-examples` and `engine-examples-2.26`,
whole.

### Session 60: The guide for a person, the guide for an AI, one spec

**Why.** The README serves the user and the maintainer on one page and
its status is four versions old; the export spec kept here misleads
whoever follows it; and an AI has no page written for it. Waits for the
Configurator's session 120, which writes the one export spec. No
release.

1. Register.
2. **The README, for the user.** It opens with what the engine is, the
   two ways to use it, the three companions and the page on the
   Trainer's site that joins the four; then *Requirements*, *Quick
   Start* with the sample sheet, the walkthrough, and the reference
   (*Configuration Model*, *Registration API*, *Engine Settings*). Its
   status says the version `version.json` says, held by a test. What is
   a maintainer's (the suites, the corpus gate, the goldens) moves to
   `docs/maintaining.md`, linked, nothing lost. That a score outside the
   repository needs `-I <the engine's folder>` is said where the first
   score is engraved.
3. **The export spec.** `docs/CNB-LY-EXPORT-SPEC-v1_2.md` becomes a
   short page that names the one document in the Configurator's
   repository (`docs/CNB-LY-EXPORT-SPEC.md` there, its address in full)
   and says that the README's reference is the engine's own account of
   what it reads. A test compares the settings the README's reference
   names with those `cnb/` reads, so the reference cannot fall behind
   again.
4. **Using the engine with an AI**, `docs/using-with-ai.md`: what to
   give the AI (the README's reference, `examples/README.md`, the
   example scores and notations, this page, by their addresses); the
   loop (get the notation's `.ly` from the Configurator's command or its
   Export button; write the music as LilyPond, or convert MusicXML;
   engrave with the command given in full for PNG, SVG and PDF; read
   LilyPond's log; correct; look at the picture); what the engine does
   not do yet, from the README's *Known limitations*; three prompts that
   work (a sample sheet, a tune typed in, a MusicXML file), each run in
   the session with its output kept under `examples/`; and that it is
   tested on Windows, with what is known of the others.
5. **`examples/README.md`** says for each score which notation, which
   piece and which features it shows, and that the notations in
   `examples/notations/` are the Configurator's exports of its reference
   notations, with the address of each one's JSON there.

**Non-goals.** No change to `cnb/`. No new example piece.

**Tests.** `tools/test_docs.py` (suite `engine-tooling`): the status
equals `version.json`; every link and picture in the README, the two
guides and `examples/README.md` leads somewhere; every setting `cnb/`
reads is named in the reference. Suites `engine-tooling`,
`engine-examples` and `engine-examples-2.26`, whole.

### Session 61: Contributing, CI, and version 1.15.0

**Why.** Nothing tells a person how to contribute, how the maintainer
would have the work done, or that the code may be cloned and taken
elsewhere; no test runs on a pull request; and a visitor's AI that opens
the repository reads `AGENTS.md` and takes itself for the orchestrator.
No release: session 62 publishes.

**Before it starts**, the operator: turns GitHub Discussions on for the
repository; gives the address the Code of Conduct names for reports; and
confirms or changes the rule for outside pull requests proposed in
step 2.

1. Register.
2. **`CONTRIBUTING.md`, modelled on the Music Glyph Toolkit's**
   (`CONTRIBUTING.md` in
   `https://github.com/darndestdabbler/inkscape-music-glyph-toolkit`,
   beside this repository as `../inkscape-music-glyph-toolkit`), from
   the operator's consultations of 2027-01-01: the same opening
   sentence of what the page says, the same linked list of its
   sections, and the same sections in the same order, each written for
   this engine. Where the toolkit's wording fits, it is kept, so the
   two pages read as one maintainer's.
   - **Where to ask, and where to report.** A question, or help getting
     started: Discussions. A fault or an idea: an issue, and a fault
     says which LilyPond version, which operating system, which
     notation, and a small score that shows it. A security fault:
     privately, as `SECURITY.md` says. Everyone keeps the Code of
     Conduct.
   - **The licence: CC0 1.0.** A contribution is given to the public
     domain; anyone may clone the code and build something else from
     it, with no permission asked and none needed, and a fork does not
     have to come back. How that stands beside LilyPond's GPL, as the
     README says it, in the place of the toolkit's note on `inkex`.
   - **Setting up.** LilyPond 2.24 and 2.26, Python, git, the clone,
     and the `CNB_LILYPOND_X_Y` variables that say where each LilyPond
     is.
   - **Running the tests.** A table of every suite `dabbler.yaml`
     names under `testing.suites`: the suite, what it covers, and its
     command. It says which one CI runs (`engine-tooling`) and that the
     LilyPond suites are run on the maintainer's machine, their goldens
     being engraved on Windows, so a contributor runs what their own
     LilyPond allows and the maintainer runs the rest. A test holds the
     table to `dabbler.yaml`.
   - **Adding a test.** A tool's tests are in the file named after it
     (`tools/sample_sheet.py`, `tools/test_sample_sheet.py`); a new
     function gets a test there, a changed one has its tests updated, a
     removed one takes its tests with it. How to add a spec, and how to
     accept a changed baseline when the change to the engraving is
     meant. A spec is not named with a number suffix beside another of
     the same name.
   - **How the maintainer would have the work done.** The maintainer
     **strongly prefers** that a contributor work with
     dabbler-ai-orchestration
     (`https://github.com/darndestdabbler/dabbler-ai-orchestration`), or
     with something equivalent, which is anything that ensures three
     things, set out as the toolkit's page numbers them: that all work
     is cross-verified by another AI agent, one that did not write it;
     that all work is covered by automated tests; and that all work is
     sufficiently documented, for the person who uses the engine and
     for the next person who changes it. `AGENTS.md`, `dabbler.yaml` and
     `docs/sessions/` are how this repository is already set up for it.
     It is a strong preference and not a condition: a pull request made
     another way is still read. The maintainer is happy to help any
     developer get started with dabbler-ai-orchestration, and the page
     says where to ask (Discussions).
   - **A pull request from outside**, the **proposed rule**: it is
     opened against `main`, and the template asks how the change was
     cross-verified, which tests cover it and what documents it; CI
     runs the tooling suite, and the maintainer runs the LilyPond suites
     on both versions; the maintainer reviews it and merges it between
     sessions, never in the middle of one; and a change too large to
     review in one reading is asked for in parts. A change to what the
     engine engraves also says so in `CHANGELOG.md` and in the README's
     reference.
   - **A short map of `cnb/`** for a newcomer, last: the one section
     the toolkit's page has no counterpart for.
3. **`CODE_OF_CONDUCT.md`**, the Contributor Covenant 2.1, with the
   operator's address for reports. **`SECURITY.md`**, short.
4. **`.github/`**: issue forms for a fault (the LilyPond version, the
   operating system, the notation and a small score) and for an idea; a
   pull request template, which asks how the change was cross-verified,
   which tests cover it and what documents it; and a workflow that runs
   the tooling suite on
   every pull request and every push to `main`. The LilyPond suites stay
   on the maintainer's machine, their goldens being engraved on Windows;
   `CONTRIBUTING.md` says so.
5. **`AGENTS.md`, outside the managed fence**, and `CLAUDE.md`'s tail: a
   paragraph for an AI that was not started by Dabbler. It is not the
   orchestrator; to engrave a score it reads `docs/using-with-ai.md`; to
   contribute it reads `CONTRIBUTING.md`, whose three things asked of
   the work hold for it too. The check is that
   `dabbler bootstrap` leaves the paragraph where it is.
6. **`CHANGELOG.md`** under 1.15.0: the sample sheet, the guides, the
   spec's pointer and the community files, and that the engine engraves
   as 1.14.0 does. `version.json` says 1.15.0.

**Non-goals.** No change to `cnb/`. No GitHub Release page: a clone is
how the engine is installed, and the README says so.

**Tests.** The workflow's command is the suite's own, compared by a test
with `dabbler.yaml`, and so are the suites and commands in
`CONTRIBUTING.md`'s table. Every suite, whole, as before a release.

### Session 62: Release 1.15.0 (release: 1.15.0)

The framework packs and publishes what is on the trunk.

**After it:** the Configurator's `render --engrave` and the Trainer's
session 143 may name this release.

---

## After 1.15.0: upkeep (session 63)

From the operator's request of 2027-01-01, after session 61's first CI
runs.

### Session 63: The CI workflow's actions, at their current versions

**Why.** Every CI run carries GitHub's warning that
`actions/checkout@v4` and `actions/setup-python@v5` target Node.js 20,
which is deprecated, and are forced to run on Node.js 24. The runs pass
today; they stop passing when GitHub drops the workaround. No release:
nothing a user of the engine receives changes.

1. Register.
2. **`.github/workflows/tests.yml`**: `actions/checkout` and
   `actions/setup-python` move to their current major versions, `v7` of
   each on 2027-01-01, both of which run on Node.js 24. Read each
   action's release notes from the version used now to the new one, for a
   change that touches what the workflow uses: a plain checkout, and
   `python-version: "3.11"`. Nothing else in the workflow changes.

**Non-goals.** No change to `cnb/`, to what CI runs, to the runner or to
the Python version. No tool that updates actions by itself. No changelog
entry and no new version.

**Tests.** `tools/test_docs.py` already holds the workflow's command and
its triggers to `dabbler.yaml`; no new test, since one that named the
versions would only repeat the file. Suite `engine-tooling`, whole.

**After it:** the workflow is proved by its own run on the push to
`main`, which comes after the session closes: that run passes and carries
no Node.js warning.

---

## After 1.15.0: upkeep (session 64)

From the operator's request of 2027-01-01, in a consult on his blog post
about the four tools, on the day it went live with links that lead here.

### Session 64: The Trainer as it is, in the README

**Why.** The README's table of companions says that the Trainer "drills a
student a bar or two at a time, above a piano keyboard or a mandolin
fretboard". That was written before the Trainer's 1.0.0. At its 1.1.0 it
teaches four instruments (mandolin, piano, soprano recorder and ukulele)
and Touch, an instrument on the screen, through a training program, songs
and a teacher's own programs. The sentence under the table calls
`https://notationtrainer.darndestdabbler.org/guide/` the guide that joins
the four tools; the page there that does so is
`https://notationtrainer.darndestdabbler.org/guide/make-your-own.html`,
*Make your own notation and lessons*. No release: nothing a user of the
engine receives changes, and the next release carries the words.

1. Register.
2. **The Trainer's row.** Read the Trainer's `README.md`, in its
   repository beside this one or on GitHub, for what it does now. The row
   says it in one sentence that names no count of instruments or
   notations, so it does not go out of date at the Trainer's next release.
   Proposed: "An app for the phone and the web that reads the same
   configuration and teaches a student to play from the notation on their
   own instrument: each bar is heard and then played, with the fingering
   shown on a picture of the instrument."
3. **The guide's link.** The sentence under the table links *Make your own
   notation and lessons* at its own address, as the page that takes a
   reader through the four tools; the guide's front page may stay linked
   beside it, as the Trainer's guide.
4. **The same words elsewhere.** Look through `README.md`,
   `CONTRIBUTING.md`, `docs/using-with-ai.md`, `docs/maintaining.md` and
   `examples/README.md` for another description of the Trainer, and bring
   each into line with the row. *How the four tools fit together* says
   only that the Trainer reads the same configuration, which holds.

**Non-goals.** No change to `cnb/`, to the tools or to any test's
baseline. No change to what the README says of the engine, the
Configurator or the Toolkit. No changelog entry and no new version.
Nothing is written in the Trainer's repository.

**Tests.** `tools/test_docs.py` already holds the README's links and
headings; no new test, since one that named the row's words would only
repeat the file. Suite `engine-tooling`, whole.

**After it:** the operator opens the README on GitHub and follows the
guide's link to the page with the four tools.
