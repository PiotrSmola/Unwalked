import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unwalked/core/atlas.dart';
import 'package:unwalked/core/database.dart';
import 'package:unwalked/core/journal.dart';
import 'package:unwalked/domain/achievements.dart';
import 'package:unwalked/domain/city.dart';
import 'package:unwalked/domain/graph.dart';
import 'package:unwalked/domain/planner.dart';

import 'graph_test.dart' show demo, city;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Flutter bundles the training graph and each lazy map package',
    () async {
      final catalog = await readAtlas();
      expect(catalog.first, isA<Graph>());
      expect(catalog.first.isDemo, isTrue);
      expect(catalog.skip(1), everyElement(isA<PackedCity>()));
      expect(
        catalog.skip(1).map((a) => a.key),
        unorderedEquals(City.values.map((c) => c.key)),
      );
      final pack = catalog.singleWhere((a) => a.key == City.warszawa.key);
      final g = await openArea(pack);
      expect(g.key, pack.key);
      expect(g.edges, isNotEmpty);
    },
  );

  test('All 18 regional badges are tied to routable verified packages', () {
    expect(City.values.length, 18);
    final log = <Entry>[];
    for (final region in City.values) {
      final info = File('${region.folder}/manifest.json').readAsStringSync();
      final data = File('${region.folder}/graph.json').readAsBytesSync();
      final area = PackedCity(region, info);
      final g = Graph.city(info, data);
      expect(g.key, area.key);
      expect(g.bytes, area.bytes);
      expect(g.nodes[g.start]!.magnitude, lessThan(500), reason: region.name);
      final paths = plan(g, g.start, 2000, {}, {});
      expect(paths, isNotEmpty, reason: region.name);
      final back = closeGaps(g, g.start, 1500, {}, {});
      expect(g.length(back), inInclusiveRange(1, 1500000));
      var node = g.start;
      for (final id in back) {
        final edge = g.edges[id]!;
        expect([edge.a, edge.b], contains(node));
        node = edge.other(node);
      }
      expect(node, g.start);
      final e = Entry(
        Walk(
          id: region.name,
          area: g.key,
          start: 100,
          duration: 1500000,
          distance: g.length(paths.first),
          gaps: 0,
          uncertain: 0,
        ),
        paths.first,
      );
      final badge = Achievement.regional.singleWhere((b) => b.city == region);
      expect(
        Progress(g, [e]).achievements.has(badge),
        isTrue,
        reason: region.name,
      );
      log.add(e);
    }
    final session = Progress(demo(), log);
    expect(session.achievements.earned, containsAll(Achievement.regional));
    expect(session.history, isEmpty);
    expect(session.explorer.xp, 0);
  }, timeout: const Timeout(Duration(minutes: 4)));

  test('Regional pins work across areas, survive backup and are revoked when evidence disappears', () async {
    final training = demo(), g = city();
    final walk = Walk(
      id: 'original',
      area: g.key,
      start: 101,
      duration: 600000,
      distance: 700000,
      gaps: 0,
      uncertain: 0,
    );
    final ids = g.edges.keys.take(25).toList();
    final a = Entry(walk, [...ids.take(24), ...ids.take(24)]);
    final b = Entry(walk.copyWith(id: 'last', start: 102), [ids.last]);
    const badge = Achievement.rzeszow;
    expect(Progress(training, [a]).achievements.progress(badge), 24);
    final repo = Repository(WalkDatabase(NativeDatabase.memory()));
    addTearDown(repo.db.close);
    await repo.save(a);
    await expectLater(repo.changePin(training, badge), throwsStateError);
    await repo.save(b);
    await repo.changePin(training, badge);
    final before = await repo.watch().first;
    final restored = await previewBackup(before.backup(), [training, g]);
    expect(restored.pins(Progress(training, restored.records)), [badge]);
    expect(restored.pins(Progress(g, restored.records)), isEmpty);
    await repo.remove('last');
    final after = await repo.watch().first;
    expect(after.pins(Progress(training, after.records)), isEmpty);
    final broken = Journal([
      Entry(walk, ['fake']),
    ], {});
    await expectLater(
      previewBackup(broken.backup(), [g]),
      throwsFormatException,
    );
  });
}
