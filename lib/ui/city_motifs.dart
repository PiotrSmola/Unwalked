part of 'badge_art.dart';

extension _CityStudio on _Studio {
  void cityScene(City city) {
    switch (city) {
      case City.bialystok:
        seal(_Frame.arch, _gold, 0x217bcf, 0x8feaff, palace);
      case City.bydgoszcz:
        seal(_Frame.round, 0xff8848, 0x42347e, 0xff9286, granaries);
      case City.gdansk:
        seal(_Frame.shield, _mint, 0x006ea6, 0x48dfdd, craneGate);
      case City.gorzow:
        seal(_Frame.hex, 0xffb169, 0xd6465b, 0xffbf57, viaduct);
      case City.katowice:
        seal(_Frame.round, 0x79cfff, 0x30146b, 0xcb59ba, arena);
      case City.kielce:
        seal(_Frame.arch, 0x5ceca9, 0x0d83ce, 0x9ce5ff, quarry);
      case City.krakow:
        seal(_Frame.hex, _gold, 0xe83546, 0xffad43, dragon);
      case City.lublin:
        seal(_Frame.shield, 0xee6b76, 0x3945a5, 0xf69090, oldGate);
      case City.lodz:
        seal(_Frame.round, 0x55ded4, 0x155592, 0x4abdbc, mill);
      case City.olsztyn:
        seal(_Frame.hex, 0x8af397, 0xf05e64, 0xffc951, sails);
      case City.opole:
        seal(_Frame.arch, 0xf5903e, 0x1a64cf, 0x7cdfef, tower);
      case City.poznan:
        seal(_Frame.shield, 0xaec5ff, 0x174989, 0x52cbe9, goats);
      case City.rzeszow:
        seal(_Frame.round, _gold, 0x17297c, 0x575ae3, cableBridge);
      case City.szczecin:
        seal(_Frame.hex, 0xff9f40, 0x0477a8, 0x8ce4ff, harbour);
      case City.torun:
        seal(_Frame.arch, 0xffaa64, 0x492161, 0xe5476b, gingerbread);
      case City.warszawa:
        seal(_Frame.shield, 0xff6165, 0x303a94, 0x6098ff, skyline);
      case City.wroclaw:
        seal(_Frame.round, 0x81dffa, 0x00766d, 0x6fddad, gnome);
      case City.zielonaGora:
        seal(_Frame.hex, 0xc194ff, 0x007358, 0x98df58, vine);
    }
  }

  void water(double y) {
    box(0x08528e, 0, y, 100, 100 - y);
    line(0x44e5eb, 2.4, [17, y + 5, 35, y + 5, 38, y + 7, 53, y + 7]);
    line(_white, 2, [63, y + 5, 84, y + 5]);
    line(0x49b8ff, 2.4, [42, y + 13, 60, y + 13]);
  }

  void clock(double x, double y, double r) {
    dot(_white, x, y, r, 2.5);
    line(_ink, 2, [x, y - r * .56, x, y, x + r * .48, y + 1]);
  }

  void palace() {
    dot(_gold, 69, 34, 11);
    sparkle(28, 32, 5);
    box(0x116c49, 0, 66, 100, 32);
    box(0xffdf8e, 11, 48, 78, 22, 1, 2.8);
    box(0x086551, 10, 42, 80, 7, 1, 2.5);
    for (final x in [18.0, 28.0, 72.0, 82.0]) {
      box(_ink, x - 2, 54, 4, 10, 1);
    }
    box(_white, 34, 43, 32, 29, 1, 2.5);
    for (final x in [40.0, 47.0, 54.0, 61.0]) {
      line(0x653826, 2.5, [x, 50, x, 67]);
    }
    line(_ink, 2.5, [50, 19, 50, 36]);
    dot(_gold, 50, 19, 3, 1.8);
    dot(0x059875, 50, 34, 8, 2.5);
    poly(_white, [30, 46, 50, 31, 70, 46], 2.7);
    dot(_gold, 50, 40, 3, 1.5);
    line(_ink, 3, [29, 72, 71, 72]);
    poly(_amber, [43, 74, 57, 74, 71, 90, 29, 90]);
  }

  void granaries() {
    dot(_gold, 63, 29, 12);
    sparkle(32, 23, 4);
    for (final (x, y) in [(18.0, 39.0), (60.0, 35.0), (39.0, 26.0)]) {
      poly(0xffedcd, [
        x,
        69,
        x,
        y + 14,
        x + 11,
        y,
        x + 22,
        y + 14,
        x + 22,
        69,
      ], 2.7);
      line(0x5a281a, 2.6, [x, y + 15, x + 22, y + 15]);
      line(0x5a281a, 2.6, [x, 56, x + 22, 56]);
      line(0x5a281a, 2, [x + 3, 58, x + 17, 68]);
      line(0x5a281a, 2, [x + 17, 58, x + 3, 68]);
      box(0x56291b, x + 8, y + 7, 6, 8, 1);
      box(_ink, x + 9, y + 18, 5, 6);
      line(_ink, 4, [x - 2, y + 15, x + 11, y - 1, x + 24, y + 15]);
    }
    water(70);
  }

  void craneGate() {
    dot(_gold, 66, 34, 13);
    sparkle(27, 30, 5);
    for (final x in [20.0, 60.0]) {
      box(0xd34b29, x, 45, 20, 27, 2, 2.7);
      poly(0x943018, [x - 3, 46, x + 10, 33, x + 23, 46], 2.6);
      box(_ink, x + 7, 53, 4, 8, 1);
    }
    poly(0x70381d, [
      34,
      34,
      65,
      34,
      65,
      54,
      59,
      61,
      59,
      72,
      41,
      72,
      41,
      60,
      34,
      54,
    ], 3);
    poly(0xff562e, [30, 35, 41, 20, 59, 20, 69, 35], 3);
    for (final x in [41.0, 49.0, 57.0]) {
      line(0xe98e46, 2, [x, 39, x, 52]);
    }
    box(_ink, 45, 60, 10, 16, 5);
    water(72);
  }

  void viaduct() {
    dot(_gold, 56, 39, 16);
    sparkle(28, 32, 5);
    box(0x354368, 15, 37, 29, 12, 4, 2.5);
    for (final x in [20.0, 28.0, 36.0]) {
      box(_ice, x, 40, 4, 4, 1);
    }
    box(0xad412a, 8, 48, 84, 29, 0, 3);
    for (final x in [22.0, 50.0, 78.0]) {
      box(0xffb367, x - 11, 54, 22, 32, 11, 2.4);
      box(0x263855, x - 7, 59, 14, 25, 7, 2);
    }
    line(_ink, 3, [9, 49, 89, 49]);
    water(73);
  }

  void arena() {
    dot(_gold, 65, 32, 11);
    sparkle(26, 39, 5);
    sparkle(42, 21, 4);
    box(0x2b1546, 0, 69, 100, 26);
    poly(0x254375, [22, 49, 79, 49, 69, 70, 32, 70], 3);
    for (var x = 32.0; x <= 68; x += 9) {
      line(0x7dc7ff, 2.2, [x, 57, (x - 50) * .78 + 50, 66]);
    }
    shape(
      Path()
        ..moveTo(28, 47)
        ..quadraticBezierTo(50, 22, 72, 47)
        ..close(),
      _ice,
      3,
    );
    line(_ink, 3, [50, 37, 50, 29]);
    poly(_white, [12, 49, 30, 43, 70, 43, 88, 49, 72, 56, 28, 56], 3);
    line(0x6482c1, 2.6, [30, 50, 70, 50]);
    line(_gold, 3, [41, 76, 59, 76]);
  }

  void quarry() {
    dot(_gold, 41, 32, 13);
    forest(0x007c53, 0x143635);
    poly(0x9086b7, [
      10,
      76,
      21,
      50,
      34,
      49,
      45,
      34,
      54,
      33,
      61,
      50,
      72,
      48,
      87,
      76,
    ], 3);
    poly(_white, [
      21,
      63,
      24,
      52,
      36,
      51,
      46,
      36,
      52,
      36,
      43,
      48,
      45,
      51,
      35,
      55,
      33,
      61,
    ]);
    poly(0x3e3962, [40, 75, 53, 47, 51, 60, 61, 55, 67, 75]);
    line(_ink, 3, [69, 18, 69, 48]);
    line(_ink, 3, [62, 26, 76, 26]);
    water(73);
  }

  void dragon() {
    rays(50, 47);
    sparkle(62, 23, 5);
    poly(_gold, [
      23,
      67,
      14,
      57,
      23,
      51,
      14,
      40,
      27,
      37,
      20,
      23,
      38,
      27,
      45,
      19,
      48,
      38,
    ], 3);
    poly(0x09ad65, [
      26,
      83,
      31,
      60,
      23,
      44,
      32,
      30,
      52,
      29,
      58,
      39,
      74,
      39,
      76,
      51,
      49,
      52,
      63,
      61,
      54,
      67,
      45,
      62,
      54,
      84,
    ], 3.2);
    poly(0x8eee82, [46, 81, 39, 63, 44, 64, 52, 81]);
    dot(_white, 43, 40, 7, 2.4);
    dot(_ink, 45, 40, 3.2);
    dot(_ink, 68, 44, 2.2);
    poly(_white, [55, 52, 62, 52, 59, 58], 1.6);
    poly(_gold, [70, 57, 83, 53, 80, 60, 91, 63, 73, 69, 76, 62], 2);
  }

  void oldGate() {
    dot(_gold, 68, 36, 10);
    sparkle(25, 34, 4);
    box(0x392344, 0, 60, 100, 39);
    box(0xc6472b, 27, 50, 46, 28, 1, 3);
    box(0xffe6bd, 35, 32, 30, 22, 1, 2.7);
    line(_ink, 2.5, [50, 11, 50, 24]);
    poly(0x009d88, [30, 34, 42, 23, 50, 15, 58, 23, 70, 34], 2.8);
    clock(50, 43, 7.5);
    box(_ink, 42, 59, 16, 24, 8);
    for (final x in [32.0, 64.0]) {
      box(0xff9a53, x, 61, 4, 5);
    }
    line(_gold, 3, [31, 78, 69, 78]);
  }

  void mill() {
    dot(_gold, 33, 36, 14);
    for (final x in [58.0, 70.0]) {
      poly(0xb64327, [x - 2, 58, x, 25, x + 6, 25, x + 8, 58], 2.6);
      box(_white, x, 30, 6, 5);
    }
    poly(0xed5d2f, [
      15,
      73,
      15,
      48,
      35,
      36,
      35,
      48,
      54,
      36,
      54,
      48,
      79,
      48,
      83,
      73,
    ], 3);
    for (var i = 0; i < 5; i++) {
      final x = 22.0 + i * 12;
      box(0xffce68, x, 54, 7, 13, 3, 2);
    }
    line(_ink, 4, [12, 74, 88, 74]);
    line(_white, 2.2, [34, 80, 66, 80]);
  }

  void sails() {
    dot(_gold, 65, 35, 13);
    forest(0x086755, 0x094232);
    water(63);
    line(_ink, 3, [48, 19, 48, 67]);
    poly(_white, [45, 22, 45, 59, 19, 59], 2.7);
    poly(_cherry, [53, 29, 76, 59, 53, 59], 2.7);
    poly(0x354582, [18, 64, 82, 64, 67, 74, 30, 74], 2.8);
    line(_white, 2, [36, 68, 61, 68]);
    line(_ice, 2, [37, 80, 54, 80]);
  }

  void tower() {
    dot(_gold, 66, 33, 12);
    sparkle(29, 40, 5);
    forest(0x057449, 0x133332);
    box(0xe17e44, 35, 34, 30, 45, 2, 3);
    box(0xffbb60, 40, 37, 8, 39, 2);
    poly(0x037868, [32, 35, 50, 12, 68, 35], 3);
    box(0xf19a57, 32, 34, 36, 9, 1, 2.4);
    for (final x in [38.0, 46.0, 54.0, 62.0]) {
      line(_ink, 2, [x, 35, x, 40]);
    }
    for (final y in [48.0, 60.0]) {
      box(_ink, 49, y, 4, 8, 2);
    }
    line(_ink, 3, [28, 78, 72, 78]);
    line(_white, 2, [38, 82, 61, 82]);
  }

  void goats() {
    dot(_gold, 50, 36, 19);
    for (final direction in [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(50, 0);
      canvas.scale(direction, 1);
      canvas.translate(-50, 0);
      line(_ink, 6, [40, 42, 39, 31, 29, 23]);
      line(0xff9f3a, 2, [40, 42, 39, 31, 29, 23]);
      poly(_white, [
        14,
        68,
        27,
        46,
        19,
        35,
        32,
        39,
        38,
        35,
        50,
        51,
        43,
        59,
        33,
        53,
        34,
        68,
      ], 2.8);
      poly(_white, [36, 55, 43, 58, 39, 65], 2);
      dot(_ink, 36, 45, 2.8);
      line(_cherry, 4, [20, 57, 33, 62]);
      canvas.restore();
    }
    box(0x72422e, 8, 68, 83, 27, 1, 3);
    clock(50, 72, 10);
  }

  void cableBridge() {
    dot(_gold, 31, 32, 10);
    sparkle(71, 29, 5);
    sparkle(60, 18, 3);
    water(67);
    for (var i = 0; i < 4; i++) {
      final y = 25.0 + i * 8;
      line(i == 0 ? _white : _ice, 2.0, [
        10.0 + 9 * i,
        65,
        53,
        y,
        91.0 - 9 * i,
        65,
      ]);
    }
    poly(_white, [44, 68, 51, 19, 56, 19, 60, 68, 54, 68, 53, 43, 49, 68], 2.4);
    box(0xff5746, 6, 63, 88, 7, 0, 2.4);
    line(_white, 2.5, [40, 77, 64, 77]);
  }

  void harbour() {
    dot(_gold, 67, 35, 14);
    for (final (x, y) in [(17.0, 37.0), (47.0, 30.0)]) {
      poly(0xf15331, [
        x,
        72,
        x + 8,
        y + 12,
        x + 16,
        y + 12,
        x + 23,
        72,
        x + 16,
        72,
        x + 12,
        y + 23,
        x + 7,
        72,
      ], 2.5);
      line(_ink, 2, [x + 35, y - 9, x + 35, y + 9, x + 32, y + 10]);
      line(_ink, 2, [x + 3, y, x + 12, y - 8, x + 36, y - 9]);
      poly(_amber, [
        x,
        y + 8,
        x + 35,
        y - 11,
        x + 37,
        y - 6,
        x + 9,
        y + 13,
        x,
        y + 13,
      ], 2.3);
      box(0xf24f2e, x + 3, y + 4, 15, 12, 2, 2);
      box(_white, x + 10, y + 6, 5, 4);
    }
    water(72);
  }

  void gingerbread() {
    sparkle(24, 38, 5);
    sparkle(76, 29, 4);
    final cookie = Path()
      ..moveTo(37, 39)
      ..cubicTo(25, 11, 75, 11, 63, 39)
      ..cubicTo(92, 30, 90, 58, 66, 56)
      ..lineTo(73, 71)
      ..cubicTo(78, 83, 58, 87, 50, 67)
      ..cubicTo(42, 87, 22, 83, 27, 71)
      ..lineTo(34, 56)
      ..cubicTo(10, 58, 8, 30, 37, 39)
      ..close();
    shape(cookie, 0xc1652c, 3);
    for (final x in [44.0, 56.0]) {
      dot(_ink, x, 30, 2.5);
    }
    shape(
      Path()
        ..moveTo(44, 36)
        ..quadraticBezierTo(50, 44, 56, 36)
        ..close(),
      _white,
    );
    for (final y in [48.0, 57.0]) {
      dot(_white, 50, y, 3.2);
    }
    for (final x in [27.0, 73.0]) {
      line(_white, 3, [x - 1, 43, x + 1, 51]);
    }
    line(_white, 3, [31, 69, 38, 73]);
    line(_white, 3, [62, 73, 69, 69]);
  }

  void skyline() {
    dot(_gold, 65, 33, 13);
    sparkle(25, 38, 4);
    box(0x17224a, 0, 62, 100, 36);
    line(_ink, 2.7, [50, 11, 50, 32]);
    poly(0x449a9a, [37, 36, 50, 19, 63, 36], 2.5);
    box(0xffdc92, 38, 35, 24, 28, 1, 2.4);
    clock(50, 43, 7);
    box(0xffdfa0, 30, 54, 40, 24, 1, 2.5);
    box(0xf4ac61, 17, 64, 66, 15, 1, 2.5);
    for (var i = 0; i < 5; i++) {
      final x = 34.0 + i * 8;
      line(_ink, 2.4, [x, 58, x, 62]);
      line(_ink, 2.8, [x, 69, x, 77]);
    }
    line(_white, 2.5, [30, 80, 70, 80]);
  }

  void gnome() {
    sparkle(72, 28, 5);
    dot(_gold, 28, 37, 11);
    box(0x304875, 20, 68, 60, 28, 13, 3);
    shape(
      Path()
        ..moveTo(27, 44)
        ..lineTo(74, 44)
        ..quadraticBezierTo(76, 69, 44, 84)
        ..quadraticBezierTo(23, 70, 27, 44)
        ..close(),
      _white,
      3,
    );
    dot(0xffb36e, 50, 46, 19, 2.5);
    for (final x in [42.0, 58.0]) {
      dot(_ink, x, 48, 2.6);
    }
    poly(_white, [
      29,
      57,
      42,
      53,
      50,
      57,
      58,
      53,
      70,
      57,
      60,
      66,
      50,
      62,
      40,
      66,
    ], 2);
    dot(0xff9857, 50, 54, 6.5, 2);
    shape(
      Path()
        ..moveTo(25, 42)
        ..quadraticBezierTo(31, 13, 67, 17)
        ..lineTo(57, 25)
        ..lineTo(74, 42)
        ..close(),
      _cherry,
      3,
    );
    box(0xff5030, 22, 37, 55, 8, 4, 2.3);
    line(_white, 2.5, [37, 31, 43, 26]);
  }

  void vine() {
    rays(50, 48);
    sparkle(77, 42, 5);
    line(_ink, 4, [47, 48, 53, 25, 61, 18]);
    poly(0x00b45e, [49, 40, 32, 39, 19, 24, 39, 23, 49, 34], 2.6);
    poly(0x73ea65, [52, 39, 59, 29, 78, 24, 71, 38, 60, 42], 2.6);
    for (var i = 3; i >= 0; i--) {
      for (var j = 0; j < 4 - i; j++) {
        final x = 26.0 + i * 8 + j * 16, y = 46.0 + i * 12;
        dot((i + j).isEven ? 0x793acf : 0xb946c0, x, y, 9, 2.3);
        dot(_white, x - 2.5, y - 3, 2);
      }
    }
  }
}
