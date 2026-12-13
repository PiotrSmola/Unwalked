import 'package:flutter/services.dart';

import '../domain/graph.dart';
import '../domain/matcher.dart';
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
