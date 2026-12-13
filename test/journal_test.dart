import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unwalked/core/database.dart';
import 'package:unwalked/core/journal.dart';

import 'graph_test.dart' show demo;

void main() {
  final graph = demo();
  Entry entry(String id, int day) => Entry(
    Walk(
      id: id,
      area: graph.key,
      start: DateTime(2026, 12, day).millisecondsSinceEpoch,
      duration: 1600000,
      distance: 2000000,
      gaps: 0,
      uncertain: 0,
    ),
    graph.examples['A']!,
  );
  test(
    'Restart, unique coverage, first dates and cascading deletion',
    () async {
      final dir = Directory.systemTemp.createTempSync();
      addTearDown(() => dir.deleteSync(recursive: true));
      Repository open() =>
          Repository(WalkDatabase(NativeDatabase(File('${dir.path}/test.db'))));
      var repo = open();
      await repo.save(entry('a', 1));
      await repo.db.close();
      repo = open();
      addTearDown(repo.db.close);
      await repo.save(entry('a', 1));
      await repo.save(entry('b', 8));
      Future<Progress> load() async =>
          Progress(graph, (await repo.watch().first).records);
      final p = await load();
      expect(p.history.length, 2);
      expect(p.covered, 4000000);
      expect(p.week(DateTime(2026, 12, 8)), 0);
      await repo.remove('a');
      expect((await load()).week(DateTime(2026, 12, 8)), 1400000);
      await repo.remove('b');
      expect((await load()).covered, 2600000);
      expect(await repo.db.select(repo.db.steps).get(), isEmpty);
    },
  );
  test(
    'Backup integrity, idempotent restore, conflict rollback and missing maps',
    () async {
      final repo = Repository(WalkDatabase(NativeDatabase.memory()));
      addTearDown(repo.db.close);
      final source = Journal([entry('a', 1)], {'locale': 'pl'});
      final raw = source.backup();
      expect(
        () => Journal.preview(raw.replaceFirst('pl', 'en'), [graph]),
        throwsFormatException,
      );
      final parsed = Journal.preview(raw, []);
      await repo.restore(parsed);
      await repo.restore(parsed);
      await expectLater(
        repo.restore(Journal([entry('c', 1), entry('a', 3)], {})),
        throwsFormatException,
      );
      final j = await repo.watch().first;
      expect(j.records.length, 1);
      expect(j.prefs, source.prefs);
      expect(j.backup(), raw);
    },
  );
}
