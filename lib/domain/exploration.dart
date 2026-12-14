import 'dart:math';

import 'graph.dart';
import 'achievements.dart';

/// One point for every ten newly discovered metres, one for each 100 walked.
/// Integer totals preserve partial kilometres across walks.
class Explorer {
  Explorer({required int discovered, required int walked})
    : discoveryXp = discovered ~/ 10000,
      walkingXp = walked ~/ 100000;
  final int discoveryXp, walkingXp;
  int get xp => discoveryXp + walkingXp;

  static int threshold(int level) => 50 * level * (level - 1);
  int get level => ((1 + sqrt(1 + 8 * xp / 100)) / 2).floor();
  int get next => threshold(level + 1);
  double get fraction => (xp - threshold(level)) / (next - threshold(level));
}

class WalkReport {
  int count = 0, distance = 0, gained = 0, duration = 0, longest = 0;
  final badges = <Achievement>{};
  final days = <int>{};
  final periodDistances = <int, int>{};

  void add(DateTime when, int mm, int ms, int fresh, {required bool annual}) {
    count++;
    distance += mm;
    gained += fresh;
    duration += ms;
    longest = max(longest, mm);
    days.add(when.month * 100 + when.day);
    final bucket = annual ? when.month : when.day;
    periodDistances[bucket] = (periodDistances[bucket] ?? 0) + mm;
  }
}

/// A snapshot counts each visit to an edge. A walk out and back counts twice.
class Footprint {
  Footprint(
    Graph graph,
    Iterable<Iterable<String>> paths, {
    Footprint? previous,
    bool rewind = false,
  }) : visits = {...?previous?.visits} {
    for (final path in paths) {
      for (final id in path) {
        final count = (visits[id] ?? 0) + (rewind ? -1 : 1);
        if (count > 0) {
          visits[id] = count;
        } else {
          visits.remove(id);
        }
      }
    }
    known = {...graph.initial, ...visits.keys};
  }
  late final Set<String> known;
  final Map<String, int> visits;
}
