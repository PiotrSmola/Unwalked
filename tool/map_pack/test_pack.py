import unittest
from pathlib import Path
from tempfile import TemporaryDirectory
from build import allowed, extract, split_path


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

    def test_repeated_junctions_on_one_way_keep_both_geometries(self):
        with TemporaryDirectory() as work:
            source = Path(work) / "junction.osm"
            source.write_text("""<osm version="0.6" generator="test">
              <node id="1" lat="50" lon="22" />
              <node id="2" lat="50" lon="22.0001" />
              <node id="3" lat="50.00005" lon="22.00005" />
              <node id="4" lat="49.99995" lon="22.00005" />
              <way id="10">
                <nd ref="1"/><nd ref="2"/><nd ref="3"/>
                <nd ref="1"/><nd ref="4"/><nd ref="2"/>
                <tag k="highway" v="footway"/>
              </way>
            </osm>""")
            graph = extract(source, [21.99, 49.99, 22.01, 50.01])
        paths = [e for e in graph["edges"] if e[1:3] == ["1", "2"]]
        self.assertEqual(len(paths), 2)
        self.assertEqual(paths[0][0], "10:1:2:0")
        self.assertNotEqual(paths[0][0], paths[1][0])
        self.assertNotEqual(paths[0][-1], paths[1][-1])
