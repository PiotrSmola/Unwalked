part of 'badge_art.dart';

extension _Motifs on _Studio {
  void boot() {
    rays(50, 53);
    forest(0x168759, 0x12462f);
    sparkle(70, 28, 5);
    sparkle(24, 28, 3);
    canvas.save();
    canvas.translate(49, 52);
    canvas.rotate(-0.2);
    canvas.translate(-49, -52);
    box(_ink, 20, 61, 61, 12, 4);
    for (final x in [23.0, 33.0, 52.0, 62.0, 72.0]) {
      box(_ink, x, 69, 7, 7, 2);
    }
    shape(
      Path()
        ..moveTo(23, 66)
        ..lineTo(28, 27)
        ..lineTo(49, 27)
        ..quadraticBezierTo(50, 47, 70, 50)
        ..quadraticBezierTo(83, 51, 80, 66)
        ..close(),
      0xf06b1c,
      3.8,
    );
    poly(_amber, [29, 35, 43, 35, 48, 50, 59, 61, 36, 60, 28, 51]);
    box(0x7d3e2e, 23, 23, 29, 11, 4, 3);
    poly(0x96432f, [24, 51, 33, 51, 43, 66, 23, 66], 2);
    box(_white, 20, 62, 62, 7, 3, 2.4);
    for (final (x, y) in [(47.0, 39.0), (51.0, 46.0), (58.0, 52.0)]) {
      line(_ink, 6, [x - 4, y + 1, x + 4, y - 2]);
      line(_white, 3, [x - 4, y + 1, x + 4, y - 2]);
    }
    line(_gold, 2.5, [68, 54, 73, 55]);
    canvas.restore();
  }

  void signs() {
    dot(_gold, 69, 37, 15);
    forest(0x168360, 0x10392c);
    box(0xc38347, 45, 17, 10, 63, 3, 3);
    line(_gold, 2, [48, 21, 48, 71]);
    poly(_cherry, [22, 26, 68, 26, 79, 36, 68, 46, 22, 46], 3);
    poly(_amber, [19, 57, 30, 47, 76, 47, 76, 67, 30, 67], 3);
    line(_white, 3, [39, 36, 63, 36]);
    line(_white, 3, [59, 32, 64, 36, 59, 40]);
    line(_ink, 3, [57, 57, 34, 57]);
    line(_ink, 3, [38, 53, 33, 57, 38, 61]);
    dot(_ink, 29, 36, 2);
    dot(_ink, 69, 57, 2);
    sparkle(30, 75, 3, _gold);
  }

  void summit() {
    rays(50, 55);
    dot(_gold, 61, 48, 22);
    poly(0xa94763, [0, 68, 23, 44, 44, 69, 76, 39, 100, 65, 100, 100, 0, 100]);
    line(_ink, 3, [47, 41, 47, 14]);
    poly(_cherry, [48, 15, 71, 22, 48, 30], 2.5);
    poly(0x3c365c, [0, 94, 47, 34, 100, 95, 100, 100, 0, 100], 3);
    poly(0x5966ab, [47, 36, 28, 84, 11, 84]);
    poly(_white, [26, 63, 47, 36, 70, 63, 53, 55, 47, 62, 41, 52]);
    poly(_ink, [0, 73, 33, 71, 53, 76, 100, 63, 100, 100, 0, 100]);
    shape(
      Path()
        ..moveTo(36, 96)
        ..quadraticBezierTo(36, 84, 54, 82)
        ..quadraticBezierTo(72, 79, 45, 69)
        ..quadraticBezierTo(86, 78, 59, 85)
        ..quadraticBezierTo(47, 89, 52, 96)
        ..close(),
      _gold,
    );
    sparkle(28, 32, 4);
  }

  void timer() {
    rays(50, 53);
    box(_gold, 42, 12, 16, 10, 3, 3);
    line(_ink, 6, [50, 22, 50, 28]);
    line(_ink, 7, [74, 23, 81, 31]);
    line(_gold, 3, [74, 23, 81, 31]);
    dot(_ice, 50, 54, 32, 3.5);
    dot(0x152652, 50, 54, 26, 2);
    shape(
      Path()
        ..moveTo(50, 54)
        ..lineTo(50, 31)
        ..arcTo(
          const Rect.fromLTWH(27, 31, 46, 46),
          -math.pi / 2,
          2 * math.pi / 3,
          false,
        )
        ..close(),
      _amber,
    );
    for (int i = 0; i < 12; i++) {
      final a = math.pi * i / 6;
      line(_white, 2, [
        50 + math.cos(a) * 20,
        54 + math.sin(a) * 20,
        50 + math.cos(a) * 23,
        54 + math.sin(a) * 23,
      ]);
    }
    line(_ink, 5, [45, 60, 61, 38]);
    line(_cherry, 2.5, [45, 60, 61, 38]);
    dot(_white, 50, 54, 5, 2);
    sparkle(16, 30, 4);
  }

  void sunrise() {
    rays(50, 56);
    dot(_gold, 50, 55, 29);
    dot(_white, 50, 55, 22);
    poly(0xc75c4d, [
      0,
      35,
      27,
      51,
      42,
      66,
      70,
      53,
      85,
      40,
      100,
      44,
      100,
      100,
      0,
      100,
    ]);
    poly(0x71354d, [0, 57, 35, 66, 61, 65, 100, 54, 100, 100, 0, 100]);
    box(0x068fb9, 0, 66, 100, 32);
    line(_gold, 3, [31, 67, 69, 67]);
    line(_gold, 3, [38, 73, 57, 73]);
    line(_gold, 2.5, [48, 79, 61, 79]);
    line(_gold, 2, [44, 84, 51, 84]);
    fir(15, 76, 35);
    fir(24, 77, 21);
    fir(81, 78, 32);
    poly(_ink, [0, 71, 28, 76, 43, 92, 71, 78, 100, 71, 100, 100, 0, 100]);
    shape(
      Path()
        ..moveTo(22, 27)
        ..quadraticBezierTo(44, 23, 51, 38)
        ..quadraticBezierTo(60, 25, 79, 29)
        ..quadraticBezierTo(62, 34, 53, 50)
        ..lineTo(48, 50)
        ..quadraticBezierTo(40, 34, 22, 27)
        ..close(),
      _ink,
    );
  }

  void owl() {
    dot(_gold, 36, 33, 15);
    dot(0x48248c, 43, 29, 14);
    sparkle(63, 23, 4);
    sparkle(76, 37, 3);
    sparkle(22, 53, 4);
    line(0x462e40, 6, [15, 77, 40, 74, 86, 69]);
    dot(0xa754cc, 51, 57, 23, 3);
    dot(0xf6b078, 51, 61, 15, 2);
    poly(0xb373e6, [28, 47, 28, 29, 44, 38, 58, 38, 74, 29, 74, 47, 51, 58], 3);
    for (final x in [40.0, 62.0]) {
      dot(_white, x, 47, 12, 2.5);
      dot(_gold, x, 47, 8);
      dot(_ink, x, 47, 6);
      dot(_white, x - 2, 45, 2);
      line(_amber, 4, [x, 72, x + 1, 76]);
    }
    poly(_amber, [45, 53, 57, 53, 51, 61], 2);
    line(0xb34a40, 2.5, [45, 64, 51, 67, 57, 64]);
  }

  void camp() {
    dot(_white, 64, 28, 10);
    forest(0x233d72, 0x12162e);
    sparkle(30, 26, 3);
    sparkle(48, 17, 3);
    sparkle(80, 40, 3);
    fir(23, 65, 28);
    poly(_amber, [18, 71, 44, 34, 68, 34, 87, 68, 57, 74], 3);
    poly(0xff7125, [43, 35, 67, 35, 85, 67, 59, 72]);
    line(_gold, 3, [52, 40, 65, 66]);
    poly(_gold, [17, 71, 44, 34, 61, 74], 3);
    poly(_ink, [30, 71, 44, 49, 50, 72]);
    line(_ink, 3, [40, 27, 45, 36, 50, 27]);
    line(_amber, 2.4, [38, 81, 57, 81]);
  }

  void calendar() {
    rays(50, 53);
    forest(0x198c48, 0x113d2c);
    canvas.save();
    canvas.translate(50, 50);
    canvas.rotate(-0.09);
    canvas.translate(-50, -50);
    box(_ice, 22, 25, 56, 53, 6, 3);
    box(_white, 22, 24, 56, 50, 6, 3);
    box(_cherry, 22, 24, 56, 17, 5, 3);
    for (final x in [35.0, 65.0]) {
      box(_gold, x - 3, 18, 6, 13, 3, 2.4);
    }
    for (final x in [32.0, 43.0, 54.0, 65.0]) {
      for (final y in [49.0, 62.0]) {
        if (x == 65 && y == 62) continue;
        box(_teal, x - 3, y - 3, 7, 7, 2);
      }
    }
    dot(_gold, 66, 63, 14, 2.8);
    line(_ink, 4, [59, 63, 64, 68, 73, 58]);
    canvas.restore();
    sparkle(22, 21, 4);
  }

  void pack() {
    forest(0x226089, 0x143d43);
    dot(_gold, 71, 29, 12);
    sparkle(22, 36, 3);
    box(_mint, 41, 14, 18, 15, 5, 3);
    box(_ink, 46, 19, 8, 7);
    box(0xc95a34, 19, 46, 62, 29, 6, 3);
    box(_amber, 26, 26, 48, 55, 10, 3.5);
    box(0xfa8d3c, 29, 48, 42, 29, 8);
    box(0xed6441, 25, 28, 50, 24, 11, 3);
    box(_mint, 21, 21, 58, 14, 7, 3);
    dot(_teal, 71, 28, 4);
    dot(_mint, 71, 28, 2);
    for (final x in [36.0, 64.0]) {
      box(0x704638, x - 3, 20, 6, 34, 2, 2);
      box(_white, x - 4, 44, 8, 8, 2, 2);
    }
    box(_amber, 35, 57, 30, 18, 4, 2.5);
    line(_ink, 2, [36, 63, 64, 63]);
    line(_ink, 2, [57, 63, 57, 68]);
    poly(_white, [45, 42, 50, 37, 55, 42, 50, 47], 1.6);
  }

  void lodge() {
    dot(_gold, 36, 37, 16);
    sparkle(60, 22, 3);
    sparkle(19, 38, 3);
    forest(0x784c78, 0x2d1d37);
    box(_cherry, 59, 27, 9, 24, 1, 3);
    box(0xc83d17, 27, 50, 46, 25, 2, 3);
    poly(0xf26120, [27, 53, 50, 31, 73, 53], 2);
    for (final y in [55.0, 62.0, 69.0]) {
      line(0xff9b58, 2.5, [30, y, 70, y]);
    }
    box(0x5c3129, 44, 54, 13, 21, 2, 2.5);
    dot(_gold, 53, 65, 1.3);
    for (final x in [31.0, 60.0]) {
      box(_gold, x, 55, 9, 11, 1, 2);
    }
    poly(_white, [19, 51, 50, 24, 81, 51, 76, 57, 50, 36, 24, 57], 3);
    dot(_amber, 50, 46, 4, 2);
    fir(21, 78, 27);
    fir(78, 79, 31);
    line(_gold, 3, [41, 80, 59, 80]);
    line(_gold, 2, [46, 85, 54, 85]);
  }

  void compass() {
    rays(50, 50);
    dot(_gold, 50, 50, 36, 3.5);
    dot(0x102855, 50, 50, 30, 2.5);
    for (int i = 0; i < 16; i++) {
      final a = math.pi * i / 8;
      final r = i % 4 == 0 ? 20.0 : 25.0;
      line(_ice, 2, [
        50 + math.cos(a) * r,
        50 + math.sin(a) * r,
        50 + math.cos(a) * 28,
        50 + math.sin(a) * 28,
      ]);
    }
    poly(_mint, [27, 34, 54, 41, 73, 66, 46, 59], 2.5);
    poly(_white, [33, 73, 40, 44, 67, 27, 60, 56], 3);
    poly(_cherry, [40, 44, 67, 27, 60, 56], 2);
    poly(0xf78053, [40, 44, 67, 27, 50, 50]);
    dot(_gold, 50, 50, 5, 2.5);
    sparkle(23, 24, 4);
    sparkle(78, 76, 3);
  }

  void bridge() {
    dot(_gold, 50, 43, 20);
    dot(_white, 50, 43, 15);
    poly(0x29496c, [0, 43, 34, 63, 72, 56, 100, 35, 100, 100, 0, 100]);
    box(0x007ed9, 0, 66, 100, 32);
    for (final x in [20.0, 34.0, 52.0, 69.0]) {
      line(_ice, 2, [x, 74, x + 9, 74]);
      line(_teal, 3, [x - 4, 79, x + 3, 79]);
    }
    for (final x in [20.0, 39.0, 50.0, 61.0, 80.0]) {
      final y = x == 50 ? 49.0 : 41.0;
      line(_ink, 2.5, [x, y, x, 61]);
    }
    final cable = Path()
      ..moveTo(2, 53)
      ..quadraticBezierTo(22, 43, 29, 22)
      ..quadraticBezierTo(50, 76, 71, 22)
      ..quadraticBezierTo(78, 43, 98, 53);
    outline(cable, _ink, 5);
    outline(cable, _cherry, 2.5);
    for (final x in [29.0, 71.0]) {
      box(_cherry, x - 4, 22, 8, 48, 1, 2.5);
      box(_white, x - 5, 21, 10, 6, 1, 2);
      line(_amber, 1.6, [x - 1, 31, x - 1, 55]);
    }
    box(_cherry, 0, 57, 100, 8, 0, 3);
    line(_amber, 2, [5, 60, 95, 60]);
    line(_gold, 2, [44, 84, 56, 84]);
  }

  void century() {
    rays(50, 48);
    for (final direction in [1.0, -1.0]) {
      canvas.save();
      canvas.translate(50, 50);
      canvas.scale(direction, 1);
      canvas.translate(-50, -50);
      poly(_white, [39, 40, 12, 24, 19, 50, 28, 63, 42, 66], 3);
      line(_ink, 2.5, [15, 35, 33, 45]);
      line(_ink, 2.5, [18, 45, 33, 53]);
      canvas.restore();
    }
    dot(_amber, 50, 50, 29, 3.5);
    dot(0xb20c2a, 50, 50, 23, 2);
    line(_white, 4, [31, 45, 36, 41, 36, 58]);
    line(_white, 3, [32, 58, 40, 58]);
    for (final x in [44.0, 57.0]) {
      box(_white, x, 39, 11, 21, 5);
      box(0xb20c2a, x + 4, 43, 3, 13, 1.5);
    }
    sparkle(50, 18, 6, _white);
    sparkle(50, 67, 3, _gold);
  }

  void hourglass() {
    sparkle(21, 46, 5);
    sparkle(75, 35, 3);
    sparkle(74, 70, 6, _gold);
    sparkle(29, 72, 3);
    final glass = Path()
      ..moveTo(30, 26)
      ..lineTo(70, 26)
      ..quadraticBezierTo(71, 42, 55, 50)
      ..quadraticBezierTo(71, 58, 70, 74)
      ..lineTo(30, 74)
      ..quadraticBezierTo(29, 58, 45, 50)
      ..quadraticBezierTo(29, 42, 30, 26)
      ..close();
    shape(glass, _ice, 3.5);
    shape(
      Path()
        ..moveTo(36, 34)
        ..lineTo(64, 34)
        ..quadraticBezierTo(61, 42, 50, 48)
        ..quadraticBezierTo(39, 42, 36, 34)
        ..close(),
      _amber,
    );
    poly(_amber, [33, 73, 36, 66, 50, 59, 64, 66, 67, 73]);
    line(_amber, 2.4, [50, 45, 50, 62]);
    line(_white, 3, [35, 31, 37, 37, 40, 41]);
    line(_white, 2.5, [38, 60, 35, 65]);
    for (final y in [19.0, 72.0]) {
      box(_gold, 25, y, 50, 10, 4, 3);
      line(_white, 2, [31, y + 3, 45, y + 3]);
    }
  }

  void balloon() {
    box(_white, 6, 36, 31, 5, 3);
    box(_white, 69, 44, 31, 6, 3);
    forest(0x529e57, 0x185239);
    line(_ink, 2, [43, 58, 46, 71, 54, 71, 57, 58]);
    box(_amber, 43, 69, 14, 10, 2, 2.5);
    shape(
      Path()
        ..moveTo(42, 61)
        ..cubicTo(32, 48, 20, 45, 26, 28)
        ..cubicTo(34, 5, 66, 5, 74, 28)
        ..cubicTo(80, 45, 68, 48, 58, 61)
        ..close(),
      _cherry,
      3,
    );
    shape(
      Path()
        ..moveTo(44, 59)
        ..cubicTo(25, 27, 42, 14, 50, 14)
        ..cubicTo(58, 14, 75, 27, 56, 59)
        ..close(),
      _gold,
    );
    shape(
      Path()
        ..moveTo(48, 59)
        ..quadraticBezierTo(42, 31, 50, 14)
        ..quadraticBezierTo(58, 31, 52, 59)
        ..close(),
      _cherry,
    );
    line(_white, 3, [32, 28, 34, 25, 37, 22]);
    box(_gold, 40, 57, 20, 6, 2, 2.4);
    sparkle(20, 54, 3);
  }

  void camera() {
    rays(50, 52);
    sparkle(28, 24, 4);
    sparkle(74, 24, 3);
    box(_amber, 23, 29, 12, 9, 2, 2.5);
    poly(_white, [32, 36, 40, 25, 60, 25, 68, 36], 3);
    box(_white, 15, 34, 70, 41, 7, 3.5);
    box(0x393941, 17, 45, 66, 21);
    box(_amber, 68, 37, 11, 6, 2, 1.8);
    dot(_cherry, 25, 40, 2.5);
    line(_ink, 3, [19, 46, 80, 46]);
    dot(_white, 50, 55, 20, 3);
    dot(0x2351a1, 50, 55, 15, 2.5);
    dot(_ink, 50, 55, 9);
    dot(_ice, 45, 49, 4);
    line(_mint, 2.5, [55, 66, 59, 63, 61, 59]);
    sparkle(71, 42, 6);
  }

  void map() {
    rays(50, 50);
    sparkle(22, 33, 3);
    sparkle(72, 28, 4);
    poly(_white, [
      17,
      42,
      38,
      34,
      60,
      42,
      78,
      35,
      85,
      70,
      62,
      79,
      37,
      71,
      13,
      78,
    ], 3);
    poly(_mint, [19, 44, 36, 38, 35, 55, 17, 62]);
    poly(_amber, [61, 45, 76, 39, 80, 59, 62, 53]);
    poly(_mint, [39, 57, 59, 64, 60, 76, 39, 69]);
    line(_teal, 3, [18, 71, 39, 58, 61, 64, 81, 53]);
    line(_ink, 2, [38, 35, 37, 71]);
    line(_ink, 2, [60, 42, 62, 79]);
    dot(_ink, 50, 62, 4);
    shape(
      Path()
        ..moveTo(50, 61)
        ..cubicTo(44, 54, 32, 41, 32, 32)
        ..cubicTo(32, 9, 68, 9, 68, 32)
        ..cubicTo(68, 41, 56, 54, 50, 61)
        ..close(),
      _cherry,
      3.5,
    );
    dot(_white, 50, 32, 8, 2.5);
    line(0xff9a73, 2.5, [38, 29, 41, 24, 45, 22]);
  }

  void binoculars() {
    dot(_white, 51, 43, 22);
    forest(0x137964, 0x123a34);
    box(_amber, 38, 42, 24, 14, 4, 3);
    for (final x in [33.0, 67.0]) {
      final k = x < 50 ? 1.0 : -1.0;
      box(_gold, x + 6 * k - 9, 24, 18, 11, 4, 3);
      poly(0x31416c, [
        x + 6 * k - 10,
        32,
        x + 6 * k + 10,
        32,
        x + 15,
        58,
        x - 15,
        58,
      ], 3);
      line(_ice, 2, [x + 6 * k - 5, 36, x - 6, 48]);
      dot(_amber, x, 58, 16, 3);
      dot(_teal, x, 58, 11, 2.5);
      dot(_ice, x - 3, 54, 4);
      line(_mint, 2.2, [x, 65, x + 4, 63, x + 6, 60]);
    }
    dot(_gold, 50, 46, 4.5, 2);
    sparkle(26, 24, 3);
  }

  void lighthouse() {
    dot(_gold, 68, 46, 15);
    poly(_white, [44, 35, 0, 20, 0, 48, 44, 40]);
    poly(_white, [55, 35, 100, 20, 100, 48, 55, 40]);
    box(0x144fa6, 0, 62, 100, 38);
    for (final y in [68.0, 75.0, 82.0]) {
      line(_ice, 2, [14, y, 28, y, 32, y - 2]);
      line(_mint, 2, [67, y - 1, 70, y, 89, y]);
    }
    poly(_ink, [10, 88, 34, 70, 55, 67, 72, 77, 89, 92, 50, 100]);
    poly(_white, [42, 40, 57, 40, 62, 76, 36, 76], 3);
    poly(_cherry, [42, 47, 56, 42, 57, 51, 40, 57]);
    poly(_cherry, [40, 63, 58, 56, 59, 66, 38, 73]);
    line(_ink, 3, [50, 16, 50, 26]);
    box(_gold, 40, 29, 19, 15, 1, 3);
    poly(_cherry, [35, 30, 50, 19, 64, 30], 2.7);
    line(_ink, 4, [35, 43, 64, 43]);
    sparkle(49, 36, 5);
  }

  void earth() {
    rays(50, 48);
    dot(0x1175e5, 50, 48, 29, 3.5);
    dot(0x42c3ff, 46, 44, 24);
    poly(_mint, [
      24,
      43,
      31,
      30,
      41,
      24,
      53,
      24,
      48,
      33,
      38,
      36,
      36,
      42,
      41,
      47,
      35,
      51,
      27,
      48,
    ], 1.7);
    poly(_mint, [35, 52, 42, 49, 54, 55, 50, 62, 44, 70, 40, 63, 40, 59], 1.7);
    poly(_mint, [
      54,
      37,
      65,
      28,
      74,
      39,
      77,
      52,
      72,
      55,
      68,
      65,
      61,
      66,
      59,
      51,
      53,
      48,
      57,
      41,
    ], 1.7);
    for (final k in [1.0, -1.0]) {
      canvas.save();
      canvas.translate(50, 50);
      canvas.scale(k, 1);
      canvas.translate(-50, -50);
      outline(
        Path()
          ..moveTo(48, 84)
          ..quadraticBezierTo(19, 80, 14, 52),
        _gold,
        2.4,
      );
      for (final (x, y) in [(16.0, 57.0), (21.0, 68.0), (30.0, 77.0)]) {
        poly(_gold, [
          x,
          y + 3,
          x - 9,
          y - 9,
          x - 3,
          y - 7,
          x,
          y - 1,
          x + 1,
          y - 9,
          x + 5,
          y - 3,
          x + 4,
          y + 3,
        ]);
      }
      canvas.restore();
    }
    sparkle(23, 28, 4);
    sparkle(76, 29, 4);
    poly(_gold, [
      50,
      7,
      55,
      18,
      67,
      19,
      58,
      27,
      60,
      38,
      50,
      32,
      40,
      38,
      42,
      27,
      33,
      19,
      45,
      18,
    ], 2.5);
    sparkle(50, 82, 6, _gold);
  }
}
