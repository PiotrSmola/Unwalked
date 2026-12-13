import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unwalked/core/device.dart';
import 'package:unwalked/core/journal.dart';
import 'package:unwalked/domain/graph.dart';

void main() {
  final graph = Graph(
    key: 'trial@1',
    start: 'a',
    origin: const XY(22, 50),
    nodes: const {'a': XY(0, 0), 'b': XY(25, 0)},
    roads: [
      Edge('ab', 'a', 'b', 25000, '', [const XY(0, 0), const XY(25, 0)]),
    ],
  );
  Entry recover({bool reverse = false, bool pause = false}) {
    const codec = StandardMessageCodec();
    final dx = 5 / (6371000 * pi / 180 * cos(50 * pi / 180));
    final raw = codec.encodeMessage({
      'state': 'draft',
      'id': reverse ? 'back' : 'out',
      'area': graph.key,
      'start': 1780000000000,
      'duration': 20000,
      'fixes': [
        for (var i = 0; i <= 5; i++)
          [
            50.0,
            22.0 + (reverse ? 5 - i : i) * dx,
            i * 4000,
            4.0,
            pause && i > 2 ? 1 : 0,
          ],
      ],
    });
    return processDraft((graph: graph, data: codec.decodeMessage(raw) as Map));
  }

  test('Android samples in either direction discover a single edge', () {
    final trips = [recover(), recover(reverse: true)];
    for (final entry in trips) {
      expect(entry.path, ['ab']);
      expect(entry.walk.distance, 25000);
      expect(entry.walk.duration, 20000);
      expect(entry.walk.gaps, 0);
    }
    final encoded = Journal(trips, {}).backup();
    expect(encoded, isNot(contains('fixes')));
    expect(encoded, isNot(contains('22.000')));
    final restored = Journal.preview(encoded, [graph]);
    final progress = Progress(graph, restored.records);
    expect(progress.gains, {'out': 25000, 'back': 0});
    expect(progress.covered, 25000);
  });

  test('A pause splits even consecutive positions with good accuracy', () {
    final walk = recover(pause: true);
    expect(walk.path, isEmpty);
    expect(walk.walk.gaps, 1);
    expect(walk.walk.distance, 20000);
  });
}
