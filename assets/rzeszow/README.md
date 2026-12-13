# Rzeszów · Centrum

© [OpenStreetMap contributors](https://www.openstreetmap.org/copyright).
The database in this directory is distributed under the
[Open Database License 1.0](https://opendatacommons.org/licenses/odbl/1-0/).
[Download the full derived database](https://raw.githubusercontent.com/PiotrSmola/Unwalked/main/assets/rzeszow/graph.json)
and [metadata](manifest.json). Extract from [Geofabrik](https://download.geofabrik.de/europe/poland/podkarpackie.html).

The converter selects ways inside the bounding box, drops restricted and
unsupported access, splits paths at shared nodes and at roughly 25 m intervals,
and projects WGS84 into a local metric frame. Streets, buildings, water and
parks in the context layer are for orientation only. Tags can be incomplete.
Check signs and conditions on site. No private walks are part of this database.

The graph contains a latitude/longitude origin, a start node, node positions
in metres east and south of the origin, and undirected edges stored as
[id, from, to, length in mm, street name, intermediate points].
Each edge ID begins with the source OSM way ID. The manifest contains
the exact source URL, date, limits and SHA-256 digests.

Rebuild from the repository root with Python 3.11+ and pyosmium 4.4.0.

```sh
python -m pip install osmium==4.4.0
url=$(python -c 'import json; print(json.load(open("assets/rzeszow/manifest.json"))["source"])')
curl -fL "$url" -o region.osm.pbf
python tool/map_pack/build.py region.osm.pbf "$url"
python -m unittest discover -s tool/map_pack
```

For a changed source, extent or filter, bump the revision before use.
A new revision keeps progress separate.
