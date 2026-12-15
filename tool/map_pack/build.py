"""Generate the compact, offline pedestrian graph from a Geofabrik extract."""
import argparse
from collections import Counter
import hashlib
import json
import math
import re
from pathlib import Path

import osmium as osm

DEG = math.pi * 6371000 / 180


def accessible(tags):
    return (tags.get("access", "yes") in ("yes", "permissive", "designated", "public")
            and tags.get("foot", "yes") in ("yes", "permissive", "designated", "official")
            and not any("conditional" in k for k in tags)
            and not any(k in tags for k in ("barrier", "construction", "indoor", "locked"))
            and tags.get("oneway:foot", "no") == "no")


def allowed(tags):
    kind = tags.get("highway")
    if kind not in ("footway", "pedestrian", "living_street", "residential", "steps"):
        return False
    if kind == "residential" and any(v in ("separate", "no", "none")
                                     for k, v in tags.items() if k.startswith("sidewalk")):
        return False
    return accessible(tags) and tags.get("area") != "yes" and "ford" not in tags


def length(points):
    return sum(math.dist(a, b) for a, b in zip(points, points[1:]))


def split_path(points):
    """Keep the original bends. Space cuts evenly to avoid short tails."""
    total = length(points)
    count = max(1, round(total / 25))
    step = total / count
    part, walked, index = [points[0]], 0, 1
    for a, b in zip(points, points[1:]):
        distance = math.dist(a, b)
        if not distance:
            continue
        while index < count and index * step <= walked + distance:
            t = (index * step - walked) / distance
            cut = tuple(round(u + (v - u) * t, 3) for u, v in zip(a, b))
            if cut != part[-1]:
                part.append(cut)
            yield part
            index += 1
            part = [cut]
        walked += distance
        if b != part[-1]:
            part.append(b)
    if len(part) > 1:
        yield part


def extract(source, bounds, start_at=None):
    west, south, east, north = bounds
    lat, lon = (south + north) / 2, (west + east) / 2
    nodes, blocked = {}, set()
    for node in osm.FileProcessor(source, osm.osm.NODE):
        x, y = node.location.lon, node.location.lat
        if west <= x <= east and south <= y <= north:
            nodes[node.id] = (round((x - lon) * DEG * math.cos(math.radians(lat)), 3),
                              round((lat - y) * DEG, 3))
            if node.tags and not accessible(dict(node.tags)):
                blocked.add(node.id)

    ways, use, context = [], Counter(), []
    for way in osm.FileProcessor(source, osm.osm.WAY).with_filter(
            osm.filter.KeyFilter("highway", "natural", "leisure", "building", "landuse", "waterway")):
        refs = [n.ref for n in way.nodes]
        if not any(n in nodes for n in refs):
            continue
        tags = dict(way.tags)
        if allowed(tags):
            # Break at the boundary, blocked nodes and repeated references.
            run = []
            for n in refs + [None]:
                if n not in nodes or n in blocked:
                    if len(run) > 1:
                        ways.append((way.id, tags.get("name", ""), run))
                        use.update(run)
                    run = []
                elif not run or n != run[-1]:
                    run.append(n)
            continue
        if not all(n in nodes for n in refs) or len(refs) < 2:
            continue
        kind = None
        if tags.get("natural") == "water" or tags.get("waterway") in ("river", "stream"):
            kind = "water" if way.is_closed() else "river"
        elif tags.get("leisure") in ("park", "garden") or tags.get("landuse") in ("grass", "forest"):
            kind = "park"
        elif "building" in tags and way.is_closed():
            kind = "building"
        elif tags.get("highway") in ("primary", "secondary", "tertiary", "residential", "unclassified"):
            kind = "road"
        if kind:
            context.append([kind, [[round(c, 1) for c in nodes[n]] for n in refs]])

    ends, edges = {}, []
    occurrences = Counter()
    for way_id, name, refs in ways:
        start = 0
        for i in range(1, len(refs)):
            if use[refs[i]] == 1 and i < len(refs) - 1:
                continue
            path = [nodes[n] for n in refs[start:i + 1]]
            first, last = str(refs[start]), str(refs[i])
            start = i
            if length(path) < 0.3:
                continue
            # Only shared OSM node ids make real junctions, never line crossings.
            # A single OSM way can visit the same pair of junctions twice
            # along distinct paths. Keep the existing IDs for first visits.
            prefix = f"{way_id}:{first}:{last}"
            occurrences[prefix] += 1
            if occurrences[prefix] > 1:
                prefix += f":r{occurrences[prefix]}"
            prev = first
            parts = list(split_path(path))
            for j, part in enumerate(parts):
                key = f"{prefix}:{j}"
                end = last if j == len(parts) - 1 else f"p{key}"
                if prev != end:
                    ends[prev], ends[end] = part[0], part[-1]
                    edges.append([key, prev, end, round(length(part) * 1000), name, part[1:-1]])
                prev = end

    # Pick a start near the requested location on the largest component.
    adjacency = {node: set() for node in ends}
    for _, a, b, *_ in edges:
        adjacency[a].add(b)
        adjacency[b].add(a)
    remaining, largest = set(ends), set()
    while remaining:
        component, todo = set(), [remaining.pop()]
        while todo:
            current = todo.pop()
            component.add(current)
            for neighbour in adjacency[current] & remaining:
                remaining.remove(neighbour)
                todo.append(neighbour)
        if len(component) > len(largest) or (len(component) == len(largest) and min(component) < min(largest)):
            largest = component
    x, y = start_at or (lon, lat)
    target = ((x - lon) * DEG * math.cos(math.radians(lat)), (lat - y) * DEG)
    start = min(largest, key=lambda n: (math.dist(ends[n], target), n))
    return dict(schema=1, origin=[lat, lon], start=start, nodes=ends, edges=edges, context=context)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("url")
    parser.add_argument("--id", default="rzeszow")
    parser.add_argument("--title", default="Rzeszów")
    parser.add_argument("--source-sha256", help="Digest of original PBF if using a clipped input")
    parser.add_argument("--out", type=Path)
    parser.add_argument("--bounds", type=float, nargs=4, default=[21.991, 50.026, 22.018, 50.047])
    args = parser.parse_args()
    if not re.fullmatch(r"[a-zA-Z0-9_-]+", args.id):
        parser.error("Invalid city id")
    if args.source_sha256 and not re.fullmatch(r"[a-f0-9]{64}", args.source_sha256):
        parser.error("Expected a SHA-256 digest in lowercase hex")
    if args.out is None:
        args.out = (Path("assets/rzeszow") if args.id == "rzeszow"
                    else Path("assets/cities") / args.id)
    with args.source.open("rb") as stream:
        checksum = hashlib.file_digest(stream, "sha256").hexdigest()
    header = osm.FileProcessor(args.source).header
    date = header.get("osmosis_replication_timestamp")[:10]
    graph = extract(args.source, args.bounds, (22.0044, 50.0376) if args.id == "rzeszow" else None)
    payload = json.dumps(graph, ensure_ascii=False, separators=(",", ":"), allow_nan=False).encode()
    manifest = dict(schema=1, id=args.id, revision=date + "-1", title=args.title + " · Centrum",
                    units="mm", coordinates="local-m", bounds=args.bounds, date=date,
                    source=args.url, sourceSha256=args.source_sha256 or checksum, sha256=hashlib.sha256(payload).hexdigest(),
                    bytes=len(payload), copyright="© OpenStreetMap contributors",
                    license="https://opendatacommons.org/licenses/odbl/1-0/")
    args.out.mkdir(parents=True, exist_ok=True)
    (args.out / "graph.json").write_bytes(payload)
    (args.out / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n")
    print(manifest, len(graph["edges"]), "edges")


if __name__ == "__main__":
    main()
