import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import 'city.dart';

typedef XY = Point<double>;
typedef Layer = ({String kind, List<XY> points});
typedef Snap = ({double distance, double along, XY point, XY tangent});

void require(bool ok) {
  if (!ok) throw const FormatException('Invalid map data');
}

XY _point(dynamic raw) {
  require(
    raw is List &&
        raw.length == 2 &&
        raw.every((n) => n is num && n.isFinite && n.abs() < 50000),
  );
  return XY(raw[0].toDouble(), raw[1].toDouble());
}

class Edge {
  Edge(this.id, this.a, this.b, this.mm, this.name, Iterable<XY> path)
    : points = List.unmodifiable(path) {
    require(
      id.isNotEmpty && a != b && mm > 0 && mm <= 500000 && points.length >= 2,
    );
    require((metres - mm / 1000).abs() < 0.05);
  }
  final String id, a, b, name;
  final int mm;
  final List<XY> points;
  late final double metres = [
    for (var i = 1; i < points.length; i++) points[i].distanceTo(points[i - 1]),
  ].fold(0.0, (a, b) => a + b);

  String other(String n) => n == a ? b : a;

  Snap snap(XY p) {
    var best = double.infinity, before = 0.0;
    late Snap result;
    for (int i = 1; i < points.length; i++) {
      final start = points[i - 1],
          delta = points[i] - start,
          d = delta.magnitude;
      if (d == 0) continue;
      final v = delta * (1 / d), rel = p - start;
      final t = (rel.x * v.x + rel.y * v.y).clamp(0.0, d);
      final q = start + v * t, distance = p.distanceTo(q);
      if (distance < best) {
        best = distance;
        result = (distance: distance, along: before + t, point: q, tangent: v);
      }
      before += d;
    }
    return result;
  }
}

abstract interface class Area {
  String get key;
  int get bytes;
  bool get isDemo;
}

class Graph implements Area {
  Graph({
    required this.key,
    required this.start,
    required Map<String, XY> nodes,
    required Iterable<Edge> roads,
    this.initial = const {},
    this.examples = const {},
    this.layers = const [],
    this.origin = const XY(0, 0),
    this.bytes = 0,
  }) : nodes = Map.unmodifiable(nodes),
       edges = Map.unmodifiable({for (final e in roads) e.id: e}) {
    require(
      edges.isNotEmpty &&
          nodes.containsKey(start) &&
          edges.length == roads.length,
    );
    for (final e in edges.values) {
      require(nodes[e.a] == e.points.first && nodes[e.b] == e.points.last);
    }
    require(initial.every(edges.containsKey));
  }

  @override
  final String key;
  final String start;
  final Map<String, XY> nodes;
  final Map<String, Edge> edges;
  final Map<String, List<String>> examples;
  final List<Layer> layers;
  final Set<String> initial;
  final XY origin;
  @override
  final int bytes;
  @override
  bool get isDemo => key == 'demo@1';
  late final int total = length(edges.keys);
  late final _localIds = {
    for (final (index, id) in edges.keys.indexed) id: index + 1,
  };
  String label(String id) => isDemo ? id : '#${_localIds[id]}';
  int length(Iterable<String> path) =>
      path.fold(0, (sum, id) => sum + edges[id]!.mm);
  int fresh(Iterable<String> path, Set<String> known) =>
      length(path.toSet().difference(known));

  XY project(double lat, double lon) {
    const deg = 6371000 * pi / 180;
    return XY(
      (lon - origin.x) * deg * cos(origin.y * pi / 180),
      (origin.y - lat) * deg,
    );
  }

  String nearest(XY p) => nodes.keys.reduce(
    (a, b) => nodes[a]!.squaredDistanceTo(p) <= nodes[b]!.squaredDistanceTo(p)
        ? a
        : b,
  );

  static Map<String, XY> _nodes(Map data) => {
    for (final n in (data['nodes'] as Map).entries)
      n.key as String: _point(n.value),
  };

  factory Graph.demo(String text) {
    final data = jsonDecode(text);
    require(data['schema'] == 1);
    final nodes = _nodes(data), roads = <Edge>[], initial = <String>{};
    for (final row in data['edges']) {
      final id = row['id'] as String;
      require(
        id.length == 2 && nodes.containsKey(id[0]) && nodes.containsKey(id[1]),
      );
      roads.add(
        Edge(id, id[0], id[1], (row['length_m'] as int) * 1000, '', [
          nodes[id[0]]!,
          nodes[id[1]]!,
        ]),
      );
      if (row['visited'] == true) initial.add(id);
    }
    final examples = <String, List<String>>{};
    for (final entry in (data['candidates'] as Map).entries) {
      final path = entry.value['nodes'] as List;
      require(
        path.length > 2 &&
            path.first == data['start'] &&
            path.last == data['start'],
      );
      final ids = <String>[];
      for (int i = 1; i < path.length; i++) {
        final matches = roads.where(
          (e) =>
              (e.a == path[i - 1] && e.b == path[i]) ||
              (e.b == path[i - 1] && e.a == path[i]),
        );
        require(matches.length == 1);
        ids.add(matches.single.id);
      }
      examples[entry.key] = List.unmodifiable(ids);
    }
    return Graph(
      key: 'demo@1',
      start: data['start'],
      nodes: nodes,
      roads: roads,
      initial: Set.unmodifiable(initial),
      examples: Map.unmodifiable(examples),
      bytes: utf8.encode(text).length,
    );
  }

  factory Graph.city(String metadata, List<int> bytes) {
    final m = jsonDecode(metadata);
    require(
      m['schema'] == 1 &&
          City.forKey('${m['id']}@${m['revision']}') != null &&
          m['units'] == 'mm' &&
          m['coordinates'] == 'local-m' &&
          m['revision'] == '${m['date']}-1' &&
          DateTime.tryParse(m['date']) != null &&
          bytes.length <= 12000000 &&
          bytes.length == m['bytes'] &&
          sha256.convert(bytes).toString() == m['sha256'],
    );
    final data = jsonDecode(utf8.decode(bytes));
    require(data['schema'] == 1);
    final origin = _point(data['origin']);
    final bounds = (m['bounds'] as List).cast<num>();
    require(
      bounds.length == 4 &&
          bounds[0] >= -180 &&
          bounds[2] <= 180 &&
          bounds[1] >= -90 &&
          bounds[3] <= 90 &&
          bounds[0] < origin.y &&
          origin.y < bounds[2] &&
          bounds[1] < origin.x &&
          origin.x < bounds[3],
    );
    final nodes = _nodes(data), roads = <Edge>[];
    for (final row in data['edges']) {
      require(
        row.length == 6 &&
            nodes.containsKey(row[1]) &&
            nodes.containsKey(row[2]),
      );
      roads.add(
        Edge(row[0], row[1], row[2], row[3], row[4], [
          nodes[row[1]]!,
          for (final p in row[5]) _point(p),
          nodes[row[2]]!,
        ]),
      );
    }
    final layers = <Layer>[
      for (final row in data['context'])
        (
          kind: row[0] as String,
          points: List<XY>.unmodifiable((row[1] as List).map(_point)),
        ),
    ];
    return Graph(
      key: '${m['id']}@${m['revision']}',
      start: data['start'],
      nodes: nodes,
      roads: roads,
      origin: XY(origin.y, origin.x),
      layers: List.unmodifiable(layers),
      bytes: bytes.length,
    );
  }
}
