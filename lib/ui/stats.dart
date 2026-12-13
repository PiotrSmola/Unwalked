import 'package:material_ui/material_ui.dart';

import '../domain/graph.dart';
import '../core/journal.dart';
import 'style.dart';
import 'area_canvas.dart';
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
  final List<Graph> maps;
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
        Text(t.history, style: type(27, weight: FontWeight.w800)),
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
  const Discoveries({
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
    final covered = progress.covered;
    Widget badge(String name, String hint, bool achieved, IconData icon) =>
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: achieved ? c.tint : c.line,
            child: Icon(
              achieved ? icon : Icons.lock_outline_rounded,
              color: achieved ? c.green : c.mute,
            ),
          ),
          title: Text(name, style: type(16)),
          subtitle: Text(hint),
          trailing: achieved
              ? Icon(
                  Icons.check_circle_rounded,
                  color: c.green,
                  semanticLabel: t.unlocked,
                )
              : null,
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.discoveries, style: type(27, weight: FontWeight.w800)),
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
        Text(t.badges, style: type(21)),
        badge(
          t.kilometre,
          t.kmHint,
          covered - g.length(g.initial) >= 1000000,
          Icons.directions_walk,
        ),
        for (final n in [25, 50, 75])
          badge(
            '$n%',
            t.badgeHint,
            covered * 100 >= g.total * n,
            Icons.emoji_events_outlined,
          ),
      ],
    );
  }
}
