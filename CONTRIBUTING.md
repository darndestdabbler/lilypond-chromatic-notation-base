# Contributing to ChromaticNotationBase

Thank you for looking. This page says how to set the engine up, how to run
and add its tests, how the maintainer would have the work done, and how a
pull request from outside is taken.

- [Where to ask, and where to report](#where-to-ask-and-where-to-report)
- [The licence: CC0 1.0](#the-licence-cc0-10)
- [Setting up](#setting-up)
- [Running the tests](#running-the-tests)
- [Adding a test](#adding-a-test)
- [How the maintainer would have the work done](#how-the-maintainer-would-have-the-work-done)
- [A pull request from outside](#a-pull-request-from-outside)
- [A short map of `cnb/`](#a-short-map-of-cnb)

## Where to ask, and where to report

- **A question**, or help getting started: open a thread in
  [Discussions](https://github.com/darndestdabbler/lilypond-chromatic-notation-base/discussions).
- **A fault**, or an idea for the engine: open an
  [issue](https://github.com/darndestdabbler/lilypond-chromatic-notation-base/issues/new/choose).
  A fault says which LilyPond version, which operating system and which
  notation, and gives a small score that shows it.
- **A security fault**: report it privately, as [`SECURITY.md`](SECURITY.md)
  says, not in a public issue.

Everyone taking part keeps the [Code of Conduct](CODE_OF_CONDUCT.md).

## The licence: CC0 1.0

The engine is dedicated to the public domain under
[CC0 1.0 Universal](https://creativecommons.org/publicdomain/zero/1.0/)
(see [`LICENSE`](LICENSE)). So:

- **A contribution is given to the public domain.** By opening a pull
  request you dedicate your change under CC0 1.0 as well, and waive your
  copyright in it to the extent the law allows.
- **Anyone may clone the code and build something else from it**, in this
  repository's direction or another, with no permission asked and none
  needed. A fork does not have to come back here.

LilyPond, which engraves these files, is GPL, and that is unaffected:
writing files for LilyPond to read does not make them a derivative work of
it. See the note under *License* in the [README](README.md#license).

## Setting up

You need git, Python 3.8 or later, and LilyPond 2.24 or 2.26
([download](https://lilypond.org/download.html)); both, to run every suite.
There is nothing to build and no Python package to install.

```bash
git clone https://github.com/darndestdabbler/lilypond-chromatic-notation-base.git
cd lilypond-chromatic-notation-base
```

The test tools find each LilyPond through an environment variable that
holds the full path of its `lilypond` executable:

| Variable | Names |
|---|---|
| `CNB_LILYPOND_2_24` | the `lilypond` of 2.24 (`lilypond.exe` on Windows) |
| `CNB_LILYPOND_2_26` | the `lilypond` of 2.26 |

A version whose variable is not set is taken from `PATH`, if the
`lilypond` there is that version. To see a change, engrave
[a sample sheet](README.md#see-a-notation-on-one-page) of a notation.

## Running the tests

The suites are named in [`dabbler.yaml`](dabbler.yaml) under
`testing.suites`. From the root of the repository:

| Suite | What it covers | Command |
|---|---|---|
| `engine-integration` | Scores in `tests/` engraved with LilyPond 2.24, each notehead, stem and line held to its spec and its baseline | `python tools/run_tests.py --lilypond-version 2.24` |
| `engine-unit` | The engine's functions, in `test-unit.ly`, on 2.24 | `python tools/run_unit.py --lilypond-version 2.24` |
| `engine-integration-2.26` | The integration suite on 2.26, with 2.26's own baselines | `python tools/run_tests.py --lilypond-version 2.26` |
| `engine-unit-2.26` | The unit suite on 2.26 | `python tools/run_unit.py --lilypond-version 2.26` |
| `engine-musicxml` | The MusicXML files in `tests/musicxml/`, converted and engraved with 2.24 | `python tools/run_musicxml.py --lilypond-version 2.24` |
| `engine-musicxml-2.26` | The same files with 2.26 | `python tools/run_musicxml.py --lilypond-version 2.26` |
| `engine-examples` | The scores in `examples/`, and a sample sheet of each notation there, engraved with 2.24 | `python tools/build_examples.py --lilypond-version 2.24` |
| `engine-examples-2.26` | The same scores and sheets with 2.26 | `python tools/build_examples.py --lilypond-version 2.26` |
| `engine-tooling` | The Python tools, and the documents held to the repository. It needs no LilyPond, but it does need a network, to check the links | `python -m unittest discover -s tools -p "test_*.py"` |

**CI runs `engine-tooling`**, with the same command, on every pull request
and every push to `main` (the [workflow](.github/workflows/tests.yml)).
**The LilyPond suites run on the maintainer's machine**, because their
baselines are engraved on Windows. So run `engine-tooling` and the suites
of the LilyPond you have, and say in the pull request which you ran; the
maintainer runs the rest. On another operating system a baseline may
differ where nothing is wrong: say so too.

[Maintaining the engine](docs/maintaining.md#running-the-tests) says more
about each suite, and how to run a single spec.

## Adding a test

**A tool's tests** are in the file named after it: `tools/sample_sheet.py`
is tested by `tools/test_sample_sheet.py`. A new function gets a test there
named after it; a changed one has its tests updated; a removed one takes
its tests with it. A new tool gets a test file named after it, which
`engine-tooling` finds by itself.

**An engine function's tests** are assertions in
[`test-unit.ly`](test-unit.ly).

**What the engine engraves** is tested by a spec, which is a score and a
JSON file of assertions about it, both in `tests/`:

1. Write a small score, `tests/my-test.ly`, that includes the engine and
   `cnb/test-ids.ly`, which names each element in the SVG.
2. Make its baseline on each LilyPond you have:
   `python tools/run_tests.py --lilypond-version 2.24 --generate tests/my-test.ly`.
3. Write `tests/my-test.json`, the assertions, from the names and
   positions in the baseline.
4. Run it: `python tools/run_tests.py --lilypond-version 2.24 tests/my-test.json`.

Do not name a spec after another with a number added: with a `my-test`
beside it, the SVG of `my-test-2` is taken for the second page of
`my-test` and deleted. Use a word, such as `my-test-whole-tone`.
[Integration testing](docs/INTEGRATION-TESTING.md#creating-a-new-integration-test)
has the format of a spec and the names of the elements.

**When a change to the engraving is meant**, the baselines it changes fail
until you accept them. Run the changed spec with `--update-baselines`, on
each LilyPond you have, then read the diff of the
`tests/*.harvested.json` files: it should show the change you meant and
nothing else.

```bash
python tools/run_tests.py --lilypond-version 2.24 --update-baselines tests/my-test.json
```

## How the maintainer would have the work done

The maintainer **strongly prefers** that a contributor work with
[dabbler-ai-orchestration](https://github.com/darndestdabbler/dabbler-ai-orchestration),
or with something equivalent. Equivalent means anything that ensures three
things:

1. **All work is cross-verified by another AI agent**, one that did not
   write it.
2. **All work is covered by automated tests.**
3. **All work is sufficiently documented**, for the person who uses the
   engine and for the next person who changes it.

This repository is already set up for dabbler-ai-orchestration:
[`AGENTS.md`](AGENTS.md) instructs the AI that runs a session,
[`dabbler.yaml`](dabbler.yaml) declares the test suites, and
[`docs/sessions/`](docs/sessions/) holds the session plan and the record
of every session so far.

It is a strong preference and **not a condition**: a pull request made
another way is still read. The maintainer is happy to help any developer
get started with dabbler-ai-orchestration; ask in
[Discussions](https://github.com/darndestdabbler/lilypond-chromatic-notation-base/discussions).

## A pull request from outside

1. **Open it against `main`.** The pull request template asks how the
   change was cross-verified, which tests cover it, and what documents it.
2. **CI runs the tooling suite** on it, and **the maintainer runs the
   LilyPond suites** on 2.24 and 2.26. A failing suite is fixed in the pull
   request.
3. **The maintainer reviews it, and merges it between sessions**, never in
   the middle of one.
4. **A change too large to review in one reading is asked for in parts**,
   each its own pull request that can be read, tested and merged alone.

A change to what the engine engraves also says so in
[`CHANGELOG.md`](CHANGELOG.md), and in the README's reference, from its
[Configuration Model](README.md#configuration-model) on.

## A short map of `cnb/`

[`ChromaticNotationBase.ly`](ChromaticNotationBase.ly) loads the modules in
`cnb/` in a fixed order, and each uses only those loaded before it.

| To change | Look in |
|---|---|
| A setting or its default | `config.ly`; `score-defaults.ly` for the staff's size and the indent |
| What a notation file registers (shapes, colours, attachments) | `procedure.ly`; `colors.ly` for the named colours |
| How a notehead is drawn | `noteheads.ly` (which head, and where), `stencils.ly` (its drawing), `path-geometry.ly` (its outline) |
| Stems, and which heads share a column | `stems.ly`, `collisions.ly` |
| Staff lines and ledger lines | `staff.ly`, `ledgers.ly`, `continued-lines.ly` |
| What stands at the head of a staff | `clefs.ly`, `keysig.ly`, `time-signature.ly` |
| Dots, and the marks on notes outside the key | `dots.ly`, `off-key.ly` |
| Which engravers run, and the paper's spacing | `layout.ly` |
| Small functions every module uses | `utils.ly` |
| The names the tests find elements by | `test-ids.ly`, which only test scores include |

[Maintaining the engine](docs/maintaining.md#project-structure) lists every
file, and the [load order](docs/maintaining.md#module-dependency-order).
