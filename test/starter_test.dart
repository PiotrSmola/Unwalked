import 'dart:convert';

import 'dart:io';

import 'package:unwalked/domain/discovery.dart';
import 'package:unwalked/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Map<String, dynamic> loadMap() =>
      jsonDecode(File('assets/spacer-demo.json').readAsStringSync())
          as Map<String, dynamic>;
  test('Distinct edges count once and the old map is unchanged', () {
    final graph = loadMap();
    expect(score(graph, 'A'), (fresh: 1400, total: 4400, explored: 4000));
    expect(score(graph, 'B'), (fresh: 800, total: 4400, explored: 3400));
    final nodes = graph['candidates']['A']['nodes'] as List;
    nodes.addAll(nodes.reversed.skip(1).toList());
    expect(score(graph, 'A').fresh, 1400);
  });
  testWidgets('Hide and reveal the example', (tester) async {
    await tester.pumpWidget(Starter(map: loadMap()));
    await tester.pumpAndSettle();
    final btn = find.byKey(const ValueKey('toggle'));
    final answer = find.textContaining('+1400');
    expect(answer, findsNothing);
    await tester.tap(btn);
    await tester.pumpAndSettle();
    expect(answer, findsOneWidget);
    await tester.tap(btn);
    await tester.pumpAndSettle();
    expect(answer, findsNothing);
  });
}
