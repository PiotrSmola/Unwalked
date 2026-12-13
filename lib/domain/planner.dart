import 'dart:math';

import 'package:collection/collection.dart';

import 'graph.dart';

typedef _Entry = ({String node, int cost});

class _Tree {
  final Map<String, int> cost = {};
  final Map<String, Edge> via = {};
  final String root;
  _Tree(
    this.root,
    Map<String, List<Edge>> links,
    int budget, {
    Set<String> used = const {},
    String? goal,
  }) {
    final queue = HeapPriorityQueue<_Entry>((a, b) {
      final c = a.cost.compareTo(b.cost);
      return c == 0 ? a.node.compareTo(b.node) : c;
    });
    cost[root] = 0;
    queue.add((node: root, cost: 0));
    while (queue.isNotEmpty) {
      final p = queue.removeFirst();
      if (cost[p.node] != p.cost) continue;
      if (p.node == goal) break;
      for (final edge in links[p.node] ?? const <Edge>[]) {
        final node = edge.other(p.node);
        final next = p.cost + edge.mm * (used.contains(edge.id) ? 3 : 1);
        if (next > budget || next >= (cost[node] ?? budget + 1)) continue;
        via[node] = edge;
        cost[node] = next;
        queue.add((node: node, cost: next));
      }
    }
  }

  List<String> to(String node) {
    final result = <String>[];
    while (node != root) {
      final edge = via[node]!;
      result.add(edge.id);
      node = edge.other(node);
    }
    return result.reversed.toList();
  }
}

/// Undirected access is a condition for inclusion in the local map package.
/// All budgets are millimetres. Penalties only affect search, never scoring.
List<List<String>> plan(
  Graph g,
  String start,
  int metres,
  Set<String> known,
  Set<String> closed,
) {
  final target = metres * 1000, limit = metres * 1100;
  final ranked =
      <String, ({List<String> path, int fresh, int repeats, int error})>{};
  void add(List<String> path) {
    if (path.isEmpty || path.any(closed.contains)) return;
    final mm = g.length(path);
    if ((mm - target).abs() > metres * 100) return;
    final unique = path.toSet(), repeated = mm - g.length(unique);
    if (repeated > mm * 0.35) return;
    final key = (unique.toList()..sort()).join('|');
    if (ranked.containsKey(key) && ranked[key]!.repeats <= repeated) return;
    ranked[key] = (
      path: path,
      fresh: g.fresh(path, known),
      repeats: repeated,
      error: (target - mm).abs(),
    );
  }

  if (g.isDemo && start == g.start && metres == 2000) {
    g.examples.values.forEach(add);
  }
  if (ranked.isEmpty) {
    final links = <String, List<Edge>>{};
    for (final e in g.edges.values) {
      if (closed.contains(e.id)) continue;
      (links[e.a] ??= []).add(e);
      (links[e.b] ??= []).add(e);
    }
    final tree = _Tree(start, links, limit ~/ 2);
    final choices = <int, ({String id, double score})>{};
    for (final entry in tree.cost.entries) {
      if (entry.key == start) continue;
      final delta = g.nodes[entry.key]! - g.nodes[start]!;
      final sector = ((atan2(delta.y, delta.x) + pi) * 6 / pi).floor() % 12;
      for (int ring = 0; ring < 2; ring++) {
        final key = ring * 12 + sector;
        final score =
            (entry.value - target * (ring == 0 ? 0.46 : 0.31)).abs() +
            (links[entry.key]!.every((e) => known.contains(e.id))
                ? target * 0.03
                : 0);
        if (!choices.containsKey(key) || score < choices[key]!.score) {
          choices[key] = (id: entry.key, score: score);
        }
      }
    }
    final points = choices.values.map((e) => e.id).toSet();
    for (final a in points) {
      final out = tree.to(a);
      final middle = _Tree(a, links, limit, used: out.toSet());
      if (middle.cost.containsKey(start)) add([...out, ...middle.to(start)]);
      for (final b in points) {
        if (a == b || !middle.cost.containsKey(b)) continue;
        final part = middle.to(b);
        add([...out, ...part, ...tree.to(b).reversed]);
      }
    }
  }
  final entries = ranked.entries.toList()
    ..sort((a, b) {
      final x = a.value, y = b.value;
      if (x.fresh != y.fresh) return y.fresh.compareTo(x.fresh);
      if (x.repeats != y.repeats) return x.repeats.compareTo(y.repeats);
      if (x.error != y.error) return x.error.compareTo(y.error);
      return a.key.compareTo(b.key);
    });
  return entries.take(2).map((e) => e.value.path).toList();
}
