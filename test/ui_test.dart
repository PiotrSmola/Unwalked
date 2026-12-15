import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unwalked/app.dart';
import 'package:unwalked/core/database.dart';
import 'package:unwalked/core/device.dart';
import 'package:unwalked/core/journal.dart';
import 'package:unwalked/domain/graph.dart';
import 'package:unwalked/ui/area_canvas.dart';
import 'package:unwalked/ui/home.dart';

import 'graph_test.dart' show demo;

void main() {
  testWidgets('GPS away from the plan remains in the fitted map', (
    tester,
  ) async {
    const points = {
      'a': XY(0, 0),
      'b': XY(100, 0),
      'c': XY(980, 0),
      'd': XY(1000, 0),
    };
    final graph = Graph(
      key: 'sample',
      start: 'a',
      nodes: points,
      roads: [
        Edge('plan', 'a', 'b', 100000, '', [points['a']!, points['b']!]),
        Edge('here', 'c', 'd', 20000, '', [points['c']!, points['d']!]),
      ],
    );
    String? selected;
    await tester.pumpWidget(
      shell(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 398,
              child: AreaCanvas(
                graph: graph,
                known: const {},
                route: const ['plan'],
                position: points['d'],
                height: 300,
                onTap: (e) => selected = e.id,
              ),
            ),
          ),
        ),
      ),
    );
    // The full 1 km extent now fits between x=28 and x=328.
    await tester.tapAt(const Offset(325, 141));
    expect(selected, 'here');
    await tester.tapAt(const Offset(43, 141));
    expect(selected, 'plan');
  });

  testWidgets('A transformed street is selected by its visible position', (
    tester,
  ) async {
    final g = demo();
    String? selected;
    await tester.pumpWidget(
      shell(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 398,
              child: AreaCanvas(
                graph: g,
                known: g.initial,
                route: const [],
                height: 300,
                onTap: (e) => selected = e.id,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    // GH midpoint projected around the centre at 1.6x zoom.
    await tester.tapAt(const Offset(105.4, 150));
    expect(selected, 'GH');
    await tester.timedDragFrom(
      const Offset(180, 150),
      const Offset(50, 0),
      const Duration(seconds: 1),
    );
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(135, 150));
    expect(selected, 'GH');
  });
  testWidgets('A and B retain their names when the ranking reverses', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final repo = Repository(WalkDatabase(NativeDatabase.memory()));
    addTearDown(repo.db.close);
    final g = demo();
    final walk = simulate((
      graph: g,
      start: g.start,
      path: g.examples['A']!,
      now: 1,
    ));
    await tester.pumpWidget(
      shell(
        home: Home(repo: repo, log: Journal([walk], {}), maps: [g]),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Loop A'), findsOneWidget);
    expect(find.text('Loop B'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Loop B')).dx,
      lessThan(tester.getTopLeft(find.text('Loop A')).dx),
    );
    debugDefaultTargetPlatformOverride = null;
  });
  for (final locale in ['pl', 'en']) {
    testWidgets('All tabs at 200% in $locale', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      tester.view.physicalSize = const Size(340, 740);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(() {
        debugDefaultTargetPlatformOverride = null;
        tester.view.reset();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });
      final repo = Repository(WalkDatabase(NativeDatabase.memory()));
      addTearDown(repo.db.close);
      final log = Journal([], {
        'locale': locale,
        'theme': locale == 'pl' ? 'dark' : 'light',
      });
      await tester.pumpWidget(
        shell(
          prefs: log.prefs,
          home: Home(repo: repo, log: log, maps: [demo()]),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(
        find.text(locale == 'pl' ? 'Pętla B' : 'Loop B'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(locale == 'pl' ? 'Pętla B' : 'Loop B'));
      await tester.pumpAndSettle();
      for (final icon in [
        Icons.directions_walk_rounded,
        Icons.history_rounded,
        Icons.emoji_events_outlined,
        Icons.map_outlined,
      ]) {
        await tester.tap(find.byIcon(icon).last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
