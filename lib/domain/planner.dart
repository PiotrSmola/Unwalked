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
    Set<String> explored = const {},
    int penalty = 3,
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
        final next =
            p.cost +
            edge.mm *
                (used.contains(edge.id)
                    ? penalty
                    : explored.contains(edge.id)
                    ? 2
                    : 1);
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
    final links = _network(g, closed);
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

Map<String, List<Edge>> _network(Graph g, Set<String> closed) {
  final links = <String, List<Edge>>{};
  for (final edge in g.edges.values) {
    if (closed.contains(edge.id)) continue;
    (links[edge.a] ??= []).add(edge);
    (links[edge.b] ??= []).add(edge);
  }
  return links;
}

/// Visit nearby missing edges, keeping enough distance in reserve for the
/// shortest way home. Unlike leisure loops, a dead end may require backtracking.
List<String> closeGaps(
  Graph g,
  String start,
  int metres,
  Set<String> known,
  Set<String> closed,
) {
  final links = _network(g, closed);
  var budget = metres * 1000;
  final home = _Tree(start, links, budget);
  final path = <String>[];
  final seen = {...known};
  var at = start;
  while (budget > 0) {
    final todo = HeapPriorityQueue<_Entry>((a, b) {
      final order = a.cost.compareTo(b.cost);
      return order != 0 ? order : a.node.compareTo(b.node);
    })..add((node: at, cost: 0));
    final cost = {at: 0};
    final via = <String, Edge>{};
    Edge? target;
    var from = at;
    while (todo.isNotEmpty && target == null) {
      final current = todo.removeFirst();
      if (current.cost != cost[current.node]) continue;
      for (final edge in links[current.node] ?? const <Edge>[]) {
        final next = edge.other(current.node);
        final length = current.cost + edge.mm;
        if (length + (home.cost[next] ?? budget) > budget) continue;
        if (!seen.contains(edge.id)) {
          if (target == null || edge.mm > target.mm) {
            target = edge;
            from = current.node;
          }
        } else if (length < (cost[next] ?? budget + 1)) {
          cost[next] = length;
          via[next] = edge;
          todo.add((node: next, cost: length));
        }
      }
    }
    if (target == null) break;
    final approach = <String>[];
    var node = from;
    while (node != at) {
      final e = via[node]!;
      approach.add(e.id);
      node = e.other(node);
    }
    path.addAll(approach.reversed);
    path.add(target.id);
    seen.add(target.id);
    budget -= cost[from]! + target.mm;
    at = target.other(from);
  }
  return [...path, ...home.to(at).reversed];
}

/// Prioritise a different way back, then new streets. Keep the shortest
/// route available if bridges, exclusions or distance rule out a detour.
List<String> wayBack(
  Graph g,
  String from,
  String to,
  Set<String> outbound,
  Set<String> known,
  Set<String> closed,
) {
  final links = _network(g, closed);
  final direct = _Tree(from, links, g.total, goal: to);
  final distance = direct.cost[to];
  if (distance == null || distance == 0) return [];
  final limit = distance + min<int>(1000000, max<int>(150000, distance ~/ 2));
  var best = direct.to(to);
  (int, int, int) score(List<String> p) => (
    g.length(p.where(outbound.contains)),
    -g.fresh(p, {...known, ...outbound}),
    g.length(p),
  );
  for (final penalty in [2, 5, 12]) {
    final tree = _Tree(
      from,
      links,
      limit * penalty,
      goal: to,
      used: outbound,
      explored: known,
      penalty: penalty,
    );
    if (!tree.cost.containsKey(to)) continue;
    final path = tree.to(to);
    if (g.length(path) > limit) continue;
    final a = score(path), b = score(best);
    if (a.$1 < b.$1 ||
        a.$1 == b.$1 && (a.$2 < b.$2 || a.$2 == b.$2 && a.$3 < b.$3)) {
      best = path;
    }
  }
  return best;
}
