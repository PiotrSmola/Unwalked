import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:unwalked/domain/graph.dart';

Graph demo() => Graph.demo(File('assets/spacer-demo.json').readAsStringSync());
Graph city() => Graph.city(
  File('assets/rzeszow/manifest.json').readAsStringSync(),
  File('assets/rzeszow/graph.json').readAsBytesSync(),
);

void main() {
  test(
    'Coverage is independent of route order, repeats and supplied scores',
    () {
      final g = demo();
      expect(g.edges.length, 22);
      expect(g.initial.length, 13);
      expect(g.total, 4400000);
      expect(g.length(g.initial), 2600000);
      final a = g.examples['A']!, b = g.examples['B']!;
      expect(g.fresh([...a, ...a.reversed], g.initial), 1400000);
      expect(g.fresh(b, g.initial), 800000);
      expect(g.fresh(a, {...g.initial, ...a}), 0);
      expect(g.length({...g.initial, ...a, ...b}), g.total);
    },
  );
  test('Reject bad endpoints, duplicate ids and invalid loops', () {
    for (final mutate in <void Function(Map)>[
      (m) => m['nodes'].remove('F'),
      (m) => m['edges'].add(m['edges'][0]),
      (m) => m['candidates']['B']['nodes'][2] = 'L',
      (m) => m['edges'][0]['length_m'] = 0,
    ]) {
      final map =
          jsonDecode(File('assets/spacer-demo.json').readAsStringSync()) as Map;
      mutate(map);
      expect(() => Graph.demo(jsonEncode(map)), throwsFormatException);
    }
  });
  test('Installed Rzeszów package is valid, tampering is detected', () {
    final g = city();
    expect(g.edges.length, greaterThan(100));
    expect(
      g.project(50.0376, 22.0044).distanceTo(g.nodes[g.start]!),
      lessThan(100),
    );
    expect(
      () => Graph.city(
        File('assets/rzeszow/manifest.json').readAsStringSync(),
        [0],
      ),
      throwsFormatException,
    );
  });
}
