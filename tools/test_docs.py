"""Tests that the documents agree with the repository: the README's version,
the links and pictures, and the settings the README's reference names (no
LilyPond needed). Links to other sites are not followed."""

import glob
import json
import os
import re
import unittest
from urllib.parse import unquote

from run_tests import PROJECT_ROOT

PAGES = ["README.md", "docs/maintaining.md", "docs/using-with-ai.md",
         "docs/CNB-LY-EXPORT-SPEC-v1_2.md", "examples/README.md"]
# Where the settings are defined. ledgers.ly keeps two of its own beside its
# internal variables, so they are named here.
SETTINGS_FILES = ["cnb/config.ly", "cnb/score-defaults.ly"]
LEDGER_SETTINGS = {"cnb:ledger-overrides", "cnb:ledger-extend-range"}
OWN_PAGES = re.compile(r"https://github\.com/darndestdabbler/"
                       r"lilypond-chromatic-notation-base/(?:blob|tree)/main/")


def read(path):
    with open(os.path.join(PROJECT_ROOT, path), encoding="utf-8") as f:
        return f.read()


def prose(text):
    """A page without its fenced code, where # is a comment and not a
    heading."""
    return re.sub(r"^ *```.*?^ *```", "", text, flags=re.S | re.M)


def anchors(text):
    """The anchors GitHub gives a page's headings."""
    found = []
    for heading in re.findall(r"^#+ (.+)$", prose(text), flags=re.M):
        heading = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", heading)
        slug = re.sub(r"[^\w\- ]", "", heading.lower()).strip()
        slug = slug.replace(" ", "-")
        repeats = sum(re.fullmatch(re.escape(slug) + r"(-\d+)?", f) is not None
                      for f in found)
        found.append(f"{slug}-{repeats}" if repeats else slug)
    return set(found)


def links(text):
    """Every address a page links or shows, pictures included."""
    text = prose(text)
    return (re.findall(r"\]\(([^)\s]+)\)", text)
            + re.findall(r"<(https?://[^>\s]+)>", text))


def broken_link(page, link):
    """Why link, on page, leads nowhere, or None."""
    own = OWN_PAGES.match(link)
    if own:
        page, link = "README.md", link[own.end():]
    elif re.match(r"[a-z]+:", link):
        return None
    path, _, anchor = unquote(link).partition("#")
    target = (os.path.normpath(os.path.join(os.path.dirname(page), path))
              if path else page)
    if not os.path.exists(os.path.join(PROJECT_ROOT, target)):
        return f"{page}: no such file: {link}"
    if anchor and anchor not in anchors(read(target)):
        return f"{page}: no such heading: {link}"
    return None


def defined_settings():
    found = set(LEDGER_SETTINGS)
    for path in SETTINGS_FILES:
        found |= set(re.findall(r"^#\(define (cnb:[^\s()]+)", read(path),
                                flags=re.M))
    return found


def reference():
    """The README's reference, from its Configuration Model on."""
    text = read("README.md")
    return text[text.index("\n## Configuration Model\n"):
                text.index("\n## Known limitations\n")]


class StatusTest(unittest.TestCase):

    def test_the_readme_says_the_version(self):
        version = json.loads(read("version.json"))["version"]
        self.assertIn(f"**Status: {version}.**", read("README.md"))


class LinksTest(unittest.TestCase):

    def test_every_link_and_picture_leads_somewhere(self):
        broken = [why for page in PAGES for link in links(read(page))
                  if (why := broken_link(page, link))]
        self.assertEqual(broken, [])

    def test_a_missing_file_and_a_missing_heading_are_found(self):
        self.assertIn("no such file", broken_link("README.md", "docs/no.md"))
        self.assertIn("no such heading", broken_link("README.md", "#no-such"))
        self.assertIsNone(broken_link("docs/maintaining.md",
                                      "../README.md#quick-start"))

    def test_anchors_as_github_makes_them(self):
        self.assertEqual(
            anchors("# A `b`, c: d\n```\n# not this\n```\n## Two\n## Two\n"),
            {"a-b-c-d", "two", "two-1"})


class SettingsReferenceTest(unittest.TestCase):

    def test_every_setting_is_in_the_settings_table(self):
        rows = set(re.findall(r"^\| `(cnb:[^`]+)` \|", reference(),
                              flags=re.M))
        self.assertEqual(sorted(defined_settings() - rows), [])

    def test_every_registration_function_is_named(self):
        defined = set()
        for path in glob.glob(os.path.join(PROJECT_ROOT, "cnb", "*.ly")):
            defined |= set(re.findall(r"^#\(define \((cnb:register-[^\s()]+)",
                                      read(path), flags=re.M))
        self.assertTrue(defined)
        text = reference()
        self.assertEqual([f for f in sorted(defined)
                          if f"| `{f}` |" not in text], [])

    def test_the_reference_names_nothing_the_engine_lacks(self):
        engine = "".join(read(path) for path in
                         glob.glob(os.path.join(PROJECT_ROOT, "cnb", "*.ly")))
        defined = set(re.findall(r"#\(define \(?(cnb:[^\s()]+)", engine))
        named = set(re.findall(r"cnb:[a-zA-Z0-9!?-]+", reference()))
        self.assertEqual(sorted(named - defined), [])


if __name__ == "__main__":
    unittest.main()
