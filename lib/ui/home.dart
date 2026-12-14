import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/graph.dart';
import '../domain/achievements.dart';
import '../domain/city.dart';
import 'badge_art.dart';
import '../domain/planner.dart';
import '../core/journal.dart';
import '../core/atlas.dart';
import '../core/device.dart';
import '../l10n/strings.dart';
import 'style.dart';
import 'area_canvas.dart';
import 'insights.dart';
import 'badge_gallery.dart';
import 'stats.dart';
import 'settings.dart';

part 'planning.dart';
part 'walk.dart';

class Home extends StatefulWidget {
  const Home({
    super.key,
    required this.repo,
    required this.log,
    required this.maps,
  });
  final Repository repo;
  final Journal log;
  final List<Area> maps;
  @override
  State<Home> createState() => _HomeState();
}

typedef _Request = ({
  Graph g,
  String start,
  int metres,
  Set<String> known,
  Set<String> closed,
  bool fill,
});
List<List<String>> _search(_Request r) {
  if (!r.fill) return plan(r.g, r.start, r.metres, r.known, r.closed);
  final gaps = closeGaps(r.g, r.start, r.metres, r.known, r.closed);
  return [if (gaps.isNotEmpty) gaps];
}

class _HomeState extends State<Home> {
  late Graph graph;
  late Progress progress;
  late String start;
  late Set<String> closed;
  int tab = 0, metres = 2000, choice = 0, request = 0;
  bool fill = false, calculatingReturn = false;
  ReturnTrip? returning;
  bool searching = false, busy = false, broken = false;
  List<List<String>> routes = [];
  List<String> get selected => routes.isEmpty ? const [] : routes[choice];
  Entry? draft;
  String? previewStart;
  Map live = const {};
  StreamSubscription? eventsSub;
  bool get recording =>
      live['state'] == 'recording' || live['state'] == 'paused';
  bool get locked =>
      recording ||
      loadingMap ||
      draft != null ||
      busy ||
      broken ||
      live['state'] == 'draft';
  Strings get t => context.t;

  Area lookup(String? key) => widget.maps.firstWhere(
    (m) => m.key == key,
    orElse: () => widget.maps.first,
  );
  void update(VoidCallback action) {
    if (mounted) setState(action);
  }

  @override
  void initState() {
    super.initState();
    _load(widget.maps.first as Graph);
    _restoreArea();
  }

  bool loadingMap = false;
  Future<void> _restoreArea() async {
    final initial = lookup(widget.log.prefs['area']);
    if (graph.key != initial.key) await _activate(initial);
    if (!mounted) return;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      eventsSub = events.receiveBroadcastStream().listen(
        (event) => _status(event),
        onError: (_) => message(t.error),
      );
      WidgetsBinding.instance.addPostFrameCallback((_) => _recover());
    }
  }

  @override
  void didUpdateWidget(Home old) {
    super.didUpdateWidget(old);
    if (widget.log == old.log) return;
    final area = widget.log.prefs['area'];
    if (!locked &&
        old.log.prefs['area'] != area &&
        lookup(area).key != graph.key) {
      _activate(lookup(area));
      return;
    }
    final p = Progress(graph, widget.log.records),
        next = widget.log.closed(graph);
    final refresh =
        !setEquals(progress.known, p.known) || !setEquals(next, closed);
    progress = p;
    closed = next;
    if (refresh) _plan();
  }

  void _load(Graph g) {
    graph = g;
    fill = false;
    returning = null;
    progress = Progress(graph, widget.log.records);
    start = g.start;
    closed = widget.log.closed(g);
    metres = 2000;
    _plan();
  }

  void _plan() {
    final ticket = ++request;
    routes = [];
    choice = 0;
    final query = (
      g: graph,
      start: start,
      metres: metres,
      known: progress.known,
      closed: closed,
      fill: fill,
    );
    searching = !graph.isDemo;
    if (!searching) {
      routes = _search(query);
      return;
    }
    compute(_search, query).then(
      (value) {
        if (ticket == request) {
          update(() {
            routes = value;
            searching = false;
          });
        }
      },
      onError: (_) {
        if (ticket == request && mounted) {
          update(() => searching = false);
          message(t.error);
        }
      },
    );
  }

  @override
  void dispose() {
    eventsSub?.cancel();
    super.dispose();
  }

  void message(String text, {SnackBarAction? action}) {
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(text), action: action, persist: false),
        );
    }
  }

  Future<void> guard(Future<void> Function() task) async {
    try {
      await task();
    } catch (_) {
      if (mounted) message(t.error);
    }
  }

  void go(int index) => update(() => tab = index);
  void sources() => showSources(context);
  void settings() => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => Settings(maps: widget.maps, locked: locked),
    ),
  );
  void area() {
    if (locked) {
      message(t.locked);
      go(1);
      return;
    }
    sheet(context, [
      Text(t.area, style: type(24)),
      gap(),
      for (final g in widget.maps)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: g.isDemo
              ? const SizedBox(width: 44, child: Icon(Icons.route_outlined))
              : TrailBadge(
                  Achievement.regional.singleWhere((a) => a.city?.key == g.key),
                  size: 44,
                ),
          title: Text(context.name(g), style: type(17)),
          subtitle: Text(
            g.isDemo
                ? '${t.sample} · ${g.bytes ~/ 1000} kB'
                : "${g.key.split('@').last.substring(0, 10)} · ${context.numFmt(g.bytes / 1000000)} MB",
          ),
          trailing: graph.key == g.key
              ? Icon(Icons.check_circle, color: context.green)
              : null,
          onTap: () {
            Navigator.pop(context);
            _switch(g);
          },
        ),
      if (widget.maps.length < 2)
        Text(t.unavailable)
      else ...[
        gap(10),
        Text(
          '© OpenStreetMap contributors · Geofabrik',
          style: type(13, color: context.mute),
        ),
      ],
      gap(),
      TextButton.icon(
        onPressed: sources,
        icon: const Icon(Icons.info_outline),
        label: Text(t.sources),
      ),
    ]);
  }

  void _openCity(City city) {
    final requested = lookup(city.key);
    if (requested.key == city.key) {
      _switch(requested);
    } else {
      message(t.unavailable);
    }
  }

  Future<bool> _activate(Area area) async {
    if (graph.key == area.key) return true;
    update(() => loadingMap = true);
    try {
      final current = await openArea(area);
      if (!mounted) return false;
      update(() => _load(current));
      return true;
    } catch (_) {
      if (mounted) message(t.unavailable);
      return false;
    } finally {
      update(() => loadingMap = false);
    }
  }

  Future<void> _switch(Area area) async {
    if (locked || !await _activate(area) || !mounted) return;
    go(0);
    await guard(() => widget.repo.set('area', area.key));
  }

  Widget _header(BuildContext c) {
    final collection = BadgeCollection(progress, widget.repo, widget.log);
    final count = tab == 0 ? collection.pins.length : 0;
    final active = recording && tab != 1;
    return Padding(
      padding: const EdgeInsets.fromLTRB(19, 5, 12, 0),
      child: LayoutBuilder(
        builder: (c, box) {
          // Keep space for the wordmark, its gap and the header controls.
          final space = box.maxWidth - 48 - (active ? 48 : 0) - 136;
          final rowBelow = count > 0 && (c.large || space < count * 40);
          return Column(
            children: [
              Row(
                children: [
                  const Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Brand(),
                    ),
                  ),
                  if (count > 0 && !rowBelow) ...[
                    const SizedBox(width: 11),
                    PinnedBadges(
                      collection: collection,
                      slot: (space / count).clamp(40.0, 48.0),
                    ),
                  ],
                  if (active)
                    IconButton(
                      tooltip: t.ongoing,
                      onPressed: () => go(1),
                      icon: const Icon(
                        Icons.fiber_manual_record,
                        color: Colors.deepOrange,
                      ),
                    ),
                  IconButton(
                    tooltip: t.settings,
                    onPressed: settings,
                    icon: const Icon(Icons.settings_outlined),
                  ),
                ],
              ),
              if (rowBelow) PinnedBadges(collection: collection, slot: 48),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext c) {
    if (loadingMap) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final labels = [t.map, t.walk, t.history, t.discoveries];
    const icons = [
      Icons.map_outlined,
      Icons.directions_walk_rounded,
      Icons.history_rounded,
      Icons.emoji_events_outlined,
    ];
    final main = switch (tab) {
      0 => _map(),
      1 => _walk(),
      2 => History(
        progress: progress,
        repo: widget.repo,
        log: widget.log,
        maps: widget.maps,
        openMap: () => go(0),
      ),
      _ => Discoveries(
        progress: progress,
        repo: widget.repo,
        log: widget.log,
        openCity: locked ? null : _openCity,
      ),
    };
    return PopScope(
      canPop: tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) go(0);
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                children: [
                  _header(c),
                  Expanded(
                    child: ListView(
                      key: ValueKey((
                        tab,
                        graph.key,
                        draft?.walk.id,
                        recording,
                      )),
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                      children: [
                        InkWell(
                          onTap: area,
                          borderRadius: BorderRadius.circular(12),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 46),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.place_outlined,
                                  color: c.green,
                                  size: 20,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  flex: 7,
                                  child: Text(
                                    c.large && graph.isDemo
                                        ? '${c.name(graph)} · ${t.example}'
                                        : c.name(graph),
                                    style: type(16, color: c.green),
                                  ),
                                ),
                                Icon(Icons.keyboard_arrow_down, color: c.green),
                                if (graph.isDemo && !c.large) ...[
                                  const SizedBox(width: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: c.tint,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      t.example,
                                      style: type(11, color: c.green),
                                    ),
                                  ),
                                ],
                                if (tab == 0) ...[
                                  const Spacer(flex: 1),
                                  IconButton(
                                    tooltip: t.layers,
                                    icon: const Icon(Icons.layers_outlined),
                                    onPressed: () => Navigator.push(
                                      c,
                                      MaterialPageRoute(
                                        builder: (_) => MapViews(progress),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        main,
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            color: c.card,
            border: Border(top: BorderSide(color: c.line)),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, label) in labels.indexed)
                  Expanded(
                    child: Semantics(
                      selected: tab == i,
                      button: true,
                      child: InkWell(
                        onTap: () => go(i),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: i == tab ? c.tint : null,
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Icon(
                                  icons[i],
                                  size: 24,
                                  color: i == tab ? c.green : c.mute,
                                ),
                              ),
                              gap(2),
                              Text(
                                label,
                                textAlign: TextAlign.center,
                                style: type(
                                  12,
                                  color: i == tab ? c.green : c.mute,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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
