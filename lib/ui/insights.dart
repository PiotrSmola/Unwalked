import 'dart:async';
import 'dart:math' as math;

import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../core/journal.dart';
import '../domain/exploration.dart';
import 'area_canvas.dart';
import 'badge_art.dart';
import 'badge_copy.dart';
import 'settings.dart' show showSources;
import 'style.dart';

class MapViews extends StatefulWidget {
  const MapViews(this.progress, {super.key, this.heat = false});
  final Progress progress;
  final bool heat;
  @override
  State<MapViews> createState() => _MapViewsState();
}

class _MapViewsState extends State<MapViews> {
  late bool heat = widget.heat;
  late int index = widget.progress.history.length;
  late Footprint view = widget.progress.at(index);
  Timer? timer;

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void seek(int to, {bool playing = false}) {
    if (!playing || to == widget.progress.history.length) {
      timer?.cancel();
      timer = null;
    }
    setState(() {
      view = widget.progress.seek(view, index, to);
      index = to;
    });
  }

  void toggle() {
    if (timer != null) {
      seek(index);
      return;
    }
    if (index == widget.progress.history.length) seek(0);
    setState(() {
      timer = Timer.periodic(
        const Duration(milliseconds: 1050),
        (_) => seek(index + 1, playing: true),
      );
    });
  }

  @override
  Widget build(BuildContext c) {
    final p = widget.progress, g = p.graph, t = c.t;
    final total = p.history.length, covered = g.length(view.known);
    final current = index == 0 ? null : p.history[index - 1];
    final height = (MediaQuery.sizeOf(c).height * .44).clamp(235.0, 480.0);
    return Scaffold(
      appBar: AppBar(title: Text(c.name(g), style: type(19))),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 5, 18, 24),
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    for (final isHeat in [false, true])
                      ChoiceChip(
                        label: Text(isHeat ? t.heat : t.timeline),
                        selected: heat == isHeat,
                        showCheckmark: false,
                        onSelected: (_) {
                          setState(() => heat = isHeat);
                          seek(index);
                        },
                      ),
                  ],
                ),
                gap(12),
                AreaCanvas(
                  graph: g,
                  known: view.known,
                  route: const [],
                  height: height,
                  heat: heat ? view.visits : null,
                  onSources: () => showSources(c),
                  onTap: (e) {
                    if (timer != null) seek(index);
                    final first = p.first[e.id];
                    sheet(c, [
                      Text(
                        e.name.isEmpty ? g.label(e.id) : e.name,
                        style: type(22),
                      ),
                      gap(),
                      spread([
                        Stat(t.length, c.distance(e.mm)),
                        Stat(t.visits, '${view.visits[e.id] ?? 0}'),
                      ]),
                      gap(),
                      Text(
                        g.initial.contains(e.id)
                            ? t.initial
                            : first != null && view.known.contains(e.id)
                            ? '${t.first} · ${c.stamp(first)}'
                            : t.unknown,
                      ),
                    ]);
                  },
                ),
                gap(),
                if (heat)
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    children: [
                      for (final (i, level) in heatLevels.indexed)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 20,
                              height: 6,
                              decoration: BoxDecoration(
                                color: heatColors[i],
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            Text(
                              i == 0
                                  ? '  1×'
                                  : i == heatLevels.length - 1
                                  ? '  $level+'
                                  : '  $level–${heatLevels[i + 1] - 1}',
                              style: type(13),
                            ),
                          ],
                        ),
                    ],
                  )
                else
                  spread([
                    Stat(t.covered, c.percent(covered, g)),
                    Stat(
                      t.added,
                      '+${c.distance(covered - g.length(g.initial))}',
                      color: c.warm,
                    ),
                  ]),
                gap(12),
                Text(
                  heat ? t.heatHint : t.timelineHint,
                  style: type(14, color: c.mute, weight: FontWeight.w500),
                ),
                gap(),
                if (total == 0)
                  Panel(child: Text(t.emptyText))
                else
                  Panel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        spread([
                          Text(
                            current == null
                                ? t.beforeWalks
                                : c.stamp(current.date),
                            style: type(15),
                          ),
                          Text(
                            '$index / $total',
                            style: type(14, color: c.green),
                          ),
                        ]),
                        Slider(
                          min: 0,
                          max: total.toDouble(),
                          value: index.toDouble(),
                          divisions: total,
                          onChanged: (v) => seek(v.round()),
                        ),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 10,
                          children: [
                            IconButton(
                              tooltip: t.previous,
                              onPressed: index > 0
                                  ? () => seek(index - 1)
                                  : null,
                              icon: const Icon(Icons.skip_previous_rounded),
                            ),
                            IconButton.filled(
                              tooltip: timer == null ? t.replay : t.pause,
                              onPressed: toggle,
                              icon: Icon(
                                timer == null
                                    ? Icons.play_arrow_rounded
                                    : Icons.pause,
                              ),
                            ),
                            IconButton(
                              tooltip: t.next,
                              onPressed: index < total
                                  ? () => seek(index + 1)
                                  : null,
                              icon: const Icon(Icons.skip_next_rounded),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Reports extends StatefulWidget {
  const Reports(this.progress, {super.key});
  final Progress progress;
  @override
  State<Reports> createState() => _ReportsState();
}

class _ReportsState extends State<Reports> {
  bool annual = false;
  late final now = DateTime.now();
  late final first = widget.progress.history.firstOrNull?.date ?? now;
  late final last = widget.progress.history.lastOrNull?.date ?? now;
  late DateTime period = DateTime(now.year, now.month);

  void change(int step) => setState(() {
    period = annual
        ? DateTime(period.year + step, period.month)
        : DateTime(period.year, period.month + step);
  });

  @override
  Widget build(BuildContext c) {
    final p = widget.progress, t = c.t;
    final totals = p.report(period, annual: annual);
    final month = DateFormat.yMMMM(t.localeName);
    int ordinal(DateTime d) => d.year * 12 + (annual ? 0 : d.month);
    final min = math.min(ordinal(first), ordinal(now)),
        max = math.max(ordinal(last), ordinal(now));
    final n = annual ? 12 : DateTime(period.year, period.month + 1, 0).day;
    final best = totals.periodDistances.entries.fold<MapEntry<int, int>?>(
      null,
      (a, b) => a == null || b.value > a.value ? b : a,
    );
    final peak = math.max(1, best?.value ?? 0);
    return Scaffold(
      appBar: AppBar(title: Text(t.reports, style: type(22))),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: ListView(
              key: ValueKey(annual),
              primary: false,
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
              children: [
                Text(c.name(p.graph), style: type(15, color: c.mute)),
                gap(10),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final year in [false, true])
                      ChoiceChip(
                        label: Text(year ? t.yearly : t.monthly),
                        showCheckmark: false,
                        selected: annual == year,
                        onSelected: (_) => setState(() {
                          annual = year;
                          if (!annual && ordinal(period) > maxMonth) {
                            period = DateTime(now.year, now.month);
                          }
                          if (!annual && ordinal(period) < minMonth) {
                            period = DateTime(first.year, first.month);
                          }
                        }),
                      ),
                  ],
                ),
                gap(),
                Row(
                  children: [
                    IconButton(
                      tooltip: t.previous,
                      onPressed: ordinal(period) > min
                          ? () => change(-1)
                          : null,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        annual ? '${period.year}' : month.format(period),
                        textAlign: TextAlign.center,
                        style: type(22),
                      ),
                    ),
                    IconButton(
                      tooltip: t.next,
                      onPressed: ordinal(period) < max ? () => change(1) : null,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                gap(),
                if (totals.count == 0)
                  Panel(child: Text(t.noPeriod))
                else ...[
                  Panel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        spread([
                          Stat(
                            t.length,
                            c.distance(totals.distance),
                            color: c.green,
                          ),
                          Stat(
                            t.added,
                            '+${c.distance(totals.gained)}',
                            color: c.warm,
                          ),
                        ]),
                        gap(25),
                        SizedBox(
                          height: 108,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (int i = 1; i <= n; i++)
                                Expanded(
                                  child: Tooltip(
                                    message:
                                        '$i · ${c.distance(totals.periodDistances[i] ?? 0)}',
                                    child: InkWell(
                                      onTap:
                                          annual &&
                                              period.year * 12 + i <=
                                                  maxMonth &&
                                              period.year * 12 + i >= minMonth
                                          ? () => setState(() {
                                              period = DateTime(period.year, i);
                                              annual = false;
                                            })
                                          : null,
                                      child: Container(
                                        alignment: Alignment.bottomCenter,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 1.5,
                                        ),
                                        child: Container(
                                          height:
                                              4 +
                                              104 *
                                                  (totals.periodDistances[i] ??
                                                      0) /
                                                  peak,
                                          decoration: BoxDecoration(
                                            color: i == best?.key
                                                ? c.warm
                                                : totals.periodDistances
                                                      .containsKey(i)
                                                ? c.green
                                                : c.line,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        gap(7),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            for (final label in [1, n ~/ 2, n])
                              Text('$label', style: type(12, color: c.mute)),
                          ],
                        ),
                        gap(12),
                        if (best != null)
                          Text(
                            '${t.bestMonth} · ${annual ? month.format(DateTime(period.year, best.key)) : DateFormat.MMMd(t.localeName).format(DateTime(period.year, period.month, best.key))} · ${c.distance(best.value)}',
                            style: type(14, color: c.warm),
                          ),
                      ],
                    ),
                  ),
                  gap(),
                  Panel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        spread([
                          Stat(t.walks, '${totals.count}'),
                          Stat(t.activeDays, '${totals.days.length}'),
                        ]),
                        gap(),
                        spread([
                          Stat(t.time, durationText(totals.duration)),
                          Stat(t.longest, c.distance(totals.longest)),
                        ]),
                      ],
                    ),
                  ),
                  if (totals.badges.isNotEmpty) ...[
                    gap(),
                    Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(t.reportBadges, style: type(16)),
                          gap(9),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final badge in totals.badges)
                                Tooltip(
                                  message: badge.copy(t).title,
                                  child: InkWell(
                                    onTap: () => sheet(c, [
                                      Center(
                                        child: TrailBadge(badge, size: 144),
                                      ),
                                      gap(),
                                      Text(
                                        badge.copy(t).title,
                                        style: type(22),
                                        textAlign: TextAlign.center,
                                      ),
                                      gap(8),
                                      Text(
                                        badge.copy(t).hint,
                                        textAlign: TextAlign.center,
                                      ),
                                    ]),
                                    child: TrailBadge(badge, size: 54),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (annual) ...[
                    gap(),
                    for (final i in totals.periodDistances.keys)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(month.format(DateTime(period.year, i))),
                        subtitle: Text(c.distance(totals.periodDistances[i]!)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => setState(() {
                          annual = false;
                          period = DateTime(period.year, i);
                        }),
                      ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  int get maxMonth =>
      math.max(now.year * 12 + now.month, last.year * 12 + last.month);
  int get minMonth =>
      math.min(now.year * 12 + now.month, first.year * 12 + first.month);
}
