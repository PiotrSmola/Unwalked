import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unwalked/app.dart';
import 'package:unwalked/core/database.dart';
import 'package:unwalked/core/journal.dart';
import 'package:unwalked/domain/achievements.dart';
import 'package:unwalked/l10n/strings.dart';
import 'package:unwalked/ui/badge_copy.dart';

import 'graph_test.dart' show demo;

void main() {
  test('Polish and English translations cover the same messages and regional badges', () {
    Map<String, dynamic> messages(String language) {
      final entries = jsonDecode(
        File('lib/l10n/app_$language.arb').readAsStringSync(),
      ) as Map<String, dynamic>;
      entries.removeWhere((key, _) => key.startsWith('@'));
      expect(
        entries.values,
        everyElement(isA<String>().having((s) => s.trim(), 'text', isNotEmpty)),
      );
      return entries;
    }

    expect(messages('pl').keys, unorderedEquals(messages('en').keys));
    final pl = lookupStrings(const Locale('pl'));
    final en = lookupStrings(const Locale('en'));
    for (final badge in Achievement.regional) {
      final polish = badge.copy(pl), english = badge.copy(en);
      expect(english.title, polish.title);
      expect(
        english.hint.split('\n').first,
        isNot(polish.hint.split('\n').first),
        reason: badge.name,
      );
    }
    expect(
      Achievement.rzeszow.copy(pl).hint,
      startsWith('Most Mazowieckiego\n'),
    );
    expect(
      Achievement.rzeszow.copy(en).hint,
      startsWith('Tadeusz Mazowiecki Bridge\n'),
    );
  });

  testWidgets(
    'Switch languages in Settings, reopen the app and follow the device again',
    (tester) async {
      tester.platformDispatcher.localesTestValue = const [Locale('pl', 'PL')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      final repo = Repository(WalkDatabase(NativeDatabase.memory()));
      addTearDown(repo.db.close);
      final map = demo();
      Future<void> start() async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              repository.overrideWithValue(repo),
              catalog.overrideWith((ref) async => [map]),
            ],
            child: const Unwalked(),
          ),
        );
        await tester.pumpAndSettle();
      }

      Future<void> tap(Finder f) async {
        await tester.tap(f);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      await start();
      expect(find.text('Mapa'), findsOneWidget);
      await tap(find.byIcon(Icons.settings_outlined));
      expect(find.text('Język'), findsOneWidget);
      await tap(find.text('English'));
      expect(find.text('Language'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();

      await start();
      expect(find.text('Map'), findsOneWidget);
      await tap(find.byIcon(Icons.settings_outlined));
      await tap(find.text('Polski'));
      expect(find.text('Ustawienia'), findsOneWidget);
      tester.platformDispatcher.localesTestValue = const [Locale('en', 'GB')];
      await tester.pumpAndSettle();
      expect(find.text('Język'), findsOneWidget);
      await tap(find.text('Systemowy').first);
      expect(find.text('Settings'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );
}
