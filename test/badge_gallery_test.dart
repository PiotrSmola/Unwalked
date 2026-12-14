import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unwalked/app.dart';
import 'package:unwalked/core/device.dart';
import 'package:unwalked/core/journal.dart';
import 'package:unwalked/domain/achievements.dart';
import 'package:unwalked/domain/graph.dart';
import 'package:unwalked/ui/badge_art.dart';
import 'package:unwalked/ui/badge_gallery.dart';
import 'package:unwalked/ui/home.dart';

import 'graph_test.dart' show demo;

/// Synchronous view updates here, SQLite transactions in achievements_test.
class _TestRepository extends Fake implements Repository {
  _TestRepository(this.log);
  final ValueNotifier<Journal> log;

  @override
  Future<void> changePin(
    Graph graph,
    Achievement badge, {
    bool unpin = false,
    Achievement? replace,
  }) async {
    final current = log.value;
    final key = 'pins.${graph.key}';
    final value = Progress(graph, current.records).achievements.changePins(
      current.prefs[key],
      badge,
      unpin: unpin,
      replace: replace,
    );
    log.value = Journal(current.records, {...current.prefs, key: value});
  }
}

void main() {
  for (final locale in ['pl', 'en']) {
    testWidgets('Pin, replace, switch to map and unpin in $locale', (
      tester,
    ) async {
      final pl = locale == 'pl';
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      tester.view.physicalSize = pl
          ? const Size(320, 640)
          : const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = pl ? 2 : 1;
      addTearDown(() {
        debugDefaultTargetPlatformOverride = null;
        tester.view.reset();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });
      final g = demo();
      final walk = simulate((
        graph: g,
        start: g.start,
        path: g.examples['A']!,
        now: DateTime(2026, 1, 1, 5).millisecondsSinceEpoch,
      ));
      final log = ValueNotifier(
        Journal([walk], {'locale': locale, 'theme': pl ? 'dark' : 'light'}),
      );
      addTearDown(log.dispose);
      final repo = _TestRepository(log);
      await tester.pumpWidget(
        shell(
          prefs: log.value.prefs,
          home: ValueListenableBuilder(
            valueListenable: log,
            builder: (context, value, _) =>
                Home(repo: repo, log: value, maps: [g]),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> tap(Finder f) async {
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      Finder key(String k) => find.byKey(ValueKey(k));
      await tap(find.byIcon(Icons.emoji_events_outlined).last);
      expect(find.byType(TrailBadge), findsNWidgets(20));
      await tap(key('badge-wholeMap'));
      final pin = find.text(pl ? 'Przypnij na mapie' : 'Pin to map');
      expect(pin, findsNothing);
      await tap(find.text(pl ? 'Zamknij' : 'Close'));
      for (final b in Achievement.values.take(4)) {
        await tap(key('badge-${b.name}'));
        await tap(pin);
      }
      await tap(key('badge-earlyBird'));
      expect(pin, findsNothing);
      await tap(key('pin-newTrail'));
      final p = Progress(g, [walk]);
      expect(log.value.pins(p), [
        Achievement.firstWalk,
        Achievement.earlyBird,
        Achievement.kilometre,
        Achievement.steadyPace,
      ]);
      await tap(find.byIcon(Icons.map_outlined).last);
      expect(find.byType(PinnedBadges), findsOneWidget);
      expect(find.byType(TrailBadge), findsNWidgets(4));
      expect(find.text(pl ? 'Ranny ptak' : 'Early bird'), findsNothing);
      await tap(key('pin-earlyBird'));
      await tap(find.text(pl ? 'Odepnij odznakę' : 'Unpin badge'));
      expect(find.byType(TrailBadge), findsNWidgets(3));
      await tap(find.byIcon(Icons.emoji_events_outlined).last);
      await tap(find.text(pl ? 'Przypięte 3/4' : 'Pinned 3/4'));
      expect(find.byType(TrailBadge), findsNWidgets(3));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
