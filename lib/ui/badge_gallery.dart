import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/journal.dart';
import '../domain/achievements.dart';
import '../domain/city.dart';
import 'badge_art.dart';
import 'badge_copy.dart';
import 'style.dart';

typedef _Change = ({bool unpin, Achievement? replace});

/// The gallery and the map use the same detail sheet and pin actions.
class BadgeCollection {
  final ValueChanged<City>? openCity;
  BadgeCollection(this.progress, this.repo, Journal journal, {this.openCity})
    : pins = journal.pins(progress);
  final Progress progress;
  final Repository repo;
  final List<Achievement> pins;
  Achievements get awards => progress.achievements;

  Future<void> open(BuildContext c, Achievement badge) async {
    final t = c.t, copy = badge.copy(t);
    final earned = awards.has(badge), pinned = pins.contains(badge);
    final value = awards.progress(badge), goal = badge.target;
    final unit = switch (badge.metric) {
      Milestone.coveragePercent => '%',
      Milestone.bestDiscoveryMetres ||
      Milestone.discoveryMetres ||
      Milestone.distanceMetres => ' m',
      Milestone.minutes || Milestone.longestMinutes => ' min',
      _ => '',
    };
    void select({Achievement? replace}) {
      Navigator.pop<_Change>(c, (unpin: pinned, replace: replace));
    }

    final result = await sheet<_Change>(c, [
      Center(child: TrailBadge(badge, size: 148)),
      gap(12),
      Text(
        copy.title,
        style: type(25, color: c.ink, weight: FontWeight.w800),
        textAlign: TextAlign.center,
      ),
      gap(7),
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 6,
        children: [
          Icon(
            pinned
                ? Icons.push_pin_rounded
                : earned
                ? Icons.check_circle_rounded
                : Icons.lock_outline_rounded,
            size: 17,
            color: earned ? c.green : c.mute,
          ),
          Text(
            pinned
                ? t.badgeOnMap
                : earned
                ? t.unlocked
                : t.badgeLocked,
            style: type(14, color: earned ? c.green : c.mute),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      gap(),
      Text(
        copy.hint,
        textAlign: TextAlign.center,
        style: type(16, color: c.ink, weight: FontWeight.w500),
      ),
      if (goal > 1) ...[
        gap(20),
        spread([
          Text(t.badgeProgress, style: type(14, color: c.mute)),
          Text(
            badge.metric == Milestone.coveragePercent
                ? '$value% / $goal%'
                : '${c.numFmt(value, 0)} / ${c.numFmt(goal, 0)}$unit',
            style: type(15, color: c.ink),
          ),
        ]),
        gap(8),
        bar(c, value / goal),
      ],
      gap(24),
      if (badge.city != null &&
          openCity != null &&
          badge.city!.key != progress.graph.key) ...[
        TextButton.icon(
          icon: const Icon(Icons.map_outlined),
          label: Text(t.openCity),
          onPressed: () {
            Navigator.pop(c);
            openCity!(badge.city!);
          },
        ),
        gap(6),
      ],
      if (!earned)
        OutlinedButton(onPressed: () => Navigator.pop(c), child: Text(t.close))
      else if (pinned)
        OutlinedButton.icon(
          onPressed: select,
          icon: const Icon(Icons.push_pin_outlined),
          label: Text(t.badgeUnpin),
        )
      else if (pins.length < Achievements.pinLimit)
        FilledButton.icon(
          onPressed: select,
          icon: const Icon(Icons.push_pin_rounded),
          label: Text(t.badgePin),
        )
      else ...[
        Text(
          t.badgeReplace,
          textAlign: TextAlign.center,
          style: type(15, color: c.ink),
        ),
        gap(10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 4,
          children: [
            for (final old in pins)
              _Pin(
                badge: old,
                side: 62,
                onTap: () => select(replace: old),
              ),
          ],
        ),
        gap(8),
        TextButton(onPressed: () => Navigator.pop(c), child: Text(t.cancel)),
      ],
    ]);
    if (result == null) return;
    var notice = result.unpin ? t.badgeRemoveDone : t.badgePinDone;
    try {
      await repo.changePin(
        progress.graph,
        badge,
        unpin: result.unpin,
        replace: result.replace,
      );
    } catch (_) {
      notice = t.error;
    }
    if (c.mounted) {
      ScaffoldMessenger.of(c)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(notice), duration: const Duration(seconds: 2)),
        );
    }
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.badge, required this.onTap, required this.side});
  final Achievement badge;
  final VoidCallback onTap;
  final double side;
  @override
  Widget build(BuildContext context) => Semantics(
    label: badge.copy(context.t).title,
    button: true,
    child: InkWell(
      key: ValueKey('pin-${badge.name}'),
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: SizedBox(
        width: side,
        height: math.max(48, side),
        child: Center(child: TrailBadge(badge, size: side - 5)),
      ),
    ),
  );
}

class PinnedBadges extends StatelessWidget {
  const PinnedBadges({super.key, required this.collection, required this.slot});
  final BadgeCollection collection;
  final double slot;
  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    children: [
      for (final badge in collection.pins)
        _Pin(
          badge: badge,
          side: slot,
          onTap: () => collection.open(context, badge),
        ),
    ],
  );
}

enum _Filter { all, regional, earned, pinned }

class BadgeGallery extends StatefulWidget {
  const BadgeGallery({super.key, required this.collection});
  final BadgeCollection collection;
  @override
  State<BadgeGallery> createState() => _BadgeGalleryState();
}

class _BadgeGalleryState extends State<BadgeGallery> {
  _Filter filter = _Filter.all;
  @override
  Widget build(BuildContext c) {
    final collection = widget.collection, t = c.t;
    final earned = collection.awards.earned, pins = collection.pins;
    final names = {
      _Filter.all: t.standard,
      _Filter.regional: t.regional,
      _Filter.earned: t.badgeEarned,
      _Filter.pinned:
          '${t.badgePinned} ${pins.length}/${Achievements.pinLimit}',
    };
    final badges = switch (filter) {
      _Filter.all => Achievement.classic,
      _Filter.regional => Achievement.regional,
      _Filter.earned => earned.toList(),
      _Filter.pinned => pins,
    };
    final group = switch (filter) {
      _Filter.all => Achievement.classic,
      _Filter.regional => Achievement.regional,
      _ => Achievement.values,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        spread([
          Text(
            t.badges,
            style: type(22, color: c.ink, weight: FontWeight.w800),
          ),
          Text(
            '${group.where(earned.contains).length} / ${group.length}',
            style: type(16, color: c.green),
          ),
        ]),
        gap(6),
        Text(
          t.badgeIntro,
          style: type(13, color: c.mute, weight: FontWeight.w500),
        ),
        gap(9),
        Wrap(
          spacing: 7,
          runSpacing: 4,
          children: [
            for (final entry in names.entries)
              ChoiceChip(
                label: Text(entry.value),
                labelStyle: type(
                  13,
                  color: filter == entry.key ? c.green : c.mute,
                ),
                selected: filter == entry.key,
                selectedColor: c.tint,
                side: BorderSide(color: filter == entry.key ? c.green : c.line),
                showCheckmark: false,
                onSelected: (_) => setState(() => filter = entry.key),
              ),
          ],
        ),
        gap(12),
        if (badges.isEmpty)
          Panel(
            child: Text(
              filter == _Filter.pinned ? t.badgeNonePinned : t.badgeNoneEarned,
              style: type(15, color: c.mute),
              textAlign: TextAlign.center,
            ),
          )
        else
          LayoutBuilder(
            builder: (c, box) {
              final scale = MediaQuery.textScalerOf(c).scale(13) / 13;
              final columns = (box.maxWidth / (91 * scale.clamp(1, 1.8)))
                  .floor()
                  .clamp(1, 5);
              final width = box.maxWidth / columns;
              return Wrap(
                runSpacing: 13,
                children: [
                  for (final badge in badges)
                    SizedBox(
                      width: width,
                      child: _BadgeTile(
                        badge: badge,
                        earned: earned.contains(badge),
                        pinned: pins.contains(badge),
                        size: math.min(94, width * 0.79),
                        onTap: () => collection.open(c, badge),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({
    required this.badge,
    required this.earned,
    required this.pinned,
    required this.size,
    required this.onTap,
  });
  final Achievement badge;
  final bool earned, pinned;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext c) {
    final t = c.t, copy = badge.copy(t);
    final status = pinned
        ? t.badgeOnMap
        : earned
        ? t.unlocked
        : t.badgeLocked;
    return Semantics(
      button: true,
      excludeSemantics: true,
      onTap: onTap,
      label: '${copy.title}. $status. ${copy.hint}',
      child: InkWell(
        key: ValueKey('badge-${badge.name}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 5),
          child: Column(
            children: [
              Stack(
                children: [
                  TrailBadge(badge, size: size, locked: !earned),
                  if (!earned || pinned)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 25,
                        height: 25,
                        decoration: BoxDecoration(
                          color: pinned ? sun : c.card,
                          border: Border.all(
                            width: 2,
                            color: Theme.of(c).colorScheme.surface,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          pinned ? Icons.push_pin_rounded : Icons.lock_rounded,
                          size: 14,
                          color: pinned ? const Color(0xff352007) : c.mute,
                        ),
                      ),
                    ),
                ],
              ),
              gap(5),
              Text(
                copy.title,
                textAlign: TextAlign.center,
                style: type(13, color: earned ? c.ink : c.mute),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
