import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/graph.dart';
import '../core/journal.dart';
import '../core/device.dart';
import '../app.dart' show repository, journal;
import 'style.dart';

void showSources(BuildContext c) {
  Future<void> open(String url) async {
    try {
      await walkChannel.invokeMethod('open', url);
    } catch (_) {
      if (c.mounted) sheet(c, [SelectableText(url)]);
    }
  }

  final t = c.t;
  sheet(c, [
    Text(t.sources, style: type(22)),
    gap(),
    Text(t.changes),
    ListTile(
      title: const Text('© OpenStreetMap contributors'),
      trailing: const Icon(Icons.open_in_new),
      onTap: () => open('https://www.openstreetmap.org/copyright'),
    ),
    ListTile(
      title: const Text('ODbL 1.0'),
      trailing: const Icon(Icons.open_in_new),
      onTap: () => open('https://opendatacommons.org/licenses/odbl/1-0/'),
    ),
    ListTile(
      title: const Text('Geofabrik · Podkarpackie'),
      trailing: const Icon(Icons.open_in_new),
      onTap: () =>
          open('https://download.geofabrik.de/europe/poland/podkarpackie.html'),
    ),
    ListTile(
      title: Text(t.database),
      trailing: const Icon(Icons.open_in_new),
      onTap: () => open(
        'https://github.com/PiotrSmola/Unwalked/tree/main/assets/rzeszow',
      ),
    ),
  ]);
}

class Settings extends ConsumerWidget {
  const Settings({super.key, required this.maps, required this.locked});
  final List<Graph> maps;
  final bool locked;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context, t = c.t;
    final repo = ref.read(repository), log = ref.watch(journal).requireValue;
    void toast(String msg) {
      if (c.mounted) {
        ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(msg)));
      }
    }

    Future<void> backup() async {
      if (!await confirm(c, t.backup, t.warning, action: t.backup)) return;
      try {
        final data = await compute(_backup, log);
        if (await walkChannel.invokeMethod('export', data) == true) {
          toast(t.done);
        }
      } catch (_) {
        toast(t.error);
      }
    }

    Future<void> restore() async {
      if (locked) {
        toast(t.locked);
        return;
      }
      try {
        final data = await walkChannel.invokeMethod<String>('import');
        if (data == null) return;
        final result = await compute(_preview, (data, maps));
        final missing = result.records
            .where((r) => !maps.any((g) => g.key == r.walk.area))
            .length;
        if (!c.mounted ||
            !await confirm(
              c,
              t.restore,
              '${t.walks} · ${result.records.length}\n${t.missing} · $missing\n\n${t.importHint}',
              action: t.restore,
            )) {
          return;
        }
        await repo.restore(result);
        toast(t.done);
      } catch (_) {
        toast(t.invalid);
      }
    }

    Widget choices(String title, String key, Map<String, String> labels) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: type(18)),
              gap(6),
              Wrap(
                spacing: 8,
                runSpacing: 5,
                children: [
                  for (final entry in labels.entries)
                    ChoiceChip(
                      label: Text(entry.value),
                      selected: (log.prefs[key] ?? 'system') == entry.key,
                      onSelected: (_) async {
                        try {
                          await repo.set(key, entry.key);
                        } catch (_) {
                          toast(t.error);
                        }
                      },
                    ),
                ],
              ),
            ],
          ),
        );
    return Scaffold(
      appBar: AppBar(title: Text(t.settings, style: type(21))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            choices(t.language, 'locale', {
              'system': t.system,
              'pl': 'Polski',
              'en': 'English',
            }),
            choices(t.theme, 'theme', {
              'system': t.system,
              'light': t.light,
              'dark': t.dark,
            }),
            Text(t.local, style: type(18)),
            gap(7),
            Text(t.privacy),
            ListTile(
              title: Text(t.backup),
              leading: const Icon(Icons.file_upload_outlined),
              onTap: backup,
            ),
            ListTile(
              title: Text(t.restore),
              leading: const Icon(Icons.file_download_outlined),
              onTap: restore,
            ),
            const Divider(),
            ListTile(
              title: Text(t.sources),
              leading: const Icon(Icons.map_outlined),
              onTap: () => showSources(c),
            ),
            ListTile(
              title: Text(t.licenses),
              leading: const Icon(Icons.info_outline_rounded),
              onTap: () => showLicensePage(
                context: c,
                applicationName: 'Unwalked',
                applicationVersion: '0.1.0-beta.3',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _backup(Journal log) => log.backup();
Journal _preview((String, List<Graph>) data) =>
    Journal.preview(data.$1, data.$2);
