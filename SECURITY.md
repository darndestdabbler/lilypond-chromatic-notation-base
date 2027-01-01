# Security

## What the engine touches

ChromaticNotationBase is a set of LilyPond files,
`ChromaticNotationBase.ly` and `cnb/`, which LilyPond reads while it
engraves your score, and a few Python scripts in `tools/`.

- **The engine** opens no file of its own, writes none, starts no program
  and makes no network connection. LilyPond writes the PDF, SVG or PNG.
- **The tools** start LilyPond, and `musicxml2ly` for a MusicXML file, and
  write their output in this repository or in the folder you name.
- **The tools' own tests** (`tools/test_docs.py`) fetch the web addresses
  the documents link, to check that each one answers. Nothing else here
  uses the network.

**A LilyPond file is a program.** LilyPond runs the Scheme code in a
`.ly` or `.ily` file with your rights, and that holds for a notation and
for a score alike. Before you engrave a file from someone you do not
trust, read it, or engrave it in a container or a virtual machine. That is
how LilyPond works and not a fault in this engine.

## Supported versions

Only the latest version, the one [`version.json`](version.json) on `main`
says, is fixed. A fix ships as a new version.

## Reporting a fault privately

Please do not open a public issue for a security fault. Instead, either:

- use GitHub's private report: on the repository's **Security** tab,
  choose **Report a vulnerability**
  ([direct link](https://github.com/darndestdabbler/lilypond-chromatic-notation-base/security/advisories/new)); or
- write to **darndestdabbler@gmail.com**.

Say what the fault is, which version it is in, and how to reproduce it: a
score that shows it, or the steps. You will have an answer as soon as the
maintainer can give one, and the fault is fixed, and credited if you wish,
in the version that closes it.
