"""Tests that the documents agree with the repository: the README's version,
the links and pictures, the settings the README's reference names, and the
test suites as CONTRIBUTING.md and the CI workflow give them (no LilyPond
needed). Links to other sites are fetched, so the tests need a
network: one that answers 404 or 410, or cannot be reached, fails."""

import glob
import json
import os
import re
import unittest
from concurrent.futures import ThreadPoolExecutor
from unittest import mock
from urllib.error import HTTPError, URLError
from urllib.parse import unquote, urldefrag
from urllib.request import Request, urlopen

from run_tests import PROJECT_ROOT

PAGES = ["README.md", "CONTRIBUTING.md", "CODE_OF_CONDUCT.md",
         "SECURITY.md", "docs/maintaining.md", "docs/using-with-ai.md",
         "docs/CNB-LY-EXPORT-SPEC-v1_2.md", "examples/README.md"]
# The variables of cnb/ that are the engine's own working state, and not
# settings. Any other variable defined there has to be in the README's
# reference, so a new setting fails the test until it is documented. The
# named colours of colors.ly, each a hex string, are values for settings and
# are left out too.
INTERNAL = {
    "cnb:attachment-warned", "cnb:clef-stencil-cache", "cnb:config-cache",
    "cnb:continued-line-break-bars", "cnb:continued-lines-warned",
    "cnb:continued-steps", "cnb:current-cache-key",
    "cnb:key-signature-stencil-cache", "cnb:keysig-marks-stencil-cache",
    "cnb:keysig-marks-warned", "cnb:last-key-alterations",
    "cnb:ledger-positions-function", "cnb:ledgers-by-notehead-position",
    "cnb:ledgers-by-offset", "cnb:lilypond-time-signature-print",
    "cnb:note-stencil-cache", "cnb:one-column", "cnb:outline-flatness",
    "cnb:palette-validated", "cnb:resolved-ledger-candidates",
    "cnb:shape-longa-warned", "cnb:step-to-semitone",
    "cnb:tag-continued-line", "cnb:tag-gap-ledgers",
    # The tables the registration functions fill, in that table's own column.
    "cnb:attachment-defs", "cnb:clef-defs", "cnb:color-defs",
    "cnb:hollow-defs", "cnb:off-key-mark-defs", "cnb:path-defs"}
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
    """Why link, on page, leads to nothing in this repository, or None. A
    link to another site is None here: see missing_address."""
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


def address_status(url):
    """The HTTP status url answers with, or None when it is not reached in
    two tries."""
    request = Request(url, headers={"User-Agent": "docs-link-check"})
    for _ in range(2):
        try:
            with urlopen(request, timeout=20) as answer:
                return answer.status
        except HTTPError as error:
            return error.code
        except OSError:
            pass
    return None


def other_sites(pages):
    """The addresses outside this repository that pages link, once each."""
    return sorted({urldefrag(link).url for page in pages
                   for link in links(read(page))
                   if link.startswith("http") and not OWN_PAGES.match(link)})


def suites():
    """The command of each suite dabbler.yaml names, by the suite's name."""
    return dict(re.findall(r"^    - name: (\S+)\n      command: (.+)$",
                           read("dabbler.yaml"), flags=re.M))


def engine_files():
    """What is in each file of cnb/, by its name."""
    return {os.path.basename(path): read(path) for path in
            glob.glob(os.path.join(PROJECT_ROOT, "cnb", "*.ly"))}


def undocumented_settings(files, text):
    """The variables files define, or read where a score may have defined
    them, that are neither INTERNAL nor in a row of text's settings table."""
    rows = set(re.findall(r"^\| `(cnb:[^`]+)` \|", text, flags=re.M))
    defined = set()
    for name, source in files.items():
        if name == "colors.ly":
            source = re.sub(r'#\(define cnb:\S+\s+"#\w{6}"\)', "", source)
        defined |= set(re.findall(r"^\s*#\(define (cnb:[^\s()]+)", source,
                                  flags=re.M))
        defined |= set(re.findall(r"\(defined\? '(cnb:[^\s()]+)\)", source))
    return sorted(defined - INTERNAL - rows)


def reference():
    """The README's reference, from its Configuration Model on."""
    text = read("README.md")
    return text[text.index("\n## Configuration Model\n"):
                text.index("\n## Known limitations\n")]


class StatusTest(unittest.TestCase):

    def test_the_readme_says_the_version(self):
        version = json.loads(read("version.json"))["version"]
        self.assertEqual(re.findall(r"Status: *([\d.]*\d)", read("README.md")),
                         [version])


class LinksTest(unittest.TestCase):

    def test_every_link_and_picture_leads_somewhere(self):
        broken = [why for page in PAGES for link in links(read(page))
                  if (why := broken_link(page, link))]
        self.assertEqual(broken, [])

    def test_every_link_to_another_site_answers(self):
        urls = other_sites(PAGES)
        with ThreadPoolExecutor(8) as pool:
            status = dict(zip(urls, pool.map(address_status, urls)))
        self.assertEqual([(u, status[u]) for u in urls
                          if status[u] in (None, 404, 410)], [])

    def test_a_missing_address_is_found(self):
        gone = HTTPError("https://x.test/", 404, "Not Found", None, None)
        with mock.patch("test_docs.urlopen", side_effect=gone):
            self.assertEqual(address_status("https://x.test/"), 404)
        with mock.patch("test_docs.urlopen", side_effect=URLError("offline")):
            self.assertIsNone(address_status("https://x.test/"))

    def test_a_missing_file_and_a_missing_heading_are_found(self):
        self.assertIn("no such file", broken_link("README.md", "docs/no.md"))
        self.assertIn("no such heading", broken_link("README.md", "#no-such"))
        self.assertIsNone(broken_link("docs/maintaining.md",
                                      "../README.md#quick-start"))

    def test_anchors_as_github_makes_them(self):
        self.assertEqual(
            anchors("# A `b`, c: d\n```\n# not this\n```\n## Two\n## Two\n"),
            {"a-b-c-d", "two", "two-1"})


class ContributingTest(unittest.TestCase):

    def test_the_table_has_every_suite_and_its_command(self):
        rows = re.findall(r"^\| `(engine-\S+)` \|.*\| `(.+)` \|$",
                          read("CONTRIBUTING.md"), flags=re.M)
        self.assertEqual(rows, list(suites().items()))


class WorkflowTest(unittest.TestCase):

    def test_ci_runs_the_tooling_suite_with_its_own_command(self):
        text = read(".github/workflows/tests.yml")
        self.assertEqual(re.findall(r"^ +run: (.+)$", text, flags=re.M),
                         [suites()["engine-tooling"]])

    def test_ci_runs_on_pull_requests_and_pushes_to_main(self):
        self.assertIn("\non:\n  pull_request:\n  push:\n"
                      "    branches: [main]\n",
                      read(".github/workflows/tests.yml"))


class SettingsReferenceTest(unittest.TestCase):

    def test_every_setting_is_in_the_settings_table(self):
        self.assertEqual(undocumented_settings(engine_files(), reference()),
                         [])

    def test_a_new_setting_in_any_module_is_found(self):
        for name in ("stems.ly", "colors.ly"):
            for source in ("#(define cnb:new #f)\n",
                           "#(if (defined? 'cnb:new) cnb:new #f)\n"):
                files = {**engine_files(), name: source}
                self.assertEqual(undocumented_settings(files, reference()),
                                 ["cnb:new"])

    def test_every_registration_function_is_named(self):
        defined = set()
        for source in engine_files().values():
            defined |= set(re.findall(r"^#\(define \((cnb:register-[^\s()]+)",
                                      source, flags=re.M))
        self.assertTrue(defined)
        text = reference()
        self.assertEqual([f for f in sorted(defined)
                          if f"| `{f}` |" not in text], [])

    def test_the_reference_names_nothing_the_engine_lacks(self):
        engine = "\n".join(engine_files().values())
        defined = set(re.findall(r"#\(define \(?(cnb:[^\s()]+)", engine))
        named = set(re.findall(r"cnb:[a-zA-Z0-9!?-]+", reference()))
        self.assertEqual(sorted(named - defined), [])


if __name__ == "__main__":
    unittest.main()
