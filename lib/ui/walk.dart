part of 'home.dart';

extension _Walk on _HomeState {
  Future<void> _begin() async {
    if (locked) return;
    update(() {
      tab = 1;
      busy = true;
    });
    try {
      if (graph.isDemo) {
        if (selected.isEmpty) return;
        final e = await compute(simulate, (
          graph: graph,
          start: start,
          path: selected,
          now: DateTime.now().millisecondsSinceEpoch,
        ));
        update(() {
          previewStart = start;
          draft = e;
        });
      } else {
        final ok = await walkChannel.invokeMethod<bool>('start', {
          'area': graph.key,
          'pl': t.localeName == 'pl',
        });
        if (!mounted) return;
        if (ok == false) message(t.notify);
        if (!recording && live['state'] != 'draft') {
          update(() => live = {'state': 'recording'});
        }
      }
    } on PlatformException catch (e) {
      if (mounted) message(e.code == 'permission' ? t.denied : t.locationError);
    } catch (_) {
      if (mounted) message(t.error);
    } finally {
      update(() => busy = false);
    }
  }

  Future<void> _control(String cmd) =>
      guard(() => walkChannel.invokeMethod<void>(cmd));

  Future<void> _status(Map data) async {
    if (!mounted) return;
    final state = data['state'];
    update(() {
      live = data;

      if (state == 'draft') tab = 1;
    });
    if (data['area'] != null && graph.key != data['area'] && !loadingMap) {
      final area = lookup(data['area']);
      if (area.key == data['area']) await _activate(area);
    }
    if (!mounted) return;
    if (data['error'] == 'location') message(t.locationError);
    if (data['error'] == 'storage') message(t.error);
    if (state == 'draft') await _recover(stopped: true);
  }

  Future<void> _recover({bool stopped = false}) async {
    if (!mounted) return;
    try {
      final state = await walkChannel.invokeMapMethod('status');
      if (!mounted || state == null) return;
      if (state['state'] != 'draft') {
        if (state['state'] != 'idle') {
          await _status(state);
          go(1);
        }
        return;
      }
      update(() {
        busy = true;
        tab = 1;
        live = state;
      });
      if (await widget.repo.contains(state['id'])) {
        await walkChannel.invokeMethod('discard');
        update(() {
          live = {};
          busy = false;
          tab = 0;
        });
        return;
      }
      if (!mounted) return;
      final area = lookup(state['area']);
      if (area.key != state['area']) throw const FormatException();
      final g = graph.key == area.key ? graph : await openArea(area);
      final data = await walkChannel.invokeMapMethod('recover');
      if (data == null || data['state'] != 'draft') {
        throw const FormatException();
      }
      final result = await compute(processDraft, (graph: g, data: data));
      update(() {
        if (graph != g) _load(g);
        draft = result;
        previewStart = null;
        busy = false;
      });
      if (mounted && !stopped) message(t.recovered);
    } catch (_) {
      update(() {
        tab = 1;
        broken = true;
        busy = false;
      });
    }
  }

  Future<void> _finish(bool save) async {
    if (busy) return;
    if (!save &&
        !await confirm(context, t.discard, t.discardHint, action: t.discard)) {
      return;
    }
    if (!mounted) return;
    update(() => busy = true);
    try {
      int added = 0;
      if (save) {
        final entry = draft!;
        final previous = progress.achievements.earned;
        final after = Progress(graph, [...widget.log.records, entry]);
        added = after.achievements.earned.difference(previous).length;
        await widget.repo.save(entry);
      }
      if (!graph.isDemo || broken) await walkChannel.invokeMethod('discard');
      update(() {
        draft = null;
        returning = null;
        live = {};
        previewStart = null;
        broken = false;
        tab = save ? 2 : 0;
      });
      if (save && mounted) {
        if (added == 0) {
          message(t.saved);
        } else {
          message(
            '${t.saved} · ${t.newBadges} +$added',
            action: SnackBarAction(label: t.seeBadges, onPressed: () => go(3)),
          );
        }
      }
    } catch (_) {
      if (mounted) message(t.error);
    } finally {
      update(() => busy = false);
    }
  }

  Future<void> _navigateBack() async {
    if (calculatingReturn || !recording) return;
    update(() => calculatingReturn = true);
    try {
      final data = await walkChannel.invokeMapMethod('snapshot');
      if (!mounted || data == null || !recording || data['area'] != graph.key) {
        return;
      }
      final trip = await compute(returnTrip, (
        graph: graph,
        data: data,
        known: progress.known,
        closed: closed,
      ));
      if (!mounted ||
          live['state'] != 'recording' ||
          live['id'] != data['id']) {
        return;
      }
      update(() => returning = trip == null || trip.path.isEmpty ? null : trip);
      if (trip == null) {
        message(t.backFail);
      } else if (trip.path.isEmpty) {
        message(t.atStart);
      }
    } catch (_) {
      if (mounted && recording) message(t.backFail);
    } finally {
      update(() => calculatingReturn = false);
    }
  }

  Widget _walk() {
    final c = context;
    if (broken) {
      return Column(
        children: [
          Text(t.error),
          TextButton(
            onPressed: () {
              update(() => broken = false);
              _recover();
            },
            child: Text(t.retry),
          ),
          TextButton(onPressed: () => _finish(false), child: Text(t.discard)),
        ],
      );
    }
    if (draft != null) {
      final entry = draft!, w = entry.walk;
      final added = graph.fresh(entry.path, progress.known);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.preview, style: type(26)),
          gap(),
          if (entry.path.isNotEmpty) ...[
            AreaCanvas(
              graph: graph,
              known: progress.known,
              route: entry.path,
              start: previewStart,
              onSources: sources,
              height: 215,
            ),
            gap(),
          ] else ...[
            Text(w.distance == 0 ? t.noData : t.noMatch),
            gap(),
          ],
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                spread([
                  Stat(t.length, c.distance(w.distance)),
                  Stat(t.time, durationText(w.duration)),
                ]),
                gap(),
                spread([
                  Stat(
                    t.added,
                    '+${c.numFmt(added / 1000, 0)} m',
                    color: c.warm,
                  ),
                  Stat(
                    t.covered,
                    '${c.percent(progress.covered, graph)} → ${c.percent(progress.covered + added, graph)}',
                    color: c.green,
                  ),
                ]),
                gap(),
                bar(c, (progress.covered + added) / graph.total),
                if (!graph.isDemo) ...[
                  gap(),
                  Text(
                    '${t.uncertain} · ${w.uncertain}    ${t.gaps} · ${w.gaps}',
                  ),
                ],
              ],
            ),
          ),
          gap(),
          FilledButton.icon(
            onPressed: busy || w.distance == 0 ? null : () => _finish(true),
            icon: const Icon(Icons.check_rounded),
            label: Text(t.save),
          ),
          gap(4),
          TextButton(
            onPressed: busy ? null : () => _finish(false),
            child: Text(t.discard),
          ),
        ],
      );
    }
    if (recording) {
      final paused = live['state'] == 'paused';
      final pos = live['lat'] == null
          ? null
          : graph.project(live['lat'], live['lon']);
      final nearest = pos == null ? null : graph.nearest(pos);
      final outside =
          pos != null && pos.distanceTo(graph.nodes[nearest]!) > 100;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(paused ? t.paused : t.ongoing, style: type(24)),
          gap(12),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                spread([
                  Stat(t.time, durationText(live['duration'] ?? 0)),
                  Stat(t.length, c.distance(live['distance'] ?? 0)),
                ]),
                gap(),
                Text(
                  paused
                      ? t.paused
                      : pos == null
                      ? t.waiting
                      : outside
                      ? t.outside
                      : '${t.accuracy} ±${(live['accuracy'] as num).round()} m',
                  style: type(15, color: c.green),
                ),
              ],
            ),
          ),
          gap(),
          FilledButton.icon(
            onPressed: () => _control(paused ? 'resume' : 'pause'),
            icon: Icon(paused ? Icons.play_arrow : Icons.pause),
            label: Text(paused ? t.resume : t.pause),
          ),
          gap(10),
          OutlinedButton.icon(
            onPressed: () => _control('stop'),
            icon: const Icon(Icons.stop),
            label: Text(t.stop),
          ),
          gap(),
          if (returning case final trip?) ...[
            spread([
              Stat(t.backHome, c.distance(graph.length(trip.path))),
              Stat(t.added, '+${c.distance(trip.fresh)}', color: c.warm),
            ]),
            gap(5),
            Text(
              '${t.backOverlap} · ${c.distance(trip.retraced)}',
              style: type(14, color: c.mute),
            ),
            gap(10),
          ],
          AreaCanvas(
            graph: graph,
            known: progress.known,
            route: returning?.path ?? selected,
            start: returning == null ? start : null,
            destination: returning?.destination,
            position: outside ? null : pos,
            onSources: sources,
          ),
          gap(12),
          OutlinedButton.icon(
            onPressed:
                paused ||
                    pos == null ||
                    outside ||
                    (live['accuracy'] as num) > 20 ||
                    calculatingReturn
                ? null
                : _navigateBack,
            icon: const Icon(Icons.turn_left_rounded),
            label: Text(returning == null ? t.backHome : t.recalculate),
          ),
          if (calculatingReturn) const LinearProgressIndicator(),
          gap(8),
          Text(
            t.backHint,
            style: type(13, color: c.mute, weight: FontWeight.w500),
          ),
          if (returning != null)
            TextButton(
              onPressed: () => update(() => returning = null),
              child: Text(t.exitBack),
            )
          else if (nearest != null &&
              !outside &&
              (live['accuracy'] as num) <= 20)
            TextButton.icon(
              onPressed: () {
                update(() {
                  start = nearest;
                  _plan();
                  tab = 0;
                });
              },
              icon: const Icon(Icons.my_location_rounded),
              label: Text(t.currentStart),
            ),
        ],
      );
    }
    if (busy || live['state'] == 'draft') {
      return Column(
        children: [
          gap(48),
          const CircularProgressIndicator(),
          gap(),
          Text(t.analyzing),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.walk, style: type(26)),
        gap(),
        AreaCanvas(
          graph: graph,
          known: progress.known,
          route: selected,
          closed: closed,
          start: start,
          onTap: _edge,
          onSources: sources,
          height: 235,
        ),
        gap(),
        if (selected.isNotEmpty)
          spread([
            Stat(t.length, c.distance(graph.length(selected))),
            Stat(
              t.added,
              c.distance(graph.fresh(selected, progress.known)),
              color: c.warm,
            ),
          ]),
        gap(),
        Text(
          graph.isDemo ? t.simInfo : t.privacy,
          style: type(15, color: c.mute, weight: FontWeight.w500),
        ),
        gap(),
        FilledButton.icon(
          onPressed: graph.isDemo && selected.isEmpty ? () => go(0) : _begin,
          icon: Icon(graph.isDemo ? Icons.play_arrow : Icons.directions_walk),
          label: Text(
            graph.isDemo ? (selected.isEmpty ? t.plan : t.simulate) : t.start,
          ),
        ),
        gap(8),
        if (graph.isDemo && widget.maps.length > 1)
          TextButton(onPressed: area, child: Text(t.area))
        else
          TextButton(onPressed: () => go(0), child: Text(t.plan)),
      ],
    );
  }
}
