import 'dart:math';

import 'graph.dart';

class Fix {
  const Fix(this.p, this.time, this.accuracy, [this.segment = 0]);
  final XY p;
  final int time, segment;
  final double accuracy;
}

typedef Result = ({List<String> path, int mm, int gaps, int uncertain});
typedef _Candidate = ({Edge edge, Snap snap});
typedef _Span = ({Edge edge, double start, double end});

List<Fix> replay(Graph graph, String start, List<String> path) {
  final fixes = <Fix>[Fix(graph.nodes[start]!, 0, 2)];
  var at = start;
  for (final id in path) {
    final edge = graph.edges[id]!;
    final from = graph.nodes[at]!;
    at = edge.other(at);
    final to = graph.nodes[at]!;
    final count = (edge.metres / 5).ceil();
    for (var i = 1; i <= count; i++) {
      fixes.add(Fix(from + (to - from) * (i / count), fixes.length * 4000, 2));
    }
  }
  return fixes;
}

class _Grid {
  final cells = <(int, int), List<Edge>>{};
  final links = <(String, String), List<Edge>>{};
  int cell(double m) => (m / 50).floor();
  _Grid(Graph graph) {
    for (final edge in graph.edges.values) {
      (links[(edge.a, edge.b)] ??= []).add(edge);
      (links[(edge.b, edge.a)] ??= []).add(edge);
      final x = edge.points.map((p) => cell(p.x)),
          y = edge.points.map((p) => cell(p.y));
      final right = x.reduce(max), bottom = y.reduce(max);
      for (int i = x.reduce(min); i <= right; i++) {
        for (int j = y.reduce(min); j <= bottom; j++) {
          (cells[(i, j)] ??= []).add(edge);
        }
      }
    }
  }

  List<_Candidate> near(Fix fix) {
    final x = cell(fix.p.x), y = cell(fix.p.y);
    final found = <Edge>{
      for (int i = x - 1; i <= x + 1; i++)
        for (int j = y - 1; j <= y + 1; j++) ...?cells[(i, j)],
    };
    final options =
        found
            .map((e) => (edge: e, snap: e.snap(fix.p)))
            .where((c) => c.snap.distance <= max(6, fix.accuracy))
            .toList()
          ..sort((a, b) => a.snap.distance.compareTo(b.snap.distance));
    return options.take(6).toList();
  }

  Iterable<List<_Span>> connections(_Candidate a, _Candidate b) sync* {
    final e = a.edge, f = b.edge;
    if (e == f) {
      yield [(edge: e, start: a.snap.along, end: b.snap.along)];
      return;
    }
    for (final u in [e.a, e.b]) {
      for (final v in [f.a, f.b]) {
        Edge? bridge;
        if (u != v) {
          final options = links[(u, v)];
          if (options == null ||
              options.length != 1 ||
              options.first.metres > 12) {
            continue;
          }
          bridge = options.first;
          if (bridge == e || bridge == f) continue;
        }
        yield [
          (edge: e, start: a.snap.along, end: u == e.a ? 0.0 : e.metres),
          if (bridge != null) (edge: bridge, start: 0.0, end: bridge.metres),
          (edge: f, start: v == f.a ? 0.0 : f.metres, end: b.snap.along),
        ];
      }
    }
  }
}

List<_Span> _best(
  _Grid grid,
  List<_Candidate> before,
  List<_Candidate> after,
  XY motion,
) {
  final options = <String, ({double score, List<_Span> spans})>{};
  for (final a in before) {
    for (final b in after) {
      final delta = b.snap.point - a.snap.point;
      final error = (motion - delta).magnitude;
      if (error > max(4, motion.magnitude * 0.8)) continue;
      for (final spans in grid.connections(a, b)) {
        final parts = spans
            .where((s) => (s.end - s.start).abs() > 0.05)
            .toList();
        if (parts.isEmpty) continue;
        final length = parts.fold(0.0, (d, s) => d + (s.end - s.start).abs());
        if (length > motion.magnitude * 1.6 + 2 ||
            length < motion.magnitude * 0.4) {
          continue;
        }
        final score =
            a.snap.distance +
            b.snap.distance +
            error +
            (length - motion.magnitude).abs();
        final key = parts.map((p) => p.edge.id).join('|');
        if (!options.containsKey(key) || options[key]!.score > score) {
          options[key] = (score: score, spans: parts);
        }
      }
    }
  }
  final sorted = options.values.toList()
    ..sort((a, b) => a.score.compareTo(b.score));
  if (sorted.isEmpty ||
      (sorted.length > 1 && sorted[1].score - sorted.first.score < 1.2)) {
    return [];
  }
  return sorted.first.spans;
}

/// A continuous traversal is an interval on a single edge. A turn back
/// expands its union only when genuinely new ground is covered.
Result match(Graph graph, List<Fix> samples) {
  final grid = _Grid(graph), path = <String>[];
  int gaps = 0, uncertain = 0, mm = 0;
  Fix? last;
  var candidates = <_Candidate>[];
  Edge? current;
  double low = 0, high = 0;
  bool? forward;
  for (final point in samples) {
    if (point.accuracy <= 0 ||
        point.accuracy > 20 ||
        !point.accuracy.isFinite ||
        !point.p.x.isFinite ||
        !point.p.y.isFinite) {
      last = null;
      current = null;
      gaps++;
      continue;
    }
    final prev = last;
    if (prev != null) {
      final dt = point.time - prev.time, motion = point.p - prev.p;
      final d = motion.magnitude;
      if (dt <= 0 ||
          dt > 20000 ||
          point.segment != prev.segment ||
          d > dt * 0.003 + 1) {
        gaps++;
        current = null;
        if (dt <= 0) {
          last = null;
          continue;
        }
      } else if (d < max(2.0, min(point.accuracy, prev.accuracy) * 0.4)) {
        continue;
      } else {
        mm += (d * 1000).round();
        final next = grid.near(point);
        final segments = _best(grid, candidates, next, motion);
        if (segments.isEmpty) {
          current = null;
          uncertain++;
        }
        for (final span in segments) {
          if (current != span.edge ||
              span.start < low - 0.01 ||
              span.start > high + 0.01) {
            current = span.edge;
            low = high = span.start;
            forward = null;
          }
          high = max(high, span.end);
          low = min(low, span.end);
          // After a complete crossing, a second visit requires travelling
          // back across the edge. Small reversals near a dead end don't count.
          final distance = switch (forward) {
            null => high - low,
            true => high - span.end,
            false => span.end - low,
          };
          if (distance >= span.edge.metres * 0.8) {
            path.add(span.edge.id);
            forward = span.end > span.start;
            low = high = span.end;
          }
        }
        candidates = next;
        last = point;
        continue;
      }
    }
    last = point;
    candidates = grid.near(point);
  }
  return (path: path, mm: mm, gaps: gaps, uncertain: uncertain);
}
