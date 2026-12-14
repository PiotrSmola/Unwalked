import 'dart:convert';
import 'dart:math';

enum Milestone {
  walks,
  bestDiscoveryMetres,
  discoveryMetres,
  longestMinutes,
  mornings,
  evenings,
  weekendDays,
  weekdays,
  distanceMetres,
  minutes,
  weeks,
  days,
  coveragePercent,
}

/// Names are persistent identifiers in preferences and exported backups.
enum Achievement {
  firstWalk(Milestone.walks, 1),
  newTrail(Milestone.bestDiscoveryMetres, 300),
  kilometre(Milestone.discoveryMetres, 1000),
  steadyPace(Milestone.longestMinutes, 20),
  earlyBird(Milestone.mornings, 1),
  nightOwl(Milestone.evenings, 1),
  weekend(Milestone.weekendDays, 2),
  weekdays(Milestone.weekdays, 7),
  fiveWalks(Milestone.walks, 5),
  twentyWalks(Milestone.walks, 20),
  tenKm(Milestone.distanceMetres, 10000),
  twentyFiveKm(Milestone.distanceMetres, 25000),
  hundredKm(Milestone.distanceMetres, 100000),
  fiveHours(Milestone.minutes, 300),
  fourWeeks(Milestone.weeks, 4),
  tenDays(Milestone.days, 10),
  quarter(Milestone.coveragePercent, 25),
  half(Milestone.coveragePercent, 50),
  threeQuarters(Milestone.coveragePercent, 75),
  wholeMap(Milestone.coveragePercent, 100);

  const Achievement(this.metric, this.target);
  final Milestone metric;
  final int target;
}

typedef WalkSummary = ({
  DateTime start,
  int durationMs,
  int distanceMm,
  int newMm,
});

class Achievements {
  Achievements(
    Iterable<WalkSummary> walks, {
    required int covered,
    required int total,
  }) {
    int count = 0, distance = 0, discovered = 0, best = 0;
    int duration = 0, longest = 0, mornings = 0, evenings = 0;
    final days = <DateTime>{}, weeks = <DateTime>{}, weekdays = <int>{};
    for (final w in walks) {
      final d = w.start;
      count++;
      distance += w.distanceMm;
      discovered += w.newMm;
      best = max(best, w.newMm);
      duration += w.durationMs;
      longest = max(longest, w.durationMs);
      if (d.hour >= 5 && d.hour < 9) mornings++;
      if (d.hour >= 18) evenings++;
      // Use local calendar fields, without subtracting 24h across DST changes.
      days.add(DateTime.utc(d.year, d.month, d.day));
      weeks.add(DateTime.utc(d.year, d.month, d.day - d.weekday + 1));
      weekdays.add(d.weekday);
    }
    _values = {
      Milestone.walks: count,
      Milestone.bestDiscoveryMetres: best ~/ 1000,
      Milestone.discoveryMetres: discovered ~/ 1000,
      Milestone.longestMinutes: longest ~/ Duration.millisecondsPerMinute,
      Milestone.mornings: mornings,
      Milestone.evenings: evenings,
      Milestone.weekendDays: weekdays
          .where((d) => d >= DateTime.saturday)
          .length,
      Milestone.weekdays: weekdays.length,
      Milestone.distanceMetres: distance ~/ 1000,
      Milestone.minutes: duration ~/ Duration.millisecondsPerMinute,
      Milestone.weeks: weeks.length,
      Milestone.days: days.length,
      Milestone.coveragePercent: total == 0 ? 0 : covered * 100 ~/ total,
    };
  }

  late final Map<Milestone, int> _values;
  int progress(Achievement badge) => min(_values[badge.metric]!, badge.target);
  bool has(Achievement badge) => progress(badge) == badge.target;
  late final earned = Set<Achievement>.unmodifiable(
    Achievement.values.where(has),
  );

  static const pinLimit = 4;
  static List<Achievement> parsePins(String raw) {
    final names = jsonDecode(raw) as List;
    if (names.length > pinLimit || names.toSet().length != names.length) {
      throw const FormatException('Invalid pin count');
    }
    return [
      for (final name in names) Achievement.values.byName(name as String),
    ];
  }

  /// Deleting a walk can hide a badge. It must not consume a visible slot.
  List<Achievement> pins(String? raw) =>
      raw == null ? [] : parsePins(raw).where(has).toList();

  String changePins(
    String? raw,
    Achievement badge, {
    bool unpin = false,
    Achievement? replace,
  }) {
    final result = pins(raw);
    if (unpin) {
      result.remove(badge);
    } else {
      if (!has(badge)) throw StateError('Badge is locked');
      if (!result.contains(badge)) {
        if (replace != null) {
          final index = result.indexOf(replace);
          if (index < 0) throw StateError('Pin no longer present');
          result[index] = badge;
        } else {
          if (result.length >= pinLimit) throw StateError('No free pin slots');
          result.add(badge);
        }
      }
    }
    return jsonEncode(result.map((b) => b.name).toList());
  }
}
