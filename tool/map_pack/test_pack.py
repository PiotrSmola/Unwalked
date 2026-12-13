import unittest
from build import allowed, split_path


class PackTests(unittest.TestCase):
    def test_denials_win_over_road_type(self):
        for blocked in ({"access": "private"}, {"foot": "no"}, {"construction": "yes"},
                        {"access:conditional": "no @ (night)"}, {"sidewalk": "separate"},
                        {"oneway:foot": "yes"}, {"area": "yes"}):
            self.assertFalse(allowed(dict(highway="residential", **blocked)))
        self.assertTrue(allowed({"highway": "footway", "footway": "crossing"}))
        self.assertFalse(allowed({"highway": "motorway"}))

    def test_curves_and_endpoints(self):
        parts = list(split_path([(0, 0), (0, 23), (27, 23)]))
        self.assertEqual(len(parts), 2)
        self.assertEqual(parts[0], [(0, 0), (0, 23), (2, 23)])
        self.assertEqual(parts[1], [(2, 23), (27, 23)])
