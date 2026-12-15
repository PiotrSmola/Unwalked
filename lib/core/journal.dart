import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../domain/achievements.dart';
import '../domain/graph.dart';
import '../domain/city.dart';
import '../domain/exploration.dart';
import 'database.dart';

class Entry {
  Entry(this.walk, Iterable<String> path) : path = List.unmodifiable(path);
  final Walk walk;
  final List<String> path;
  DateTime get date => DateTime.fromMillisecondsSinceEpoch(walk.start);
  Map<String, dynamic> toJson() => {'record': walk.toJson(), 'path': path};
}

class Progress {
  Progress(this.graph, List<Entry> all) {
    known.addAll(graph.initial);
    for (final e in all) {
      final city = City.forKey(e.walk.area);
      if (city != null) {
        final ids = _cities[city] ??= {};
        for (final id in e.path) {
          if (ids.length >= 25) break;
          ids.add(id);
        }
      }
      if (e.walk.area != graph.key) continue;
      history.add(e);
      var gained = 0;
      for (final id in e.path) {
        if (!graph.edges.containsKey(id)) {
          throw const FormatException('Unknown edge');
        }
        if (known.add(id)) {
          first[id] = e.date;
          gained += graph.edges[id]!.mm;
        }
      }
      gains[e.walk.id] = gained;
    }
  }
  final Graph graph;
  final _cities = <City, Set<String>>{};
  final known = <String>{};
  final first = <String, DateTime>{};
  final gains = <String, int>{};
  final history = <Entry>[];
  int get covered => graph.length(known);
  late final achievements = Achievements(
    history.map(
      (e) => (
        start: e.date,
        durationMs: e.walk.duration,
        distanceMm: e.walk.distance,
        newMm: gains[e.walk.id]!,
      ),
    ),
    covered: covered,
    total: graph.total,
    cities: _cities.map((city, ids) => MapEntry(city, ids.length)),
  );

  late final explorer = Explorer(
    discovered: covered - graph.length(graph.initial),
    walked: history.fold(0, (total, e) => total + e.walk.distance),
  );

  Footprint at(int walks) =>
      Footprint(graph, history.take(walks).map((e) => e.path));

  // During playback only process the walks between the two slider positions.
  Footprint seek(Footprint current, int from, int to) {
    if (from == to) return current;
    final rewind = to < from;
    if (rewind && from - to >= to) return at(to);
    final delta = rewind
        ? history.getRange(to, from)
        : history.getRange(from, to);
    return Footprint(
      graph,
      delta.map((e) => e.path),
      previous: current,
      rewind: rewind,
    );
  }

  WalkReport report(DateTime period, {required bool annual}) {
    final report = WalkReport();
    for (final e in history) {
      final d = e.date;
      if (d.year != period.year || (!annual && d.month != period.month)) {
        continue;
      }
      report.add(
        d,
        e.walk.distance,
        e.walk.duration,
        gains[e.walk.id]!,
        annual: annual,
      );
    }
    if (report.count > 0) {
      final firstDay = DateTime(period.year, annual ? 1 : period.month);
      final end = annual
          ? DateTime(period.year + 1)
          : DateTime(period.year, period.month + 1);
      Set<Achievement> before(DateTime limit) => Progress(
        graph,
        history.takeWhile((e) => e.date.isBefore(limit)).toList(),
      ).achievements.earned;
      report.badges.addAll(before(end).difference(before(firstDay)));
    }
    return report;
  }

  int week(DateTime now) {
    final monday = DateTime(now.year, now.month, now.day - now.weekday + 1);
    final next = DateTime(monday.year, monday.month, monday.day + 7);
    return graph.length(
      first.keys.where(
        (id) => !first[id]!.isBefore(monday) && first[id]!.isBefore(next),
      ),
    );
  }
}

class Journal {
  const Journal(this.records, this.prefs);
  final List<Entry> records;
  final Map<String, String> prefs;
  Set<String> closed(Graph g) => {
    ...(jsonDecode(prefs['closed.${g.key}'] ?? '[]') as List).cast<String>(),
  };

  List<Achievement> pins(Progress progress) =>
      progress.achievements.pins(prefs['pins.${progress.graph.key}']);

  String backup() {
    final body = {
      'schema': 1,
      'records': records.map((e) => e.toJson()).toList(),
      'settings': prefs,
    };
    return jsonEncode({
      ...body,
      'sha256': sha256.convert(utf8.encode(jsonEncode(body))).toString(),
    });
  }

  static Journal preview(String text, List<Graph> maps) {
    try {
      final data = jsonDecode(text) as Map<String, dynamic>;
      final hash = data.remove('sha256');
      if (data['schema'] != 1 ||
          hash != sha256.convert(utf8.encode(jsonEncode(data))).toString()) {
        throw const FormatException();
      }
      final catalog = {for (final g in maps) g.key: g};
      final ids = <String>{};
      final records = <Entry>[];
      bool legal(String s) => RegExp(r'^[a-zA-Z0-9:@._-]{1,120}$').hasMatch(s);
      for (final item in data['records']) {
        final walk = Walk.fromJson(item['record']);
        final graph = catalog[walk.area];
        final path = List<String>.from(item['path']);
        if (!legal(walk.id) ||
            !ids.add(walk.id) ||
            !legal(walk.area) ||
            walk.duration < 0 ||
            walk.duration > 604800000 ||
            walk.start < 0 ||
            walk.start > 4102444800000 ||
            walk.distance < 0 ||
            walk.distance > 1000000000 ||
            walk.uncertain < 0 ||
            walk.gaps < 0 ||
            path.any(
              (s) =>
                  !legal(s) || (graph != null && !graph.edges.containsKey(s)),
            )) {
          throw const FormatException();
        }
        records.add(Entry(walk, path));
      }
      final prefs = Map<String, String>.from(data['settings']);
      for (final MapEntry(:key, :value) in prefs.entries) {
        if (key.startsWith('pins.') && legal(key.substring(5))) {
          Achievements.parsePins(value);
          continue;
        }
        final ok = switch (key) {
          'locale' => ['system', 'pl', 'en'].contains(value),
          'theme' => ['system', 'light', 'dark'].contains(value),
          'goal' => ['300', '500', '1000', '2000', '5000'].contains(value),
          'area' => legal(value),
          _ =>
            key.startsWith('closed.') &&
                legal(key.substring(7)) &&
                (jsonDecode(value) as List).cast<String>().every(
                  (s) =>
                      legal(s) &&
                      (catalog[key.substring(7)]?.edges.containsKey(s) ?? true),
                ),
        };
        if (!ok) throw const FormatException();
      }
      return Journal(records, prefs);
    } catch (_) {
      throw const FormatException('Invalid backup');
    }
  }
}

class Repository {
  Repository(this.db);
  final WalkDatabase db;

  Selectable<QueryRow> _history() => db.customSelect(
    '''
      SELECT w.*, s.edge FROM walks w LEFT JOIN steps s ON w.id = s.walk
      ORDER BY w.start, w.id, s.sequence
    ''',
    readsFrom: {db.walks, db.steps, db.preferences},
  );

  Stream<Journal> watch() => _history().watch().asyncMap(_read);

  Future<Journal> _read(List<QueryRow> rows) async {
    final walks = <String, Walk>{}, steps = <String, List<String>>{};
    for (final row in rows) {
      final id = row.read<String>('id');
      walks.putIfAbsent(id, () => db.walks.map(row.data));
      final edge = row.readNullable<String>('edge');
      if (edge != null) (steps[id] ??= []).add(edge);
    }
    final prefs = await db.select(db.preferences).get();
    return Journal(
      [for (final w in walks.values) Entry(w, steps[w.id] ?? [])],
      {for (final p in prefs) p.name: p.value},
    );
  }

  Future<void> changePin(
    Graph graph,
    Achievement badge, {
    bool unpin = false,
    Achievement? replace,
  }) => db.transaction(() async {
    final journal = await _read(await _history().get());
    final awards = Progress(graph, journal.records).achievements;
    final key = 'pins.${graph.key}';
    await set(
      key,
      awards.changePins(
        journal.prefs[key],
        badge,
        unpin: unpin,
        replace: replace,
      ),
    );
  });

  Future<bool> contains(String id) async =>
      await (db.select(
        db.walks,
      )..where((w) => w.id.equals(id))).getSingleOrNull() !=
      null;

  Future<void> save(Entry entry) => db.transaction(() async {
    final walk = entry.walk;
    if (await contains(walk.id)) {
      final previous = await (db.select(
        db.walks,
      )..where((w) => w.id.equals(walk.id))).getSingle();
      final steps =
          await (db.select(db.steps)
                ..where((s) => s.walk.equals(walk.id))
                ..orderBy([(s) => OrderingTerm.asc(s.sequence)]))
              .get();
      if (previous != walk ||
          jsonEncode(steps.map((s) => s.edge).toList()) !=
              jsonEncode(entry.path)) {
        throw const FormatException('Conflicting walk');
      }
      return;
    }
    await db.into(db.walks).insert(walk);
    await db.batch(
      (b) => b.insertAll(db.steps, [
        for (final (i, id) in entry.path.indexed)
          Step(walk: walk.id, sequence: i, edge: id),
      ]),
    );
  });
  Future<void> remove(String id) async {
    await (db.delete(db.walks)..where((w) => w.id.equals(id))).go();
  }

  Future<void> set(String key, String value) async {
    await db
        .into(db.preferences)
        .insertOnConflictUpdate(Preference(name: key, value: value));
  }

  Future<void> restore(Journal source) => db.transaction(() async {
    for (final record in source.records) {
      await save(record);
    }
    for (final p in source.prefs.entries) {
      await set(p.key, p.value);
    }
  });
}
