import 'package:flutter/services.dart';

import '../domain/graph.dart';
import '../domain/matcher.dart';
import '../domain/planner.dart';
import 'database.dart' show Walk;
import 'journal.dart';

const walkChannel = MethodChannel('pl.piotrsmola.unwalked/walk');
const events = EventChannel('pl.piotrsmola.unwalked/walk/events');

Entry processDraft(({Graph graph, Map data}) input) {
  final g = input.graph, d = input.data;
  final fixes = [
    for (final p in d['fixes']) Fix(g.project(p[0], p[1]), p[2], p[3], p[4]),
  ];
  final result = match(g, fixes);
  return Entry(
    Walk(
      id: d['id'],
      area: g.key,
      start: d['start'],
      duration: d['duration'],
      distance: result.mm,
      gaps: result.gaps,
      uncertain: result.uncertain,
    ),
    result.path,
  );
}

Entry simulate(
  ({Graph graph, String start, List<String> path, int now}) input,
) {
  final g = input.graph;
  final fixes = replay(g, input.start, input.path);
  final result = match(g, fixes);
  return Entry(
    Walk(
      id: 'demo-${input.now}',
      area: g.key,
      start: input.now,
      duration: fixes.last.time,
      distance: result.mm,
      gaps: result.gaps,
      uncertain: result.uncertain,
    ),
    result.path,
  );
}

typedef ReturnTrip = ({
  String destination,
  List<String> path,
  int fresh,
  int retraced,
});

/// Resolve the actual first GPS fix independently of the planning marker.
/// Both ends must be on the active map and the last fix must still be recent.
ReturnTrip? returnTrip(
  ({Graph graph, Map data, Set<String> known, Set<String> closed}) input,
) {
  final g = input.graph;
  final points = input.data['fixes'] as List;
  if (points.isEmpty) return null;
  final first = points.where((p) => p[3] > 0 && p[3] <= 20).firstOrNull;
  final last = points.last;
  if (first == null ||
      last[3] <= 0 ||
      last[3] > 20 ||
      input.data['now'] - last[2] > 20000) {
    return null;
  }
  final a = g.project(first[0], first[1]), b = g.project(last[0], last[1]);
  final home = g.nearest(a), from = g.nearest(b);
  if (g.nodes[home]!.distanceTo(a) > 35 || g.nodes[from]!.distanceTo(b) > 35) {
    return null;
  }
  final used = processDraft((graph: g, data: input.data)).path.toSet();
  final path = wayBack(g, from, home, used, input.known, input.closed);
  if (path.isEmpty && from != home) return null;
  return (
    destination: home,
    path: path,
    fresh: g.fresh(path, {...input.known, ...used}),
    retraced: g.length(path.where(used.contains)),
  );
}
