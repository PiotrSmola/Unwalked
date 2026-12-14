import 'package:material_ui/material_ui.dart';

import '../domain/graph.dart';
import '../domain/city.dart';
import '../core/journal.dart';
import 'style.dart';
import 'area_canvas.dart';
import 'insights.dart';
import 'badge_gallery.dart';
import 'settings.dart' show showSources;

class History extends StatelessWidget {
  const History({
    super.key,
    required this.progress,
    required this.repo,
    required this.log,
    required this.maps,
    required this.openMap,
  });
  final Progress progress;
  final Repository repo;
  final Journal log;
  final List<Area> maps;
  final VoidCallback openMap;

  void _details(BuildContext c, Entry entry, bool missing) {
    final t = c.t, w = entry.walk;
    sheet(c, [
      Text(c.stamp(entry.date), style: type(21)),
      gap(),
      if (!missing && entry.path.isNotEmpty) ...[
        AreaCanvas(
          graph: progress.graph,
          known: progress.known,
          route: entry.path,
          height: 235,
          onSources: () => showSources(c),
        ),
        gap(),
      ],
      spread([
        Stat(t.length, c.distance(w.distance)),
        Stat(t.time, durationText(w.duration)),
      ]),
      gap(),
      if (!missing)
        Text(
          '${t.added} · +${c.distance(progress.gains[w.id]!)}',
          style: type(17, color: c.green),
        )
      else
        Text('${t.missing} · ${w.area}'),
      gap(8),
      Text('${t.uncertain} · ${w.uncertain}    ${t.gaps} · ${w.gaps}'),
      gap(),
      TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: Theme.of(c).colorScheme.error,
        ),
        onPressed: () async {
          Navigator.pop(c);
          if (!await confirm(c, t.delete, t.deleteHint, action: t.delete)) {
            return;
          }
          try {
            await repo.remove(w.id);
          } catch (_) {
            if (c.mounted) {
              ScaffoldMessenger.of(c)
                  .showSnackBar(SnackBar(content: Text(t.error)));
            }
          }
        },
        icon: const Icon(Icons.delete_outline),
        label: Text(t.delete),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final c = context, t = c.t;
    final entries = progress.history.reversed.toList();
    final archived = log.records
        .where((r) => !maps.any((g) => g.key == r.walk.area))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        spread([
          Text(t.history, style: type(27, weight: FontWeight.w800)),
          TextButton.icon(
            onPressed: () => Navigator.push(
              c,
              MaterialPageRoute(builder: (_) => Reports(progress)),
            ),
            icon: const Icon(Icons.bar_chart_rounded),
            label: Text(t.reports),
          ),
        ]),
        Wrap(
          spacing: 8,
          children: [
            for (final heat in [false, true])
              ActionChip(
                avatar: Icon(
                  heat
                      ? Icons.local_fire_department_outlined
                      : Icons.timelapse_rounded,
                  size: 19,
                ),
                label: Text(heat ? t.heat : t.timeline),
                onPressed: () => Navigator.push(
                  c,
                  MaterialPageRoute(
                    builder: (_) => MapViews(progress, heat: heat),
                  ),
                ),
              ),
          ],
        ),
        gap(),
        if (entries.isEmpty) ...[
          gap(35),
          CircleAvatar(
            radius: 38,
            backgroundColor: c.tint,
            child: Icon(Icons.history_rounded, size: 40, color: c.green),
          ),
          gap(),
          Text(t.empty, textAlign: TextAlign.center, style: type(21)),
          gap(9),
          Text(
            t.emptyText,
            textAlign: TextAlign.center,
            style: type(15, color: c.mute, weight: FontWeight.w500),
          ),
          gap(24),
          OutlinedButton(onPressed: openMap, child: Text(t.choose)),
          gap(),
        ] else ...[
          Panel(
            child: spread([
              Stat(t.walks, entries.length.toString()),
              Stat(
                t.length,
                c.distance(entries.fold(0, (n, e) => n + e.walk.distance)),
              ),
              Stat(
                t.added,
                '+${c.distance(progress.covered - progress.graph.length(progress.graph.initial))}',
                color: c.warm,
              ),
            ]),
          ),
          gap(),
          for (final entry in entries)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: c.tint,
                child: Icon(Icons.directions_walk_outlined, color: c.green),
              ),
              title: Text(c.stamp(entry.date), style: type(15)),
              subtitle: Text(
                '${c.distance(entry.walk.distance)} · ${durationText(entry.walk.duration)}\n+${c.distance(progress.gains[entry.walk.id]!)} ${t.fresh}',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _details(c, entry, false),
            ),
        ],
        if (archived.isNotEmpty) ...[
          Text(t.missing, style: type(18)),
          for (final entry in archived)
            ListTile(
              title: Text(c.stamp(entry.date)),
              subtitle: Text(entry.walk.area),
              onTap: () => _details(c, entry, true),
            ),
        ],
      ],
    );
  }
}

class Discoveries extends StatelessWidget {
  final ValueChanged<City>? openCity;
  const Discoveries({
    this.openCity,
    super.key,
    required this.progress,
    required this.repo,
    required this.log,
  });
  final Progress progress;
  final Repository repo;
  final Journal log;
  @override
  Widget build(BuildContext context) {
    final c = context, t = c.t, g = progress.graph;
    final goal = int.parse(log.prefs['goal'] ?? '300'),
        week = progress.week(DateTime.now());
    final covered = progress.covered, level = progress.explorer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.discoveries, style: type(27, weight: FontWeight.w800)),
        gap(14),
        InkWell(
          onTap: () => sheet(c, [
            Text('${t.explorer} ${level.level}', style: type(22)),
            gap(),
            Text(t.levelHint),
            gap(),
            spread([
              Stat(t.xpNew, '${level.discoveryXp}'),
              Stat(t.xpWalk, '${level.walkingXp}'),
            ]),
            gap(),
            Stat(t.nextLevel, '${level.next - level.xp} XP'),
            gap(),
            bar(c, level.fraction),
          ]),
          borderRadius: BorderRadius.circular(20),
          child: Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                spread([
                  Text('${t.explorer} ${level.level}', style: type(18)),
                  Text(
                    '${level.xp} / ${level.next} XP',
                    style: type(14, color: c.warm),
                  ),
                  Icon(Icons.info_outline, size: 18, color: c.mute),
                ]),
                gap(10),
                bar(c, level.fraction),
              ],
            ),
          ),
        ),
        gap(),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: c.dark ? c.card : pine,
          ),
          padding: const EdgeInsets.all(19),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              spread([
                Text(t.week, style: type(16, color: Colors.white)),
                IconButton(
                  tooltip: t.goal,
                  onPressed: () => sheet(c, [
                    Text(t.goal, style: type(21)),
                    gap(),
                    Text(t.goalText),
                    for (final n in [300, 500, 1000, 2000, 5000])
                      ListTile(
                        title: Text(c.distance(n * 1000)),
                        trailing: n == goal
                            ? const Icon(Icons.check_rounded)
                            : null,
                        onTap: () {
                          Navigator.pop(c);
                          repo.set('goal', n.toString());
                        },
                      ),
                  ]),
                  icon: const Icon(Icons.edit_outlined, color: Colors.white),
                ),
              ]),
              gap(4),
              Text(
                '${c.numFmt(week / 1000, 0)} / $goal m',
                style: type(30, color: Colors.white, weight: FontWeight.w800),
              ),
              gap(14),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  minHeight: 9,
                  value: (week / (goal * 1000)).clamp(0, 1),
                  color: c.dark ? c.warm : sun,
                  backgroundColor: Colors.white24,
                ),
              ),
              gap(12),
              Text(
                t.goalText,
                style: type(14, color: Colors.white, weight: FontWeight.w500),
              ),
            ],
          ),
        ),
        gap(20),
        spread([
          Stat(t.covered, c.percent(covered, g)),
          Stat(t.remaining, c.distance(g.total - covered)),
        ]),
        gap(20),
        BadgeGallery(
          collection: BadgeCollection(progress, repo, log, openCity: openCity),
        ),
      ],
    );
  }
}
