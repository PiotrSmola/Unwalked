part of 'home.dart';

extension _Planning on _HomeState {
  Widget _map() {
    final c = context;
    final covered = progress.covered;
    final height = (MediaQuery.sizeOf(c).height - 527).clamp(222.0, 430.0);
    Widget key(String text, Color color, double height) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 21,
          height: height,

          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 5),
        Text(text, style: type(12, color: c.mute)),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        gap(4),
        spread([
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: c.percent(covered, graph),
                  style: type(26, color: c.ink, weight: FontWeight.w800),
                ),
                TextSpan(
                  text: '  ${t.covered.toLowerCase()}',
                  style: type(14, color: c.mute, weight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Text(
            '${covered > 0 && covered < 1000000 ? c.distance(covered) : c.numFmt(covered / 1000000)} / ${c.distance(graph.total)}',
            style: type(14, color: c.ink),
          ),
        ]),
        gap(8),
        bar(c, covered / graph.total),
        gap(16),
        AreaCanvas(
          key: ValueKey(graph.key),
          graph: graph,
          known: progress.known,
          closed: closed,
          route: selected,
          start: start,
          height: height,
          onTap: _edge,
          onSources: sources,
          moveStart: _moveStart,
        ),
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: spread([
            key(t.known, c.dark ? const Color(0xff889cae) : visited, 4),
            key(t.newRoads, c.dark ? const Color(0xffd79f6a) : unseen, 2.5),
            key(t.route, c.dark ? const Color(0xff72b69e) : track, 6),
            IconButton(
              tooltip: t.allEdges,
              onPressed: () => _list(false),
              icon: const Icon(Icons.format_list_bulleted_rounded),
            ),
          ]),
        ),
        if (!graph.isDemo)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              t.hint,
              style: type(12, color: c.mute, weight: FontWeight.w500),
            ),
          ),
        spread([
          Text(
            fill ? t.fillGaps : t.choose,
            style: type(20, color: c.ink, weight: FontWeight.w800),
          ),
          TextButton.icon(
            onPressed: _distance,
            icon: const Icon(Icons.tune_rounded, size: 19),
            label: Text(c.distance(metres * 1000)),
          ),
        ]),
        gap(5),
        if (fill) ...[
          Text(
            t.gapHint,
            style: type(13, color: c.mute, weight: FontWeight.w500),
          ),
          gap(10),
        ],
        if (searching) ...[
          const LinearProgressIndicator(),
          TextButton(
            onPressed: () => update(() {
              request++;
              searching = false;
            }),
            child: Text(t.cancel),
          ),
        ] else if (routes.isEmpty) ...[
          if (fill && covered == graph.total)
            Panel(child: Text(t.finishedMap))
          else ...[
            Panel(child: Text(fill ? t.noGaps : t.noRoute)),
            TextButton(onPressed: _distance, child: Text(t.plan)),
          ],
        ] else ...[
          if (c.large || MediaQuery.sizeOf(c).width < 340)
            for (int i = 0; i < routes.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _option(i),
              )
          else
            Row(
              children: [
                for (int i = 0; i < routes.length; i++) ...[
                  if (i > 0) const SizedBox(width: 11),
                  Expanded(child: _option(i)),
                ],
              ],
            ),
          gap(14),
        ],
        if (routes.isNotEmpty || !graph.isDemo || locked)
          FilledButton.icon(
            onPressed: locked ? () => go(1) : _begin,
            icon: Icon(
              locked
                  ? Icons.directions_walk_rounded
                  : graph.isDemo
                  ? Icons.play_arrow_rounded
                  : Icons.directions_walk_rounded,
            ),
            label: Text(
              locked
                  ? t.walk
                  : graph.isDemo
                  ? t.simulate
                  : t.start,
            ),
          ),
        spread([
          TextButton.icon(
            onPressed: locked
                ? null
                : () => update(() {
                    fill = !fill;
                    _plan();
                  }),
            icon: Icon(fill ? Icons.loop : Icons.add_road),
            label: Text(fill ? t.choose : t.fillGaps),
          ),
          if (selected.isNotEmpty)
            TextButton.icon(
              onPressed: () => _list(true),
              icon: const Icon(Icons.route_outlined),
              label: Text(t.route),
            ),
        ]),
      ],
    );
  }

  Widget _option(int i) {
    final path = routes[i], active = i == choice, c = context;
    final original = graph.examples.entries
        .where(
          (e) =>
              listEquals(e.value, path) ||
              listEquals(e.value, path.reversed.toList()),
        )
        .firstOrNull;
    final name = original?.key ?? String.fromCharCode(65 + i);
    final newMM = graph.fresh(path, progress.known);
    return Semantics(
      selected: active,
      button: true,
      child: Material(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(17),
          side: BorderSide(
            color: active ? c.green : c.line,
            width: active ? 1.8 : 1,
          ),
        ),
        color: active ? c.tint : c.card,
        child: InkWell(
          borderRadius: BorderRadius.circular(17),
          onTap: () => update(() => choice = i),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${t.loop} $name',
                        style: type(
                          16,
                          color: active ? c.green : c.ink,
                          weight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Icon(
                      active
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked_rounded,
                      size: 19,
                      color: active ? c.green : c.mute,
                    ),
                  ],
                ),
                gap(4),
                Text(
                  c.distance(graph.length(path)),
                  style: type(13, color: c.mute, weight: FontWeight.w600),
                ),
                gap(5),
                Text(
                  '+${c.numFmt(newMM / 1000, 0)} m ${t.fresh}',
                  style: type(14, color: c.warm, weight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _moveStart(String id) {
    if (locked) {
      message(t.locked);
      return;
    }
    update(() {
      start = id;
      _plan();
    });
  }

  Future<void> _distance() async {
    var field = "";
    int? result;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (c) {
        String? error;
        return StatefulBuilder(
          builder: (c, rebuild) => SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              0,
              20,
              28 + MediaQuery.viewInsetsOf(c).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(fill ? t.maxDistance : t.target, style: type(22)),
                gap(),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final k in [1, 2, 3, 5])
                      ActionChip(
                        label: Text('$k km'),
                        onPressed: () {
                          result = k * 1000;
                          Navigator.pop(c);
                        },
                      ),
                  ],
                ),
                gap(),
                TextField(
                  onChanged: (value) => field = value,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: t.custom,
                    hintText: '1500',
                    errorText: error,
                    helperText: fill ? "300 – 10 000 m" : t.bounds,
                    helperMaxLines: 3,
                    errorMaxLines: 3,
                  ),
                ),
                gap(),
                FilledButton(
                  onPressed: () {
                    final n = int.tryParse(field) ?? 0;
                    if (n < 300 || n > 10000) {
                      rebuild(() => error = fill ? "300 – 10 000 m" : t.bounds);
                      return;
                    }
                    result = n;
                    Navigator.pop(c);
                  },
                  child: Text(t.search),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (result != null) {
      update(() {
        metres = result!;
        _plan();
      });
    }
  }

  void _edge(Edge edge) {
    final date = progress.first[edge.id], avoid = closed.contains(edge.id);
    sheet(context, [
      Text(
        edge.name.isEmpty ? graph.label(edge.id) : edge.name,
        style: type(21),
      ),
      if (edge.name.isNotEmpty)
        Text(graph.label(edge.id), style: type(12, color: context.mute)),
      gap(),
      Text(context.distance(edge.mm), style: type(22, color: context.green)),
      gap(5),
      Text(
        date != null
            ? '${t.first} · ${context.stamp(date)}'
            : graph.initial.contains(edge.id)
            ? t.initial
            : t.unknown,
      ),
      gap(),
      FilledButton.icon(
        onPressed: () {
          Navigator.pop(context);
          _moveStart(edge.a);
        },
        icon: const Icon(Icons.flag_outlined),
        label: Text(t.startHere),
      ),
      gap(8),
      TextButton.icon(
        onPressed: () {
          Navigator.pop(context);
          final next = {...closed};
          if (avoid) {
            next.remove(edge.id);
          } else {
            next.add(edge.id);
          }
          guard(
            () => widget.repo.set(
              'closed.${graph.key}',
              jsonEncode(next.toList()),
            ),
          );
        },
        icon: Icon(avoid ? Icons.undo_rounded : Icons.block_rounded),
        label: Text(avoid ? t.unblock : t.blocked),
      ),
    ]);
  }

  void _list(bool route) {
    final ids = route ? selected : graph.edges.keys.toList();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (c) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(c).height * 0.68,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        route ? t.route : t.allEdges,
                        style: type(20),
                      ),
                    ),
                    if (route)
                      IconButton(
                        tooltip: t.reverse,
                        onPressed: () {
                          Navigator.pop(c);
                          update(
                            () => routes[choice] = selected.reversed.toList(),
                          );
                        },
                        icon: const Icon(Icons.swap_vert_rounded),
                      ),
                    IconButton(
                      tooltip: t.close,
                      onPressed: () => Navigator.pop(c),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: ids.length,
                  itemBuilder: (c, index) {
                    final id = ids[index], e = graph.edges[id]!;
                    final state = closed.contains(id)
                        ? t.avoided
                        : progress.known.contains(id)
                        ? t.known
                        : t.newRoads;
                    return ListTile(
                      leading: Icon(
                        closed.contains(id)
                            ? Icons.block
                            : progress.known.contains(id)
                            ? Icons.check_circle_outline
                            : Icons.add_road,
                      ),
                      title: Text(e.name.isEmpty ? graph.label(id) : e.name),
                      subtitle: Text('$state · ${c.distance(e.mm)}'),
                      onTap: () {
                        Navigator.pop(c);
                        _edge(e);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
