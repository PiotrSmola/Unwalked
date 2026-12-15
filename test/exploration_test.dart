import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:unwalked/core/device.dart';
import 'package:unwalked/core/journal.dart';
import 'package:unwalked/domain/exploration.dart';
import 'package:unwalked/domain/graph.dart';
import 'package:unwalked/domain/planner.dart';

import 'graph_test.dart' show demo, city;

void main() {
  final g = demo();
  Entry trip(DateTime d) => simulate((
    graph: g,
    start: g.start,
    path: g.examples['A']!,
    now: d.millisecondsSinceEpoch,
  ));
  test('Calendar, heat and XP ignore initial coverage and recount after a deletion', () {
    final jan = trip(DateTime(2026, 1, 1)),
        feb = trip(DateTime(2026, 2, 28, 12)),
        dec = trip(DateTime(2025, 12, 31, 23, 59));
    final p = Progress(g, [dec, jan, feb]);
    expect(p.at(0).known, g.initial);
    expect(p.at(0).visits, isEmpty);
    expect(p.at(2).visits.values, everyElement(2));
    expect(p.at(2).known, p.known);
    final year = p.report(jan.date, annual: true);
    expect(year.count, 2);
    expect(year.days.length, 2);
    expect(year.distance, 4000000);
    expect(year.periodDistances, {1: 2000000, 2: 2000000});
    expect(year.longest, 2000000);
    expect(year.gained, 0);
    expect(p.report(DateTime(2026, 3), annual: false).count, 0);
    expect(p.report(jan.date, annual: false).duration, jan.walk.duration);
    expect(p.explorer.xp, 200);
    expect(
      Progress(g, [jan, feb]).report(jan.date, annual: false).gained,
      1400000,
    );
    expect(Progress(g, []).explorer.xp, 0);
    expect(
      Progress(g, [
        Entry(jan.walk, ['AB', 'AB']),
      ]).at(1).visits['AB'],
      2,
    );
  });
  test('Scrubbing forward and backward agrees with a full replay', () {
    final p = Progress(g, [
      for (int day = 1; day <= 8; day++) trip(DateTime(2026, 2, day)),
      Entry(trip(DateTime(2026, 2, 9)).walk, ['KL', 'KL']),
    ]);
    var from = 0;
    var view = p.at(from);
    for (final to in [2, 3, 7, 9, 8, 7, 4, 0, 9, 1, 1, 5, 4]) {
      final next = p.seek(view, from, to);
      expect(view.visits, p.at(from).visits);
      expect(next.visits, p.at(to).visits);
      expect(next.known, p.at(to).known);
      view = next;
      from = to;
    }
  });
  test('Level thresholds retain partial progress', () {
    for (var i = 1; i < 200; i++) {
      final level = Explorer(
        discovered: Explorer.threshold(i) * 10000,
        walked: 0,
      );
      expect(level.level, i);
      expect(level.fraction, 0);
      expect(Explorer(discovered: level.next * 10000 - 1, walked: 0).level, i);
    }
  });
  String end(Graph a, String at, List<String> path) {
    for (final id in path) {
      final e = a.edges[id]!;
      expect([e.a, e.b], contains(at));
      at = e.other(at);
    }
    return at;
  }

  test('Closing a gap handles a dead end and honours budget, exclusions and exhaustion', () {
    final known = {...g.edges.keys}..remove('KL');
    expect(closeGaps(g, 'L', 399, known, {}), isEmpty);
    expect(closeGaps(g, 'L', 400, known, {}), ['KL', 'KL']);
    expect(closeGaps(g, 'L', 1000, known, {'KL'}), isEmpty);
    expect(closeGaps(g, g.start, 1000, g.edges.keys.toSet(), {}), isEmpty);
    for (final a in [g, city()]) {
      final result = closeGaps(a, a.start, 2000, a.initial, {});
      expect(result, isNotEmpty);
      expect(a.fresh(result, a.initial), greaterThan(0));
      expect(a.length(result), lessThanOrEqualTo(2000000));
      expect(end(a, a.start, result), a.start);
    }
  });
  test('Return avoids outbound streets and falls back on a single path', () {
    final result = wayBack(g, 'G', 'K', {'GL', 'KL'}, {}, {});
    expect(end(g, 'G', result), 'K');
    expect(result, isNot(contains('GL')));
    expect(result, isNot(contains('KL')));
    expect(wayBack(g, 'G', 'K', {'GL', 'KL'}, {}, {'FK'}), contains('KL'));
    expect(wayBack(g, 'G', 'K', {}, {}, {'FK', 'KL'}), isEmpty);
  });
  test(
    'Return uses actual GPS endpoints and refuses stale or inaccurate fixes',
    () {
      final a = city(), origin = a.nodes[a.start]!;
      final next = a.nodes.values.firstWhere(
        (p) => p.distanceTo(origin) > 100 && p.distanceTo(origin) < 130,
      );
      List<num> fix(XY p, int time) => [
        a.origin.y - p.y / 6371000 * 180 / pi,
        a.origin.x + p.x / 6371000 * 180 / pi / cos(a.origin.y * pi / 180),
        time,
        3.0,
        0,
      ];
      final data = {
        'fixes': [fix(origin, 0), fix(next, 200000)],
        'now': 200001,
        'id': 'id',
        'start': 1,
        'duration': 200000,
      };
      ReturnTrip? trip() => returnTrip((
        graph: a,
        data: data,
        known: <String>{},
        closed: <String>{},
      ));
      expect(trip()!.destination, a.start);
      data['now'] = 220001;
      expect(trip(), isNull);
      data['now'] = 200001;
      data['fixes'] = [fix(origin, 0), fix(next, 200000)..[3] = 30.0];
      expect(trip(), isNull);
    },
  );
}
