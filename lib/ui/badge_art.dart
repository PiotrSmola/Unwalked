import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../domain/achievements.dart';

part 'badge_motifs.dart';

/// Vector artwork uses the same 100-unit canvas for the gallery and tiny pins.
class TrailBadge extends StatelessWidget {
  const TrailBadge(
    this.badge, {
    super.key,
    required this.size,
    this.locked = false,
  });
  final Achievement badge;
  final double size;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final art = CustomPaint(size: Size.square(size), painter: _Enamel(badge));
    return RepaintBoundary(
      child: locked
          ? ColorFiltered(
              colorFilter: const ColorFilter.matrix([
                0.44,
                0.32,
                0.04,
                0,
                27,
                0.12,
                0.64,
                0.04,
                0,
                27,
                0.12,
                0.32,
                0.36,
                0,
                31,
                0,
                0,
                0,
                0.88,
                0,
              ]),
              child: art,
            )
          : art,
    );
  }
}

const _ink = 0x142738, _ivory = 0xfff4d5, _amber = 0xffb534;
const _cherry = 0xec5542, _gold = 0xffdc76, _ice = 0xc3eeec;
const _mint = 0x62d6ac, _teal = 0x157873, _navy = 0x243f59;

enum _Frame { round, shield, hex, arch }

class _Enamel extends CustomPainter {
  const _Enamel(this.badge);
  final Achievement badge;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    final s = _Studio(canvas);
    switch (badge) {
      case Achievement.firstWalk:
        s.seal(_Frame.round, _mint, 0x136060, 0x83dec1, s.boot);
      case Achievement.newTrail:
        s.seal(_Frame.hex, _gold, 0x14798a, 0xc3efe3, s.signs);
      case Achievement.kilometre:
        s.seal(_Frame.shield, 0xffab5d, 0xe94e3d, 0xffd877, s.summit);
      case Achievement.steadyPace:
        s.seal(_Frame.round, 0x9bdffc, 0x374b95, 0x6abdd3, s.timer);
      case Achievement.earlyBird:
        s.seal(_Frame.arch, 0xffbe55, 0xea6554, 0xffd37d, s.sunrise);
      case Achievement.nightOwl:
        s.seal(_Frame.hex, 0xc0adff, 0x232551, 0x7465ad, s.owl);
      case Achievement.weekend:
        s.seal(_Frame.round, 0xff9f61, 0x194765, 0x527c95, s.camp);
      case Achievement.weekdays:
        s.seal(_Frame.shield, _mint, 0x137369, 0x70cda1, s.calendar);
      case Achievement.fiveWalks:
        s.seal(_Frame.arch, 0xf0cd75, 0x276d85, 0x9bdac6, s.pack);
      case Achievement.twentyWalks:
        s.seal(_Frame.hex, 0xf1a371, 0x3b5285, 0xffb699, s.lodge);
      case Achievement.tenKm:
        s.seal(_Frame.round, _gold, 0x16496a, 0x269da2, s.compass);
      case Achievement.twentyFiveKm:
        s.seal(_Frame.arch, 0x8ddcec, 0x2d71a4, 0xffd991, s.bridge);
      case Achievement.hundredKm:
        s.seal(_Frame.shield, _gold, 0x692843, 0xd2494d, s.century);
      case Achievement.fiveHours:
        s.seal(_Frame.hex, 0xffb991, 0x473074, 0xbd658c, s.hourglass);
      case Achievement.fourWeeks:
        s.seal(_Frame.arch, _mint, 0x4caace, 0xfbefb2, s.balloon);
      case Achievement.tenDays:
        s.seal(_Frame.round, 0xff8990, 0xb93c63, 0xffaf7b, s.camera);
      case Achievement.quarter:
        s.seal(_Frame.hex, 0xfaa16a, 0x113c56, 0x47b7aa, s.map);
      case Achievement.half:
        s.seal(_Frame.shield, 0xbddaf9, 0x245590, 0x93d9ed, s.binoculars);
      case Achievement.threeQuarters:
        s.seal(_Frame.arch, _gold, 0x61579d, 0xff9675, s.lighthouse);
      case Achievement.wholeMap:
        s.seal(_Frame.round, _gold, 0x183154, 0x305b83, s.earth);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Enamel old) => old.badge != badge;
}

class _Studio {
  _Studio(this.canvas);
  final Canvas canvas;
  Color color(int rgb) => Color(0xff000000 | rgb);

  void shape(Path path, int fill, [double stroke = 0]) {
    canvas.drawPath(path, Paint()..color = color(fill));
    if (stroke > 0) outline(path, _ink, stroke);
  }

  void outline(Path path, int tint, double width) {
    canvas.drawPath(
      path,
      Paint()
        ..color = color(tint)
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  Path path(List<double> xy) {
    final p = Path()..moveTo(xy[0], xy[1]);
    for (var i = 2; i < xy.length; i += 2) {
      p.lineTo(xy[i], xy[i + 1]);
    }
    return p;
  }

  void poly(int tint, List<double> xy, [double stroke = 0]) =>
      shape(path(xy)..close(), tint, stroke);
  void line(int tint, double width, List<double> xy) =>
      outline(path(xy), tint, width);
  void dot(int tint, double x, double y, double r, [double stroke = 0]) =>
      shape(
        Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r)),
        tint,
        stroke,
      );
  void box(
    int tint,
    double x,
    double y,
    double w,
    double h, [
    double radius = 0,
    double stroke = 0,
  ]) => shape(
    Path()..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, h),
        Radius.circular(radius),
      ),
    ),
    tint,
    stroke,
  );

  void sparkle(double x, double y, double r, [int tint = _ivory]) {
    canvas.save();
    canvas.translate(x, y);
    canvas.scale(r / 5);
    poly(tint, [
      0,
      -6,
      1.4,
      -1.5,
      5,
      0,
      1.4,
      1.5,
      0,
      6,
      -1.4,
      1.5,
      -5,
      0,
      -1.4,
      -1.5,
    ]);
    canvas.restore();
  }

  void seal(_Frame kind, int rim, int sky, int horizon, VoidCallback motif) {
    const bounds = Rect.fromLTWH(3, 3, 94, 94);
    final frame = switch (kind) {
      _Frame.round => Path()..addOval(bounds),
      _Frame.hex =>
        Path()
          ..moveTo(45, 5)
          ..quadraticBezierTo(50, 2, 55, 5)
          ..lineTo(88, 23)
          ..quadraticBezierTo(93, 26, 93, 32)
          ..lineTo(93, 68)
          ..quadraticBezierTo(93, 74, 88, 77)
          ..lineTo(55, 95)
          ..quadraticBezierTo(50, 98, 45, 95)
          ..lineTo(12, 77)
          ..quadraticBezierTo(7, 74, 7, 68)
          ..lineTo(7, 32)
          ..quadraticBezierTo(7, 26, 12, 23)
          ..close(),
      _Frame.shield =>
        Path()
          ..moveTo(50, 4)
          ..quadraticBezierTo(70, 13, 91, 14)
          ..lineTo(91, 46)
          ..quadraticBezierTo(91, 79, 50, 96)
          ..quadraticBezierTo(9, 79, 9, 46)
          ..lineTo(9, 14)
          ..quadraticBezierTo(30, 13, 50, 4)
          ..close(),
      _Frame.arch =>
        Path()
          ..moveTo(8, 78)
          ..lineTo(8, 45)
          ..cubicTo(8, -10, 92, -10, 92, 45)
          ..lineTo(92, 78)
          ..quadraticBezierTo(92, 83, 86, 85)
          ..lineTo(54, 95)
          ..quadraticBezierTo(50, 96, 46, 95)
          ..lineTo(14, 85)
          ..quadraticBezierTo(8, 83, 8, 78)
          ..close(),
    };
    canvas.drawPath(
      frame,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color(_ivory),
            color(rim),
            color(_ivory),
            color(rim),
            Color.lerp(color(rim), color(_ink), 0.38)!,
          ],
          stops: const [0, 0.28, 0.48, 0.68, 1],
        ).createShader(bounds),
    );
    outline(frame, _ink, 3.2);
    canvas.save();
    canvas.translate(50, 50);
    canvas.scale(0.86);
    canvas.translate(-50, -50);
    canvas.save();
    canvas.clipPath(frame);
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color(sky), color(horizon)],
          stops: const [0, 0.78],
        ).createShader(bounds),
    );
    motif();
    canvas.restore();
    outline(frame, _ink, 2.4);
    canvas.restore();
  }

  void fir(double x, double y, double h, [int tint = _ink]) {
    canvas.save();
    canvas.translate(x, y);
    canvas.scale(h / 36);
    poly(tint, [
      0,
      -36,
      8,
      -20,
      4,
      -21,
      11,
      -11,
      6,
      -12,
      13,
      -3,
      -13,
      -3,
      -6,
      -12,
      -11,
      -11,
      -4,
      -21,
      -8,
      -20,
    ]);
    box(tint, -2, -5, 4, 6);
    canvas.restore();
  }

  void forest([int far = _teal, int near = _ink]) {
    poly(far, [
      0,
      38,
      21,
      54,
      46,
      63,
      75,
      47,
      83,
      49,
      100,
      35,
      100,
      100,
      0,
      100,
    ]);
    poly(near, [0, 57, 38, 72, 65, 68, 100, 57, 100, 100, 0, 100]);
    fir(17, 68, 30, near);
    fir(83, 68, 24, near);
    fir(75, 70, 19, near);
  }

  void rays(double x, double y) {
    canvas.save();
    canvas.translate(x, y);
    for (int i = 0; i < 16; i++) {
      canvas.drawPath(
        path([0, 0, -7, -75, 7, -75])..close(),
        Paint()..color = const Color(0x20fff8d8),
      );
      canvas.rotate(math.pi / 8);
    }
    canvas.restore();
  }
}
