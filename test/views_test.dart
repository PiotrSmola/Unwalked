import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unwalked/app.dart';
import 'package:unwalked/core/device.dart';
import 'package:unwalked/core/journal.dart';
import 'package:unwalked/ui/home.dart';
import 'package:unwalked/ui/insights.dart';

import 'graph_test.dart' show demo;

class _Repo extends Fake implements Repository {}

void main() {
  final g = demo();
  Entry sample(int year, int month) => simulate((
    graph: g,
    start: g.start,
    path: g.examples['A']!,
    now: DateTime(year, month, 1, 7).millisecondsSinceEpoch,
  ));
  final now = DateTime.now();
  final p = Progress(g, [
    sample(now.year - 1, 12),
    sample(now.year, now.month),
  ]);
  test('Report assigns new badges once, excluding initial awards', () {
    final first = p.report(DateTime(now.year - 1), annual: true);
    expect(
      first.badges,
      p.achievements.earned
          .difference(Progress(g, []).achievements.earned)
          .difference(p.report(now, annual: true).badges),
    );
    expect(first.badges, isNotEmpty);
    expect(
      first.badges.intersection(p.report(now, annual: true).badges),
      isEmpty,
    );
  });

  for (final lang in ['pl', 'en']) {
    testWidgets('Timeline, heat and reports at 200% in $lang', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(() {
        tester.view.reset();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });
      Future<void> tap(Finder f) async {
        if (f.evaluate().isEmpty) {
          await tester.dragFrom(const Offset(9, 540), const Offset(0, -460));
          await tester.pumpAndSettle();
        }
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      final prefs = {'locale': lang};
      await tester.pumpWidget(shell(home: MapViews(p), prefs: prefs));
      await tester.pumpAndSettle();
      await tap(find.text(lang == 'pl' ? 'Heatmapa' : 'Heatmap'));
      await tap(find.byIcon(Icons.skip_previous_rounded));
      expect(find.text('1 / 2'), findsOneWidget);
      await tap(find.byIcon(Icons.skip_previous_rounded));
      expect(find.text('0 / 2'), findsOneWidget);
      await tap(find.byIcon(Icons.play_arrow_rounded));
      await tester.pump(const Duration(milliseconds: 1100));
      expect(find.text('1 / 2'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1100));
      expect(find.text('2 / 2'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(shell(home: Reports(p), prefs: prefs));
      await tester.pumpAndSettle();
      await tap(find.text(lang == 'pl' ? 'Rok' : 'Year'));
      await tap(find.byIcon(Icons.chevron_left));
      expect(find.text('${now.year - 1}'), findsOneWidget);
      final december = DateFormat.yMMMM(lang)
          .format(DateTime(now.year - 1, 12));
      final link = find.widgetWithText(ListTile, december);
      await tester.scrollUntilVisible(
        link,
        310,
        scrollable: find.byType(Scrollable).first,
      );
      await tap(link);
      expect(find.text(december).hitTestable(), findsOneWidget);
      expect(find.text(lang == 'pl' ? 'Miesiąc' : 'Month'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets(
    'Live walk asks for a fresh snapshot and exits the return path without stopping GPS',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final messenger = tester.binding.defaultBinaryMessenger;
      const channel = MethodChannel('pl.piotrsmola.unwalked/walk/events');
      final commands = <String>[];
      final data = {
        'state': 'recording',
        'area': g.key,
        'id': 'test',
        'lat': -0.00179864,
        'lon': 0.00179864,
        'accuracy': 3.0,
        'distance': 400000,
        'duration': 320000,
      };
      messenger.setMockMethodCallHandler(channel, (call) async => null);
      messenger.setMockMethodCallHandler(walkChannel, (call) async {
        commands.add(call.method);
        if (call.method == 'status') return data;
        if (call.method == 'snapshot') {
          return {
            ...data,
            'start': 0,
            'now': 100001,
            'fixes': [
              [0.0, 0.0, 0, 3.0, 0],
              [-0.00179864, 0.00179864, 100000, 3.0, 0],
            ],
          };
        }
        throw StateError(call.method);
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(channel, null);
        messenger.setMockMethodCallHandler(walkChannel, null);
        debugDefaultTargetPlatformOverride = null;
      });
      await tester.pumpWidget(
        shell(
          home: Home(repo: _Repo(), log: const Journal([], {}), maps: [g]),
        ),
      );
      await tester.pumpAndSettle();
      final back = find.text('Find another way back');
      await tester.ensureVisible(back);
      await tester.pumpAndSettle();
      await tester.tap(back);
      await tester.pump();
      await tester.runAsync(() async {
        for (int i = 0; i < 50; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await tester.pump();
          if (find.text('Exit return mode').evaluate().isNotEmpty) break;
        }
      });
      await tester.pumpAndSettle();
      final exit = find.text('Exit return mode');
      expect(exit, findsOneWidget);
      await tester.ensureVisible(exit);
      await tester.pumpAndSettle();
      await tester.tap(exit);
      await tester.pumpAndSettle();
      expect(exit, findsNothing);
      expect(commands, ['status', 'snapshot']);
      await tester.pumpWidget(const SizedBox.shrink());
      debugDefaultTargetPlatformOverride = null;
    },
  );
}
