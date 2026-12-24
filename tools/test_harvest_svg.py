"""Tests for harvest_svg.py (no LilyPond needed)."""

import unittest
import xml.etree.ElementTree as ET

import math
import os
import tempfile

from harvest_svg import (FLATNESS, compute_bbox_deep, drawn_shapes,
                         extract_color_deep, hash_shapes, normalize_color,
                         path_polygons)


def placed(inner):
    """A tagged group drawing inner at scale 2 and translate (10, 20)."""
    return ET.fromstring(
        '<g id="x"><g transform="scale(2, 2)"><g transform="translate(5, 10)">'
        f'{inner}</g></g></g>')


class ComputeBboxDeepTest(unittest.TestCase):

    def test_circle(self):
        self.assertEqual(compute_bbox_deep(placed('<circle cx="1" cy="2" r="0.5"/>')),
                         {"x": 11.0, "y": 23.0, "w": 2.0, "h": 2.0})

    def test_ellipse(self):
        self.assertEqual(
            compute_bbox_deep(placed('<ellipse cx="0" cy="0" rx="1" ry="0.25"/>')),
            {"x": 8.0, "y": 19.5, "w": 4.0, "h": 1.0})

    def test_polygon(self):
        self.assertEqual(
            compute_bbox_deep(placed('<polygon points="2 -0.5 2 0.5 0 0.4 0,-0.4"/>')),
            {"x": 10.0, "y": 19.0, "w": 4.0, "h": 2.0})

    def test_polyline(self):
        self.assertEqual(
            compute_bbox_deep(placed('<polyline points="0,0 3,1 1,-1"/>')),
            {"x": 10.0, "y": 18.0, "w": 6.0, "h": 4.0})

    def test_text_counts_only_its_anchor(self):
        self.assertEqual(
            compute_bbox_deep(placed('<text font-size="2.2"><tspan>4</tspan></text>')),
            {"x": 10.0, "y": 20.0, "w": 0.0, "h": 0.0})


class HashShapesTest(unittest.TestCase):

    def test_none_when_only_paths(self):
        self.assertIsNone(hash_shapes(placed('<path d="M0 0L1 1"/>')))

    def test_circle_radius_changes_the_hash(self):
        self.assertNotEqual(hash_shapes(placed('<circle r="0.5"/>')),
                            hash_shapes(placed('<circle r="0.6"/>')))

    def test_polygon_points_change_the_hash(self):
        self.assertNotEqual(hash_shapes(placed('<polygon points="0 0 2 0 2 1"/>')),
                            hash_shapes(placed('<polygon points="0 0 2 0 2 1.5"/>')))

    def test_text_string_changes_the_hash(self):
        self.assertNotEqual(hash_shapes(placed('<text><tspan>4</tspan></text>')),
                            hash_shapes(placed('<text><tspan>5</tspan></text>')))

    def test_a_ring_beside_a_path_is_seen(self):
        path = '<path d="M0 0L1 1"/>'
        ring = '<circle cx="0" cy="0" r="0.7" fill="none"/>'
        self.assertIsNotNone(hash_shapes(placed(path + ring)))

    def test_number_formatting_does_not_change_the_hash(self):
        self.assertEqual(hash_shapes(placed('<polygon points="0 0 2.0000 -0.0000"/>')),
                         hash_shapes(placed('<polygon points="0 0 2 0"/>')))

    def test_position_does_not_change_the_hash(self):
        self.assertEqual(
            hash_shapes(ET.fromstring('<g><g transform="translate(1, 1)"><circle r="1"/></g></g>')),
            hash_shapes(ET.fromstring('<g><g transform="translate(9, 4)"><circle r="1"/></g></g>')))


class NormalizeColorTest(unittest.TestCase):

    def test_opaque_rgba_becomes_rgb(self):
        self.assertEqual(
            normalize_color("rgba(100.0000%, 83.1373%, 16.4706%, 100.0000%)"),
            "rgb(100.0000%, 83.1373%, 16.4706%)")

    def test_short_zero_is_written_at_four_decimals(self):
        self.assertEqual(normalize_color("rgba(0%, 0.0000%, 100%, 100%)"),
                         "rgb(0.0000%, 0.0000%, 100.0000%)")

    def test_translucent_rgba_keeps_its_alpha(self):
        self.assertEqual(normalize_color("rgba(0%, 50%, 100.0000%, 50%)"),
                         "rgba(0.0000%, 50.0000%, 100.0000%, 50.0000%)")

    def test_2_24_rgb_is_unchanged(self):
        color = "rgb(31.3725%, 70.5882%, 91.3725%)"
        self.assertEqual(normalize_color(color), color)

    def test_other_colour_is_unchanged(self):
        self.assertEqual(normalize_color("#000000"), "#000000")


class ExtractColorDeepTest(unittest.TestCase):

    def test_normalises_a_2_26_group_colour(self):
        group = ET.fromstring(
            '<g color="rgba(0.0000%, 0%, 0.0000%, 100.0000%)"><path d="M0 0"/></g>')
        self.assertEqual(extract_color_deep(group),
                         "rgb(0.0000%, 0.0000%, 0.0000%)")

    def test_normalises_a_fill(self):
        path = ET.fromstring('<path fill="rgba(100%, 0%, 0%, 100%)" d="M0 0"/>')
        self.assertEqual(extract_color_deep(path),
                         "rgb(100.0000%, 0.0000%, 0.0000%)")


class PathPolygonsTest(unittest.TestCase):

    def test_lines_and_subpaths(self):
        self.assertEqual(path_polygons("M0 0L1 0L1 1zM2 2h1v1H2z"),
                         [[(0.0, 0.0), (1.0, 0.0), (1.0, 1.0)],
                          [(2.0, 2.0), (3.0, 2.0), (3.0, 3.0), (2.0, 3.0)]])

    def test_relative_moves_and_lines(self):
        self.assertEqual(path_polygons("m1 1l1 0 0 1z"),
                         [[(1.0, 1.0), (2.0, 1.0), (2.0, 2.0)]])

    def test_curve_is_flattened_within_tolerance(self):
        # A quarter circle of radius 1 (the usual cubic, within 0.0003
        # of the circle) closed through the centre.
        k = 0.5523
        [poly] = path_polygons(f"M1 0C1 {k} {k} 1 0 1L0 0z")
        self.assertGreater(len(poly), 8)
        for x, y in poly[:-1]:
            self.assertLess(abs(math.hypot(x, y) - 1), FLATNESS + 0.0003)


class DrawnShapesTest(unittest.TestCase):

    SVG = ('<svg xmlns="http://www.w3.org/2000/svg">'
           '<g id="nh-1"><g color="rgb(10.0000%, 0.0000%, 0.0000%)">'
           '<g transform="translate(10, 20)">'
           '<path fill="currentColor" d="M0 0L1 0L1 1z"/>'
           '<path fill="rgb(100.0000%, 100.0000%, 100.0000%)" d="M0 0C0 1 1 1 1 0z"/>'
           '</g></g></g>'
           '<g id="st-1"><g transform="translate(1, 2)">'
           '<rect x="-0.5" y="0" width="1" height="3" fill="currentColor"/>'
           '</g></g></svg>')

    def setUp(self):
        fd, self.path = tempfile.mkstemp(suffix=".svg")
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            f.write(self.SVG)

    def tearDown(self):
        os.remove(self.path)

    def test_fills_in_document_order(self):
        shapes = drawn_shapes(self.path)
        self.assertEqual([fill for fill, _ in shapes["nh-1"]],
                         ["rgb(10.0000%, 0.0000%, 0.0000%)",
                          "rgb(100.0000%, 100.0000%, 100.0000%)"])

    def test_path_is_transformed(self):
        [(_, [first]), (_, [second])] = drawn_shapes(self.path)["nh-1"]
        self.assertEqual(first, [(10.0, 20.0), (11.0, 20.0), (11.0, 21.0)])
        self.assertEqual(second[0], (10.0, 20.0))
        self.assertEqual(second[-1], (11.0, 20.0))
        self.assertTrue(all(0 <= y - 20 <= 0.75 for _, y in second))

    def test_rect_is_four_corners(self):
        [(fill, [rect])] = drawn_shapes(self.path)["st-1"]
        self.assertIsNone(fill)
        self.assertEqual(rect, [(0.5, 2.0), (1.5, 2.0), (1.5, 5.0), (0.5, 5.0)])


if __name__ == "__main__":
    unittest.main()
