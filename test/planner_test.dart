import 'package:flutter_test/flutter_test.dart';
import 'package:unwalked/domain/planner.dart';

import 'graph_test.dart' show city, demo;

void main() {
  test('Demo ranks A first and closures are binding', () {
    final graph = demo();
    expect(
      plan(graph, 'L', 2000, graph.initial, {}).first,
      graph.examples['A'],
    );
    expect(plan(graph, 'L', 2000, graph.initial, {'KL', 'GL', 'LM'}), isEmpty);
    expect(
      plan(graph, 'L', 2000, graph.initial, {'AF'}).expand((e) => e),
      isNot(contains('AF')),
    );
  });
  test('City proposals form distinct loops and stay on the graph', () {
    final graph = city();
    for (final metres in [1000, 2000, 3000, 5000]) {
      final paths = plan(graph, graph.start, metres, {}, {});
      expect(paths, isNotEmpty, reason: '$metres m');
      for (final path in paths) {
        var node = graph.start;
        for (final id in path) {
          final edge = graph.edges[id]!;
          expect([edge.a, edge.b], contains(node));
          node = edge.other(node);
        }
        expect(node, graph.start);
        expect(
          graph.length(path),
          inInclusiveRange(metres * 900, metres * 1100),
        );
      }
      if (paths.length > 1) {
        expect(paths.first.toSet(), isNot(paths.last.toSet()));
      }
    }
  });
}
