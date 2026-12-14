import 'dart:io';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unwalked/domain/achievements.dart';
import 'package:unwalked/ui/badge_art.dart';

void main() {
  testWidgets('Badges are distinct with neutral accents', (tester) async {
    const gallery = Key('gallery');
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: RepaintBoundary(
            key: gallery,
            child: ColoredBox(
              color: const Color(0xff101215),
              child: SizedBox(
                width: 700,
                height: 560,
                child: Wrap(
                  children: [
                    for (final badge in Achievement.values)
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: TrailBadge(badge, size: 112),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final hashes = <String>{};
    final art = find.descendant(
      of: find.byType(TrailBadge),
      matching: find.byType(RepaintBoundary),
    );
    expect(art, findsNWidgets(20));
    await tester.runAsync(() async {
      final parts = tester.renderObjectList<RenderRepaintBoundary>(art);
      for (final (index, part) in parts.indexed) {
        final image = await part.toImage();
        final bytes = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        image.dispose();
        final rgba = bytes.buffer.asUint8List(
          bytes.offsetInBytes,
          bytes.lengthInBytes,
        );
        hashes.add(sha256.convert(rgba).toString());
        var charcoal = false;
        var white = false;
        for (var i = 0; i < rgba.length; i += 4) {
          final r = rgba[i];
          if (rgba[i + 3] != 255 || r != rgba[i + 1] || r != rgba[i + 2]) {
            continue;
          }
          if (r <= 35) charcoal = true;
          if (r >= 250) white = true;
          if (charcoal && white) break;
        }
        final name = Achievement.values[index].name;
        expect(charcoal, isTrue, reason: '$name needs a neutral dark outline');
        expect(white, isTrue, reason: '$name needs a neutral white highlight');
      }
      if (const bool.fromEnvironment('EXPORT_BADGES')) {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(gallery),
        );
        final sheet = await boundary.toImage(pixelRatio: 2);
        final data = await sheet.toByteData(format: ui.ImageByteFormat.png);
        File('docs/screenshots/badges.png')
            .writeAsBytesSync(data!.buffer.asUint8List());
        sheet.dispose();
      }
    });
    expect(hashes, hasLength(Achievement.values.length));
  });
}
