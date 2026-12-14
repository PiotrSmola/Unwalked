import 'package:flutter_test/flutter_test.dart';
import 'package:unwalked/domain/graph.dart';
import 'package:unwalked/domain/matcher.dart';

import 'graph_test.dart' show demo;

void main() {
  final graph = Graph(
    key: 'block',
    start: 'a',
    nodes: const {'a': XY(0, 0), 'b': XY(25, 0), 'c': XY(0, 8), 'd': XY(25, 8)},
    roads: [
      Edge('ab', 'a', 'b', 25000, '', [const XY(0, 0), const XY(25, 0)]),
      Edge('cd', 'c', 'd', 25000, '', [const XY(0, 8), const XY(25, 8)]),
    ],
  );
  List<Fix> row(double y) => [
    for (int i = 0; i <= 5; i++) Fix(XY(i * 5, y), i * 4000, 5),
  ];
  test('The demo exercises the real matcher', () {
    final g = demo();
    for (final path in g.examples.values) {
      final result = match(g, replay(g, g.start, path));
      expect(result.path, path);
      expect(result.mm, 2000000);
    }
  });
  test('Heat counts a full return from a dead end but discovery is unique', () {
    final twice = match(graph, replay(graph, 'a', ['ab', 'ab']));
    expect(twice.path, ['ab', 'ab']);
    expect(graph.fresh(twice.path, {}), 25000);
    final partial = match(graph, [
      for (final (i, x) in [
        0,
        5,
        10,
        15,
        20,
        25,
        20,
        15,
        10,
        15,
        20,
        25,
      ].indexed)
        Fix(XY(x.toDouble(), 0), i * 4000, 3),
    ]);
    expect(partial.path, ['ab']);
    final thrice = match(graph, replay(graph, 'b', ['ab', 'ab', 'ab']));
    expect(thrice.path, ['ab', 'ab', 'ab']);
  });
  test('Parallel pavements and an ambiguous centre', () {
    expect(match(graph, row(1)).path, ['ab']);
    expect(match(graph, row(7)).path, ['cd']);
    final ambiguous = match(graph, row(4));
    expect(ambiguous.path, isEmpty);
    expect(ambiguous.uncertain, greaterThan(0));
  });
  test('Gap, pause, weak signal and jump do not bridge fragments', () {
    for (final interruption in [
      Fix(const XY(12, 0), 50000, 4),
      Fix(const XY(12, 0), 9000, 40),
      Fix(const XY(400, 0), 9000, 3),
      Fix(const XY(12, 0), 9000, 3, 1),
    ]) {
      final r = match(graph, [
        ...row(0).take(3),
        interruption,
        ...row(0).skip(3),
      ]);
      expect(r.path, isEmpty);
      expect(r.gaps, greaterThan(0));
    }
  });
  test('A ten-minute stop and a partial U-turn earn no street', () {
    final still = match(graph, [
      for (int i = 0; i < 150; i++) Fix(XY(i % 2 + 1, 0), i * 4000, 4),
    ]);
    expect(still.mm, 0);
    final turn = match(graph, [
      for (final (i, x) in [0, 5, 10, 15, 10, 5, 0].indexed)
        Fix(XY(x.toDouble(), 0), i * 4000, 3),
    ]);
    expect(turn.path, isEmpty);
    expect(turn.mm, 30000);
  });
  test('Overpass does not imply a junction, outside points add no streets', () {
    final crossing = Graph(
      key: 'cross',
      start: 'a',
      nodes: {...graph.nodes, 'e': const XY(12, -10), 'f': const XY(12, 10)},
      roads: [
        graph.edges['ab']!,
        Edge('ef', 'e', 'f', 20000, '', [const XY(12, -10), const XY(12, 10)]),
      ],
    );
    expect(
      match(crossing, [
        Fix(const XY(1, 0), 0, 3),
        Fix(const XY(12, 9), 13000, 3),
      ]).path,
      isEmpty,
    );
    expect(match(crossing, row(100)).path, isEmpty);
  });
}
