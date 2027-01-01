#!/usr/bin/env python3
"""
run_tests.py — Integration test runner for the CNB framework.

Pipeline for each test case:
  1. Run lilypond -dbackend=svg on the input .ly file
  2. Run harvest_svg.py on the resulting SVG
  3. Load expected assertions from the JSON spec
  4. Compare actual vs expected, report pass/fail

USAGE:
    python3 tools/run_tests.py                    # run all tests in tests/
    python3 tools/run_tests.py tests/c-major-scale.json  # run a single test
    python3 tools/run_tests.py --verbose           # show all assertions
    python3 tools/run_tests.py --update-baselines  # accept changed harvests
    python3 tools/run_tests.py --lilypond-version 2.26  # LilyPond 2.26 and its baselines
    python3 tools/run_tests.py --generate tests/new-score.ly  # golden harvest
        (refuses to overwrite an existing baseline without --update-baselines)

LILYPOND VERSIONS:
    --lilypond-version X.Y renders with the executable CNB_LILYPOND_X_Y names,
    else the lilypond on PATH if it reports X.Y. 2.24's harvest baselines are
    tests/*.harvested.json; any other version's are
    tests/lilypond-X.Y/*.harvested.json (2.26's are tracked), rendered into
    out/lilypond-X.Y/. Without the option, PATH's lilypond is used as the
    version it reports.

TEST SPEC FORMAT (JSON):
    {
      "test_name": "C major scale, quarter notes",
      "input_file": "tests/c-major-scale.ly",
      "assertions": [
        {
          "id": "nh-1-0.000-60-0",
          "description": "Middle C, first beat",
          "expect": {
            "type":                     ["== 'notehead'"],
            "data.midi":                ["== '60'"],
            "staff_relative.vertical":  [">= -0.1", "<= 0.15"],
            "visual.color":             ["!= None"]
          }
        }
      ]
    }

ASSERTION EXPRESSIONS:
    Each property maps to an array of Python expression strings.
    Each expression is evaluated with these variables in scope:

        v       — The value of this property for this element
        el      — Dict of ALL harvested elements, keyed by id
        prop    — Helper: prop('nh-1-0.000-60-0', 'data.midi') -> value
        count   — Helper: count('notehead') -> int
        staff   — Staff geometry dict (top_line_y, bottom_line_y, etc.)
        measures — Measure boundaries dict
        lilypond — The LilyPond version under test, 'X.Y' (PATH's
                   lilypond's when no --lilypond-version is given)
        fills, inside_depth, uncovered — Helpers reading the render's
                   drawn shapes (see make_eval_namespace)

    All standard Python operators and builtins (abs, min, max, round,
    len, str, float, int, isinstance, etc.) are available.

    Every expression in the array must evaluate to True for the
    property to pass. Each expression reports pass/fail independently.

EXAMPLES:
    Exact match:          ["== 'notehead'"]
    Range:                [">= 0.0", "<= 1.0"]
    Tolerance:            ["abs(v - 0.5) < 0.05"]
    Cross-element:        ["abs(v - prop('nh-1-0.000-60-0', 'staff_relative.vertical')) < 0.1"]
    Relative spacing:     ["v > prop('nh-1-0.000-60-0', 'staff_relative.vertical')"]
    Same shape:           ["== prop('nh-1-0.000-60-0', 'visual.path_hash')"]
    Width comparison:     ["abs(v - prop('nh-1-0.000-60-0', 'visual.bbox.w')) < 0.5"]
    Type check:           ["isinstance(v, str)", "v.startswith('#')"]
    Existence:            ["v is not None"]
    Property absent:      ["v is None"]
    Count elements:       ["count('notehead') == 8"]
    Membership:           ["v in ['#FF0000', '#0000FF', '#00FF00']"]

ABSENT ELEMENTS:
    {"id": "cl-1", "absent": true} in place of "expect" passes only when no
    element has that id. A missing element fails any other assertion, and
    an assertion with neither "expect" nor "absent": true fails.
"""

import sys
import os
import re
import json
import glob
import subprocess
import argparse
import time
import math
from pathlib import Path

# Add tools dir to path for harvest import
TOOLS_DIR = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TOOLS_DIR)

from harvest_svg import harvest, configure_output, drawn_shapes

PROJECT_ROOT = os.path.dirname(TOOLS_DIR)

# 2.24's harvest baselines sit beside the specs, every other version's in a
# lilypond-X.Y/ folder beside them.
BASELINE_VERSION = "2.24"


# =========================================================================
#  ASSERTION ENGINE (eval-based)
# =========================================================================

def resolve_dotted_key(obj, dotted_key):
    """Resolve a dotted key like 'staff_relative.vertical' into a value.

    Walks nested dicts. Returns (True, value) if found, (False, None) if not.
    """
    keys = dotted_key.split(".")
    current = obj
    for key in keys:
        if isinstance(current, dict) and key in current:
            current = current[key]
        else:
            return (False, None)
    return (True, current)


def coerce_numeric(val):
    """Try to coerce a string to a number for easier comparison.

    '60' -> 60, '3.14' -> 3.14, 'notehead' -> 'notehead' (unchanged).
    """
    if isinstance(val, str):
        try:
            f = float(val)
            # Use int if it's a whole number without a decimal point in the original
            if f == int(f) and "." not in val:
                return int(f)
            return f
        except (ValueError, TypeError):
            return val
    return val


def make_prop_helper(elements_by_id):
    """Create the prop() helper function for use in eval expressions.

    prop('nh-1-0.000-60-0', 'staff_relative.vertical') -> value
    """
    def prop(element_id, dotted_key):
        el = elements_by_id.get(element_id)
        if el is None:
            raise ValueError(f"Element '{element_id}' not found")
        found, val = resolve_dotted_key(el, dotted_key)
        if not found:
            return None
        return val
    return prop


def make_count_helper(elements_by_id):
    """Create the count() helper for use in eval expressions.

    count('notehead') -> number of elements with type == 'notehead'
    """
    def count(element_type):
        return sum(1 for el in elements_by_id.values()
                   if el.get("type") == element_type)
    return count


def make_order_helper(harvested):
    """Create the order() helper for use in eval expressions.

    order('st-1-0.000-0') -> the index of the element's first occurrence
    in the harvest, which is SVG document order: a larger index is drawn
    later, on top.
    """
    first = {}
    for i, el in enumerate(harvested.get("elements", [])):
        first.setdefault(el["id"], i)

    def order(element_id):
        if element_id not in first:
            raise ValueError(f"Element '{element_id}' not found")
        return first[element_id]
    return order


# =========================================================================
#  GEOMETRY HELPERS (read from the render's SVG)
# =========================================================================

SAMPLE_STEP = 0.005  # staff spaces between sampled points
NEAR = 0.01          # edges farther than this from a sampled region are skipped


def _edges(polygons):
    return [(p[k - 1], p[k]) for p in polygons for k in range(len(p))]


def _covers(x, y, edges):
    """Whether (x, y) lies inside the union of the polygons whose edges
    these are, each polygon filled (a vertical ray's crossings, even-odd
    per polygon, summed over all of them: a point inside any one has an
    odd count from it). The edges are grouped by polygon."""
    for poly_edges in edges:
        inside = False
        for (x1, y1), (x2, y2) in poly_edges:
            if (x1 > x) != (x2 > x):
                if y1 + (x - x1) * (y2 - y1) / (x2 - x1) > y:
                    inside = not inside
        if inside:
            return True
    return False


def _distance(x, y, edges):
    best = math.inf
    for poly_edges in edges:
        for (x1, y1), (x2, y2) in poly_edges:
            dx, dy = x2 - x1, y2 - y1
            length2 = dx * dx + dy * dy
            t = 0.0 if length2 == 0 else max(0.0, min(1.0, ((x - x1) * dx + (y - y1) * dy) / length2))
            best = min(best, math.hypot(x - x1 - t * dx, y - y1 - t * dy))
    return best


def _near(edges, x0, x1, y0, y1):
    """Each polygon's edges, the polygons with no edge within NEAR of the
    box dropped; a polygon is kept whole, so _covers stays exact."""
    def close(edge):
        (ax, ay), (bx, by) = edge
        return (min(ax, bx) <= x1 + NEAR and max(ax, bx) >= x0 - NEAR
                and min(ay, by) <= y1 + NEAR and max(ay, by) >= y0 - NEAR)
    return [poly for poly in edges if any(close(e) for e in poly)]


def _grid(x0, x1, y0, y1):
    nx = max(1, math.ceil((x1 - x0) / SAMPLE_STEP))
    ny = max(1, math.ceil((y1 - y0) / SAMPLE_STEP))
    for i in range(nx + 1):
        for j in range(ny + 1):
            yield (x0 + (x1 - x0) * i / nx, y0 + (y1 - y0) * j / ny)


def _along(polygons):
    for (x1, y1), (x2, y2) in _edges(polygons):
        n = max(1, math.ceil(math.hypot(x2 - x1, y2 - y1) / SAMPLE_STEP))
        for k in range(n):
            yield (x1 + (x2 - x1) * k / n, y1 + (y2 - y1) * k / n)


def make_geometry_helpers(load_shapes):
    """The fills(), inside_depth() and uncovered() helpers, reading the
    render's drawn shapes (harvest_svg.drawn_shapes) through load_shapes
    the first time one is called. Distances are in SVG units, which are
    staff spaces in LilyPond's SVG output, and are exact below NEAR."""
    cache = {}

    def shapes(element_id):
        if "shapes" not in cache:
            cache["shapes"] = load_shapes()
        if element_id not in cache["shapes"]:
            raise ValueError(f"Element '{element_id}' not found")
        return cache["shapes"][element_id]

    def polygons(element_id):
        return [poly for _, polys in shapes(element_id) for poly in polys]

    def grouped(ids):
        return [_edges([poly]) for i in ids for poly in polygons(i)]

    def fills(element_id):
        return [fill for fill, _ in shapes(element_id)]

    def inside_depth(element_id, head_ids):
        own = polygons(element_id)
        if not own:
            return 0.0
        xs = [x for p in own for x, _ in p]
        ys = [y for p in own for _, y in p]
        box = (min(xs), max(xs), min(ys), max(ys))
        heads = _near(grouped(head_ids), *box)
        own_edges = [_edges([p]) for p in own]
        points = [pt for pt in _grid(*box) if _covers(*pt, own_edges)]
        points += list(_along(own))
        return max([min(_distance(*pt, heads), NEAR)
                    for pt in points if _covers(*pt, heads)], default=0.0)

    def uncovered(element_id, head_ids, x, y, w, h):
        box = (x, x + w, y, y + h)
        heads = _near(grouped(head_ids), *box)
        own = [_edges([p]) for p in polygons(element_id)]
        worst = 0.0
        for pt in _grid(*box):
            if _covers(*pt, own) or _covers(*pt, heads):
                continue
            worst = max(worst, min(_distance(*pt, heads), _distance(*pt, own), NEAR))
        return worst

    return {"fills": fills, "inside_depth": inside_depth, "uncovered": uncovered}


def make_eval_namespace(v, elements_by_id, harvested,
                        lilypond=BASELINE_VERSION, geometry=None):
    """Build the restricted namespace for eval().

    Includes:
      - v: the current property value (coerced to numeric if possible)
      - el: all elements dict
      - prop: cross-element property lookup
      - count: element type counter
      - order: an element's index in SVG document order (drawn later = larger)
      - staff: staff geometry
      - measures: measure boundaries
      - lilypond: the LilyPond version under test, 'X.Y'
      - from geometry (make_geometry_helpers), read from the render's SVG:
        fills(id), the fill colours of an element's drawing primitives in
        document order; inside_depth(id, head_ids), the greatest depth to
        which a sampled point of the element's drawn polygons lies inside
        the union of the heads' polygons (each closed subpath filled), 0
        when none does; uncovered(id, head_ids, x, y, w, h), the greatest
        distance outside every head polygon, and from the element's own
        polygons, of a sampled point of the rectangle that the element
        does not cover, 0 when none. Both distances are staff spaces,
        exact below 0.01 (NEAR).
      - Safe builtins only (no os, subprocess, etc.)
    """
    safe_builtins = {
        "abs": abs,
        "min": min,
        "max": max,
        "round": round,
        "len": len,
        "str": str,
        "float": float,
        "int": int,
        "bool": bool,
        "isinstance": isinstance,
        "sorted": sorted,
        "any": any,
        "all": all,
        "sum": sum,
        "True": True,
        "False": False,
        "None": None,
        "math": math,
    }

    return {
        **(geometry or {}),
        "__builtins__": safe_builtins,
        "v": v,
        "el": elements_by_id,
        "prop": make_prop_helper(elements_by_id),
        "count": make_count_helper(elements_by_id),
        "order": make_order_helper(harvested),
        "staff": harvested.get("staff", {}),
        "measures": harvested.get("measures", {}),
        "lilypond": lilypond,
    }


def eval_expression(expr_raw, namespace):
    """Evaluate a single expression string.

    If the expression starts with a comparison operator (==, !=, <, >, <=, >=),
    it is prefixed with 'v ' so that "== 'notehead'" becomes "v == 'notehead'".
    This is syntactic sugar for the common case.

    Returns (passed: bool, detail: str).
    """
    expr = expr_raw.strip()

    # Syntactic sugar: if expr starts with a comparison op, prefix with 'v '
    for op in ("==", "!=", "<=", ">=", "<", ">", "in ", "not in "):
        if expr.startswith(op):
            expr = f"v {expr}"
            break

    try:
        result = eval(expr, namespace)
        return (bool(result), f"{result}")
    except Exception as e:
        return (False, f"ERROR: {type(e).__name__}: {e}")


def check_element_assertions(element, assertion, elements_by_id, harvested,
                             lilypond=BASELINE_VERSION, geometry=None):
    """Check all property assertions for a single element.

    Returns a list of result dicts, one per expression evaluated.
    """
    expect = assertion.get("expect", {})
    results = []

    for prop_key, expressions in expect.items():
        # Ensure expressions is a list
        if not isinstance(expressions, list):
            expressions = [expressions]

        # Get the actual value for this property
        found, v_raw = resolve_dotted_key(element, prop_key)
        v = v_raw if found else None

        # Build eval namespace with this v
        ns = make_eval_namespace(v, elements_by_id, harvested, lilypond,
                                 geometry)

        # Evaluate each expression
        for i, expr in enumerate(expressions):
            passed, detail = eval_expression(expr, ns)
            results.append({
                "passed": passed,
                "prop_key": prop_key,
                "expr_index": i,
                "expr_count": len(expressions),
                "expr_raw": expr,
                "detail": detail,
                "v_raw": v_raw,
                "v": v,
            })

    return results


# =========================================================================
#  REPORTING
# =========================================================================

def format_result_line(r, verbose=False):
    """Format a single expression result for display.

    Returns a string or None (if passing and not verbose).
    """
    if r["passed"] and not verbose:
        return None

    mark = "✓" if r["passed"] else "✗"
    idx = f"[{r['expr_index']+1}/{r['expr_count']}]" if r["expr_count"] > 1 else ""

    line = f"        {mark} {r['prop_key']} {idx} {r['expr_raw']}"

    if not r["passed"]:
        line += f"\n             v = {r['v']!r}  →  {r['detail']}"

    return line


# =========================================================================
#  LILYPOND EXECUTION
# =========================================================================

def lilypond_env_var(version):
    """The variable naming LilyPond X.Y's executable: CNB_LILYPOND_X_Y."""
    return "CNB_LILYPOND_" + version.replace(".", "_")


def lilypond_version(executable):
    """The X.Y that an executable's --version reports, or None."""
    try:
        result = subprocess.run(
            [executable, "--version"], capture_output=True,
            encoding="utf-8", errors="replace", timeout=60)
    except (OSError, subprocess.TimeoutExpired):
        return None
    first_line = (result.stdout.splitlines() or [""])[0]
    match = re.search(r"\b(\d+\.\d+)\.\d+", first_line)
    return match.group(1) if match else None


def resolve_lilypond(version):
    """The lilypond executable for version X.Y: the one CNB_LILYPOND_X_Y
    names, else the lilypond on PATH if it reports X.Y. Exits non-zero,
    naming the variable, when the one it names does not report X.Y or
    neither is found."""
    var = lilypond_env_var(version)
    if os.environ.get(var):
        reported = lilypond_version(os.environ[var])
        if reported != version:
            sys.exit(f"{var} names {os.environ[var]}, which reports LilyPond "
                     f"{reported or 'no version'}, not {version}")
        return os.environ[var]
    if lilypond_version("lilypond") == version:
        return "lilypond"
    sys.exit(f"LilyPond {version} not found: set {var} to its lilypond "
             f"executable, or put LilyPond {version} on PATH")


def render_dir(version):
    """Where renders for a version go: out/lilypond-X.Y/ for any version
    but 2.24, so the tracked tests/*.svg stay 2.24's; None means the
    runner's usual place."""
    if version is None or version == BASELINE_VERSION:
        return None
    return os.path.join(PROJECT_ROOT, "out", f"lilypond-{version}")


def baseline_dir(version, spec_dir):
    """Where a version's harvest baselines live: beside the spec for 2.24
    (or no version given), in spec_dir/lilypond-X.Y/ for any other."""
    if version is None or version == BASELINE_VERSION:
        return spec_dir
    return os.path.join(spec_dir, f"lilypond-{version}")


# The exit code of a LilyPond that Windows stopped for an access violation.
# 2.24.2 and 2.26.0 rarely end so, on any score, and the same score then
# renders.
ACCESS_VIOLATION = 3221225477


def run_lilypond(input_file, output_dir=None, lilypond="lilypond"):
    """Run LilyPond with SVG backend on the input file.

    Runs from the project root directory so that \\include paths resolve.
    Earlier renders of the file ({base}.svg, {base}-N.svg) are deleted
    first, so only what this run writes can be harvested; a {base}-N.svg
    whose own {base}-N.ly stands beside the input is another score's. A
    render that ends with an access violation is tried once more. Returns
    the path to the one-page SVG, or None on failure, including a
    multi-page render.
    """
    if output_dir is None:
        output_dir = os.path.dirname(input_file) or "."

    base = os.path.splitext(os.path.basename(input_file))[0]
    output_dir = os.path.abspath(output_dir)
    os.makedirs(output_dir, exist_ok=True)
    input_file = os.path.abspath(input_file)

    # LilyPond names a one-page SVG {base}.svg and pages {base}-1.svg, ...
    render_name = re.compile(re.escape(base) + r"(-\d+)?\.svg")

    def renders():
        return sorted(f for f in os.listdir(output_dir)
                      if render_name.fullmatch(f)
                      and (f == f"{base}.svg" or not os.path.exists(
                          os.path.join(os.path.dirname(input_file),
                                       f[:-len(".svg")] + ".ly"))))

    # -dno-point-and-click keeps point-and-click links (which embed the
    # absolute path) out of the SVG, so a render is the same from any checkout.
    cmd = [
        lilypond,
        "-dbackend=svg",
        "-dno-point-and-click",
        f"--output={output_dir}/{base}",
        input_file,
    ]

    def render():
        for f in renders():
            os.remove(os.path.join(output_dir, f))
        return subprocess.run(
            cmd,
            capture_output=True,
            encoding="utf-8",
            errors="replace",
            timeout=60,
            cwd=PROJECT_ROOT,
        )

    try:
        result = render()
        if result.returncode == ACCESS_VIOLATION:
            print(f"  LilyPond crashed on {base}.ly (exit {ACCESS_VIOLATION}, "
                  f"an access violation); trying once more", file=sys.stderr)
            result = render()
        if result.returncode != 0:
            print(f"  LilyPond error (exit {result.returncode}):", file=sys.stderr)
            if result.stderr:
                for line in result.stderr.strip().split("\n")[-10:]:
                    print(f"    {line}", file=sys.stderr)
            return None

        written = renders()
        if written == [f"{base}.svg"]:
            return os.path.join(output_dir, written[0])
        if written:
            print(f"  LilyPond rendered {len(written)} pages "
                  f"({', '.join(written)}); a test score must fit on one page",
                  file=sys.stderr)
        else:
            print(f"  SVG not found after LilyPond run", file=sys.stderr)
        return None

    except subprocess.TimeoutExpired:
        print(f"  LilyPond timed out (60s)", file=sys.stderr)
        return None
    except FileNotFoundError:
        print(f"  {lilypond} not found", file=sys.stderr)
        return None


# =========================================================================
#  HARVEST BASELINES
# =========================================================================

def _flatten(d, prefix=""):
    """Flatten nested dicts into dotted keys; an empty dict is a leaf."""
    flat = {}
    for key, value in d.items():
        if isinstance(value, dict) and value:
            flat.update(_flatten(value, f"{prefix}{key}."))
        else:
            flat[f"{prefix}{key}"] = value
    return flat


def _elements_by_occurrence(harvest):
    """A harvest's elements keyed by id, a repeated id's later occurrences
    by id[n] (n counting from 0), so no occurrence is dropped."""
    seen = {}
    keyed = {}
    for el in harvest.get("elements", []):
        n = seen.get(el["id"], 0)
        seen[el["id"]] = n + 1
        keyed[el["id"] if n == 0 else f"{el['id']}[{n}]"] = el
    return keyed


def harvest_differences(baseline, harvested):
    """Name what differs between two harvests, one line per element (id, or
    id[n] for a repeated id's later occurrence, with its changed properties)
    or other top-level key. Empty when equal."""
    diffs = []
    old_els = _elements_by_occurrence(baseline)
    new_els = _elements_by_occurrence(harvested)
    for el_id in sorted(old_els.keys() | new_els.keys()):
        if el_id not in new_els:
            diffs.append(f"{el_id}: no longer harvested")
        elif el_id not in old_els:
            diffs.append(f"{el_id}: newly harvested")
        else:
            old, new = _flatten(old_els[el_id]), _flatten(new_els[el_id])
            changed = sorted(k for k in old.keys() | new.keys()
                             if old.get(k) != new.get(k))
            if changed:
                diffs.append(f"{el_id}: {', '.join(changed)}")
    for key in sorted((baseline.keys() | harvested.keys()) - {"elements"}):
        if baseline.get(key) != harvested.get(key):
            diffs.append(f"{key}: changed")
    return diffs


def save_harvest(harvested, harvest_path, update_baselines=False):
    """Write a regenerated harvest only when there is no tracked one yet, or
    with update_baselines.

    Otherwise the tracked file is never rewritten: a drifted harvest leaves
    it untouched and its differences are returned, and a harvest with no
    differences leaves it untouched too -- harvest_differences ignores
    element order, so an equal harvest whose elements merely come in a
    different order must not churn the baseline. An empty list means
    nothing was refused.
    """
    # Round-trip so the comparison sees exactly what would be written.
    harvested = json.loads(json.dumps(harvested, default=str))
    if os.path.exists(harvest_path) and not update_baselines:
        with open(harvest_path, encoding="utf-8") as f:
            return harvest_differences(json.load(f), harvested)
    with open(harvest_path, "w", encoding="utf-8") as f:
        json.dump(harvested, f, indent=2)
    return []


# =========================================================================
#  TEST EXECUTION
# =========================================================================

def run_single_test(spec_path, verbose=False, update_baselines=False,
                    lilypond="lilypond", version=None):
    """Run a single test from a JSON spec file, rendering with the lilypond
    executable for version (None: the PATH one against 2.24's baselines).

    Returns (passed, failed, assertions, drifted): assertions counts the
    spec's entries that have an id (not its _comment markers); failed
    counts failed assertions, or 1 when the test cannot run; drifted is 1
    when the harvest differs from its baseline, else 0.
    """
    with open(spec_path, encoding="utf-8") as f:
        spec = json.load(f)
    assertions = [a for a in spec.get("assertions", []) if "id" in a]

    test_name = spec.get("test_name", os.path.basename(spec_path))
    input_file = spec.get("input_file")

    # Resolve input_file relative to spec file location
    spec_dir = os.path.dirname(os.path.abspath(spec_path))
    if not os.path.isabs(input_file):
        input_file = os.path.join(spec_dir, input_file)

    if not os.path.exists(input_file):
        input_file_alt = os.path.join(PROJECT_ROOT, spec.get("input_file"))
        if os.path.exists(input_file_alt):
            input_file = input_file_alt
        else:
            print(f"\n✗ {test_name}")
            print(f"  Input file not found: {input_file}")
            return (0, 1, len(assertions), 0)

    print(f"\n● {test_name}")
    print(f"  Input: {input_file}")

    # Step 1: Run LilyPond
    svg_path = run_lilypond(input_file,
                            output_dir=render_dir(version) or spec_dir,
                            lilypond=lilypond)
    if not svg_path:
        print(f"  ✗ LilyPond failed")
        return (0, 1, len(assertions), 0)

    print(f"  SVG: {svg_path}")

    # Step 2: Harvest SVG
    try:
        harvested = harvest(svg_path)
    except Exception as e:
        print(f"  Harvest error: {e}")
        return (0, 1, len(assertions), 0)

    element_count = len(harvested.get("elements", []))
    print(f"  Harvested: {element_count} elements, "
          f"{len(harvested.get('measures', {}))} measures")

    geometry = make_geometry_helpers(lambda: drawn_shapes(svg_path))

    # Build lookup by id
    elements_by_id = {}
    for el in harvested.get("elements", []):
        elements_by_id[el["id"]] = el

    # Step 3: Check assertions (comment entries, which have no id, were
    # dropped when the spec was loaded)
    passed = 0
    failed = 0

    for assertion in assertions:
        a_id = assertion.get("id")
        a_desc = assertion.get("description", a_id)
        absent = assertion.get("absent") is True

        if not absent and not assertion.get("expect"):
            print(f"    ✗ {a_desc}")
            print(f"        Nothing to check: give 'expect' or \"absent\": true")
            failed += 1
            continue

        actual = elements_by_id.get(a_id)

        # --- A declared absence: "absent": true ---
        if absent:
            if actual is None:
                print(f"    ✓ {a_desc} (absent as expected)")
                passed += 1
            else:
                print(f"    ✗ {a_desc}")
                print(f"        Element '{a_id}' is in the SVG but is "
                      f"declared absent")
                failed += 1
            continue

        # --- Handle missing elements ---
        if actual is None:
            print(f"    ✗ {a_desc}")
            print(f"        Element '{a_id}' not found in SVG")
            # Show available IDs with same prefix for debugging
            prefix = a_id.split("-")[0] + "-" if "-" in a_id else ""
            similar = [eid for eid in elements_by_id if eid.startswith(prefix)]
            if similar:
                print(f"        Similar IDs: {', '.join(similar[:8])}"
                      f"{'...' if len(similar) > 8 else ''}")
            failed += 1
            continue

        # --- Evaluate all expressions for this element ---
        results = check_element_assertions(
            actual, assertion, elements_by_id, harvested,
            version or BASELINE_VERSION, geometry)

        all_passed = all(r["passed"] for r in results)

        if all_passed:
            passed += 1
            print(f"    ✓ {a_desc}")
            if verbose:
                for r in results:
                    line = format_result_line(r, verbose=True)
                    if line:
                        print(line)
        else:
            failed += 1
            print(f"    ✗ {a_desc}")
            # Always show all results (pass and fail) when assertion fails
            for r in results:
                line = format_result_line(r, verbose=True)
                if line:
                    print(line)

    # The version's tracked harvest is the golden baseline: drift from it
    # fails the test unless --update-baselines accepts it.
    harvest_dir = baseline_dir(version, spec_dir)
    os.makedirs(harvest_dir, exist_ok=True)
    harvest_path = os.path.join(
        harvest_dir,
        os.path.basename(svg_path).replace(".svg", ".harvested.json"))
    drift = save_harvest(harvested, harvest_path, update_baselines)
    if drift:
        print(f"    ✗ Harvest differs from {harvest_path} (left untouched; "
              f"--update-baselines accepts an intended change):")
        for line in drift[:20]:
            print(f"        {line}")
        if len(drift) > 20:
            print(f"        ... and {len(drift) - 20} more")
    else:
        print(f"  Harvest baseline: {harvest_path}")

    return (passed, failed, len(assertions), 1 if drift else 0)


# =========================================================================
#  GOLDEN FILE GENERATION
# =========================================================================

def generate_golden(ly_file, output_json=None, lilypond="lilypond",
                    version=None, update_baselines=False):
    """Generate a golden harvest JSON from a .ly file.

    This is the starting point for creating test specs.
    Run on a known-good render, review the output, then write assertions.
    The render goes beside the .ly file, or into render_dir(version) for a
    version other than 2.24; by default the harvest goes to the version's
    baseline_dir. An existing baseline is overwritten only with
    update_baselines; otherwise this exits before rendering.
    """
    ly_dir = os.path.dirname(ly_file) or "."
    output_dir = render_dir(version) or ly_dir
    if output_json is None:
        json_dir = baseline_dir(version, ly_dir)
        os.makedirs(json_dir, exist_ok=True)
        output_json = os.path.join(json_dir, os.path.basename(
            ly_file).replace(".ly", ".harvested.json"))
    if os.path.exists(output_json) and not update_baselines:
        sys.exit(f"{output_json} is an existing baseline: run the spec to "
                 f"check it, or add --update-baselines to overwrite it")

    print(f"Generating golden file from: {ly_file}")

    svg_path = run_lilypond(ly_file, output_dir=output_dir, lilypond=lilypond)
    if not svg_path:
        print("Failed to render SVG")
        sys.exit(1)

    harvested = harvest(svg_path)

    with open(output_json, "w", encoding="utf-8") as f:
        json.dump(harvested, f, indent=2, default=str)

    element_count = len(harvested.get("elements", []))
    print(f"Harvested {element_count} elements → {output_json}")
    print(f"\nTo create a test spec, write a JSON file with assertions")
    print(f"referencing element IDs from the harvest. Example IDs found:")

    for el in harvested.get("elements", [])[:20]:
        el_type = el.get("type", "?")
        sr = el.get("staff_relative", {})
        vert = sr.get("vertical", "?")
        horiz = sr.get("horizontal", "?")
        if isinstance(vert, float):
            vert = f"{vert:.3f}"
        if isinstance(horiz, float):
            horiz = f"{horiz:.3f}"
        el_id = str(el.get('id', '?'))
        el_type = str(el.get('type', '?'))
        vert = str(vert) if vert is not None else "?"
        horiz = str(horiz) if horiz is not None else "?"
        print(f"  {el_id:40s}  {el_type:18s}  vert={vert:>7s}  horiz={horiz}")
    if element_count > 20:
        print(f"  ... and {element_count - 20} more")

    # Staff geometry
    staff = harvested.get("staff", {})
    if staff.get("top_line_y") is not None:
        print(f"\nStaff geometry:")
        print(f"  top_line_y:    {staff['top_line_y']}")
        print(f"  bottom_line_y: {staff['bottom_line_y']}")
        print(f"  staff_height:  {staff['staff_height']}")
        print(f"  line_count:    {staff['line_count']}")

    # Measure boundaries
    measures = harvested.get("measures", {})
    if measures:
        print(f"\nMeasure boundaries:")
        for m_num in sorted(measures.keys(), key=lambda x: int(x) if x.isdigit() else 0):
            m = measures[m_num]
            print(f"  Measure {m_num}: x=[{m['left_x']:.1f}, {m['right_x']:.1f}] "
                  f"width={m['width']:.1f}")


# =========================================================================
#  CLI
# =========================================================================

def main():
    parser = argparse.ArgumentParser(
        description="Run CNB integration tests")
    parser.add_argument("paths", nargs="*",
        help="Test spec JSON files or directories (default: tests/)")
    parser.add_argument("-v", "--verbose", action="store_true",
        help="Show all assertion details including passes")
    parser.add_argument("--generate", metavar="FILE.ly",
        help="Generate golden harvest JSON from a .ly file (an existing "
             "one only with --update-baselines)")
    parser.add_argument("--update-baselines", action="store_true",
        help="Write regenerated harvests over the tracked ones (an intended change)")
    parser.add_argument("--lilypond-version", metavar="X.Y",
        help="Render with LilyPond X.Y (from CNB_LILYPOND_X_Y, else PATH) "
             "and compare that version's harvest baselines")

    configure_output()
    args = parser.parse_args()
    version = args.lilypond_version
    if version:
        lilypond = resolve_lilypond(version)
    else:
        lilypond = "lilypond"
        version = lilypond_version(lilypond)
        if version is None:
            sys.exit("No lilypond on PATH: put LilyPond on PATH, or name a "
                     "version with --lilypond-version")

    if args.generate:
        generate_golden(args.generate, lilypond=lilypond, version=version,
                        update_baselines=args.update_baselines)
        return

    # Find test specs
    spec_files = []
    paths = args.paths or [os.path.join(PROJECT_ROOT, "tests")]

    for path in paths:
        if os.path.isfile(path) and path.endswith(".json"):
            spec_files.append(path)
        elif os.path.isdir(path):
            spec_files.extend(sorted(
                f for f in glob.glob(os.path.join(path, "*.json"))
                if not f.endswith(".harvested.json")))
        else:
            sys.exit(f"Not a .json test spec or a directory: '{path}'")

    if not spec_files:
        print("No test specs found.")
        print("  Create test specs in tests/ directory, or run with --generate")
        sys.exit(1)

    n = len(spec_files)
    print(f"╔══════════════════════════════════════════╗")
    print(f"║  CNB Integration Test Runner             ║")
    print(f"║  {n} test spec(s) found{' ' * max(0, 21 - len(str(n)))}║")
    print(f"╚══════════════════════════════════════════╝")

    total_passed = 0
    total_failed = 0
    total_assertions = 0
    total_drifted = 0
    start_time = time.time()

    for spec_file in spec_files:
        p, f, t, d = run_single_test(spec_file, verbose=args.verbose,
                                     update_baselines=args.update_baselines,
                                     lilypond=lilypond, version=version)
        total_passed += p
        total_failed += f
        total_assertions += t
        total_drifted += d

    elapsed = time.time() - start_time

    print(f"\n{'='*50}")
    print(f"  RESULTS: {total_passed} passed, {total_failed} failed "
          f"({total_assertions} assertions), {total_drifted} harvests drifted")
    print(f"  Time: {elapsed:.1f}s")
    print(f"{'='*50}")

    sys.exit(1 if total_failed or total_drifted else 0)


if __name__ == "__main__":
    main()
