import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;

import 'core/database.dart';
import 'core/journal.dart';
import 'domain/graph.dart';
import 'l10n/strings.dart';
import 'ui/home.dart';
import 'ui/style.dart';

final repository = Provider<Repository>(
  (ref) => throw StateError('No database'),
);
final journal = StreamProvider<Journal>((ref) => ref.watch(repository).watch());
final catalog = FutureProvider<List<Graph>>((ref) async {
  final sample = Graph.demo(
    await rootBundle.loadString('assets/spacer-demo.json'),
  );
  try {
    final info = await rootBundle.loadString('assets/rzeszow/manifest.json');
    final data = await rootBundle.load('assets/rzeszow/graph.json');
    final city = await compute(_loadCity, (
      info,
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    ));
    return [sample, city];
  } catch (_) {
    return [sample];
  }
});

Graph _loadCity((String, Uint8List) source) => Graph.city(source.$1, source.$2);

class Boot extends StatefulWidget {
  const Boot({super.key, required this.open});
  final Future<WalkDatabase> Function() open;
  @override
  State<Boot> createState() => _BootState();
}

class _BootState extends State<Boot> {
  late Future<Repository> opening;
  @override
  void initState() {
    super.initState();
    LicenseRegistry.addLicense(() async* {
      yield LicenseEntryWithLineBreaks([
        'Manrope',
      ], await rootBundle.loadString('assets/fonts/OFL.txt'));
    });
    opening = widget.open().then(Repository.new);
  }

  @override
  void dispose() {
    opening.then((repo) => repo.db.close(), onError: (_) {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: opening,
    builder: (c, s) {
      if (s.hasData) {
        return ProviderScope(
          overrides: [repository.overrideWithValue(s.requireData)],
          child: const Unwalked(),
        );
      }
      return shell(
        home: Startup(
          error: s.hasError,
          retry: () =>
              setState(() => opening = widget.open().then(Repository.new)),
        ),
      );
    },
  );
}

Widget shell({required Widget home, Map<String, String> prefs = const {}}) {
  final lang = prefs['locale'];
  return MaterialApp(
    title: 'Unwalked',
    debugShowCheckedModeBanner: false,
    localizationsDelegates: const [
      Strings.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ],
    supportedLocales: Strings.supportedLocales,
    locale: lang == null || lang == 'system' ? null : Locale(lang),
    theme: theme(Brightness.light),
    darkTheme: theme(Brightness.dark),
    themeMode: ThemeMode.values.byName(prefs['theme'] ?? 'system'),
    home: home,
  );
}

class Startup extends StatelessWidget {
  const Startup({super.key, required this.error, required this.retry});
  final bool error;
  final VoidCallback retry;
  @override
  Widget build(BuildContext c) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Brand(),
          gap(24),
          if (error) ...[
            Text(c.t.error),
            TextButton(onPressed: retry, child: Text(c.t.retry)),
          ] else
            const CircularProgressIndicator(),
        ],
      ),
    ),
  );
}

class Unwalked extends ConsumerWidget {
  const Unwalked({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final log = ref.watch(journal), maps = ref.watch(catalog);
    if (log.hasValue && maps.hasValue) {
      return shell(
        prefs: log.requireValue.prefs,
        home: Home(
          repo: ref.read(repository),
          log: log.requireValue,
          maps: maps.requireValue,
        ),
      );
    }
    return shell(
      home: Startup(
        error: log.hasError || maps.hasError,
        retry: () {
          ref.invalidate(journal);
          ref.invalidate(catalog);
        },
      ),
    );
  }
}
