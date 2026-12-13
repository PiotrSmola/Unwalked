import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'domain/discovery.dart';

import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;

import 'l10n/strings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final map = jsonDecode(
    await rootBundle.loadString('assets/spacer-demo.json'),
  ) as Map<String, dynamic>;
  runApp(Starter(map: map));
}

class Starter extends StatelessWidget {
  const Starter({required this.map, super.key});
  final Map<String, dynamic> map;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Unwalked',
    debugShowCheckedModeBanner: false,
    localizationsDelegates: const [
      Strings.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ],
    supportedLocales: Strings.supportedLocales,
    theme: ThemeData(colorSchemeSeed: const Color(0xff00684f)),
    darkTheme: ThemeData(
      colorSchemeSeed: const Color(0xff37cfa2),
      brightness: Brightness.dark,
    ),
    home: Demo(map: map),
  );
}

class Demo extends StatefulWidget {
  const Demo({required this.map, super.key});
  final Map<String, dynamic> map;
  @override
  State<Demo> createState() => _DemoState();
}

class _DemoState extends State<Demo> {
  bool visible = false;
  String route = 'A';
  @override
  Widget build(BuildContext context) {
    final t = Strings.of(context)!;
    final theme = Theme.of(context);
    final result = score(widget.map, route);
    return Scaffold(
      appBar: AppBar(title: const Text('Unwalked')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  t.tag.toUpperCase(),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(t.heading, style: theme.textTheme.headlineMedium),
                const SizedBox(height: 12),
                Text(t.question),
                const SizedBox(height: 20),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'A', label: Text('A')),
                    ButtonSegment(value: 'B', label: Text('B')),
                  ],
                  selected: {route},
                  onSelectionChanged: (v) => setState(() {
                    route = v.single;
                    visible = false;
                  }),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  key: const ValueKey('toggle'),
                  onPressed: () => setState(() => visible = !visible),
                  child: Text(visible ? t.hide : t.show),
                ),
                if (visible) ...[
                  const SizedBox(height: 20),
                  Text(
                    '+${result.fresh} ${t.answer}',
                    style: theme.textTheme.titleLarge,
                  ),
                  Text(
                    '${t.extra} · ${(100 * result.explored / result.total).round()}%',
                  ),
                ],
                const SizedBox(height: 24),
                Text(t.note, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
