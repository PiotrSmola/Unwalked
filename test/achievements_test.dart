import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unwalked/core/database.dart';
import 'package:unwalked/core/device.dart';
import 'package:unwalked/core/journal.dart';
import 'package:unwalked/domain/achievements.dart';

import 'graph_test.dart' show demo;

void main() {
  final g = demo();
  Entry trip(int n) => simulate((
    graph: g,
    start: g.start,
    path: g.examples['A']!,
    now: DateTime(2026, 12, 14 + n, 12).millisecondsSinceEpoch,
  ));
  WalkSummary sample(int day, int hour) => (
    start: DateTime(2026, 12, day, hour),
    durationMs: 1200000,
    distanceMm: 5000000,
    newMm: 300000,
  );
  Achievements awards(List<WalkSummary> trips) =>
      Achievements(trips, covered: 1000, total: 1000);

  test('All twenty awards are reachable without a streak', () {
    final trips = [
      for (var i = 0; i < 20; i++) sample(2 * i + 1, i == 0 ? 8 : 18),
    ];
    expect(Achievement.classic, hasLength(20));
    expect(Achievement.regional, hasLength(18));
    expect(awards(trips).earned, containsAll(Achievement.classic));
    expect(Achievements([], covered: 0, total: 1000).earned, isEmpty);
  });

  test('Time boundaries, repeated days and weekends use local dates', () {
    final daytime = awards([
      for (final h in [4, 9, 17]) sample(5, h),
    ]);
    expect(daytime.has(Achievement.earlyBird), isFalse);
    expect(daytime.has(Achievement.nightOwl), isFalse);
    expect(daytime.progress(Achievement.tenDays), 1);
    expect(daytime.progress(Achievement.weekend), 1);
    final weekend = awards([sample(5, 5), sample(6, 18), sample(7, 12)]);
    expect(
      weekend.earned,
      containsAll([
        Achievement.weekend,
        Achievement.earlyBird,
        Achievement.nightOwl,
      ]),
    );
    expect(weekend.progress(Achievement.fourWeeks), 2);
    expect(weekend.progress(Achievement.weekdays), 3);
  });

  test('Coverage and activity thresholds never round up', () {
    for (final n in [25, 50, 75, 100]) {
      final badge = Achievement.values.singleWhere(
        (a) => a.metric == Milestone.coveragePercent && a.target == n,
      );
      expect(
        Achievements([], covered: n * 10 - 1, total: 1000).has(badge),
        isFalse,
      );
      expect(Achievements([], covered: n * 10, total: 1000).has(badge), isTrue);
    }
    final under = awards([
      (
        start: DateTime(2026),
        durationMs: 1199999,
        distanceMm: 9999999,
        newMm: 299999,
      ),
    ]);
    for (final badge in [
      Achievement.tenKm,
      Achievement.steadyPace,
      Achievement.newTrail,
    ]) {
      expect(under.has(badge), isFalse);
    }
  });

  test(
    'Only first discoveries count and removing a walk revokes dependent awards',
    () {
      final before = Progress(g, []).achievements;
      expect(before.earned, {Achievement.quarter, Achievement.half});
      final twice = Progress(g, [trip(0), trip(1)]);
      expect(twice.gains.values, [1400000, 0]);
      expect(
        twice.achievements.earned,
        containsAll([Achievement.kilometre, Achievement.threeQuarters]),
      );
      expect(twice.achievements.progress(Achievement.tenKm), 4000);
      expect(
        Progress(g, [trip(1)]).achievements.has(Achievement.kilometre),
        isTrue,
      );
      expect(before.has(Achievement.kilometre), isFalse);
    },
  );

  test(
    'Pins survive a restart and export, stay ordered and never exceed four',
    () async {
      final dir = Directory.systemTemp.createTempSync();
      addTearDown(() => dir.deleteSync(recursive: true));
      Repository open() => Repository(
        WalkDatabase(NativeDatabase(File('${dir.path}/progress.db'))),
      );
      var repo = open();
      final walk = trip(0);
      await repo.save(walk);
      final p = Progress(g, [walk]);
      final four = Achievement.values.take(4).toList();
      for (final a in four) {
        await repo.changePin(g, a);
      }
      await repo.changePin(g, four.first);
      await expectLater(
        repo.changePin(g, Achievement.wholeMap),
        throwsStateError,
      );
      await expectLater(
        repo.changePin(g, Achievement.quarter),
        throwsStateError,
      );
      await repo.changePin(g, Achievement.quarter, replace: four[1]);
      four[1] = Achievement.quarter;
      await repo.db.close();
      repo = open();
      addTearDown(repo.db.close);
      final saved = await repo.watch().first;
      expect(saved.pins(p), four);
      final parsed = Journal.preview(saved.backup(), [g]);
      expect(parsed.pins(p), four);
      await repo.changePin(g, four[0], unpin: true);
      expect((await repo.watch().first).pins(p), four.skip(1));
      await repo.restore(parsed);
      expect((await repo.watch().first).pins(p), four);
      await repo.remove(walk.walk.id);
      final after = await repo.watch().first;
      expect(after.pins(Progress(g, after.records)), [Achievement.quarter]);
      await repo.changePin(g, Achievement.half);
      expect((await repo.watch().first).pins(Progress(g, [])), [
        Achievement.quarter,
        Achievement.half,
      ]);
    },
  );

  test('Corrupt, duplicate, unknown and excess pins invalidate a backup', () {
    for (final raw in [
      '[',
      '{}',
      '["unknown"]',
      '["half","half"]',
      jsonEncode(Achievement.values.take(5).map((e) => e.name).toList()),
    ]) {
      final json = Journal([], {'pins.${g.key}': raw}).backup();
      expect(() => Journal.preview(json, [g]), throwsFormatException);
    }
    expect(
      Journal.preview(Journal([], {}).backup(), [g]).pins(Progress(g, [])),
      isEmpty,
    );
    expect(
      Journal([], {'pins.other': '["half"]'}).pins(Progress(g, [])),
      isEmpty,
    );
  });
}
