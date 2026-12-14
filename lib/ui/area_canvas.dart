import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../domain/graph.dart';
import 'style.dart';

const track = Color(0xff08775b);
const unseen = Color(0xffd7894f);
const visited = Color(0xff597981);

const heatLevels = [1, 2, 4, 8, 16];
const heatColors = [
  Color(0xff3e87d5),
  Color(0xff05b9ad),
  Color(0xffefb326),
  Color(0xffff7438),
  Color(0xffe5366c),
];

class AreaCanvas extends StatefulWidget {
  const AreaCanvas({
    super.key,
    required this.graph,
    required this.known,
    required this.route,
    this.start,
    this.position,
    this.onTap,
    this.moveStart,
    this.onSources,
    this.closed = const {},
    this.heat,
    this.destination,
    this.height = 290,
  });
  final Graph graph;
  final Set<String> known, closed;
  final List<String> route;
  final String? start, destination;
  final Map<String, int>? heat;
  final XY? position;
  final double height;
  final ValueChanged<Edge>? onTap;
  final ValueChanged<String>? moveStart;
  final VoidCallback? onSources;

  @override
  State<AreaCanvas> createState() => _AreaCanvasState();
}

class _AreaCanvasState extends State<AreaCanvas> {
  final camera = TransformationController();
  @override
  void dispose() {
    camera.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(AreaCanvas old) {
    super.didUpdateWidget(old);
    if (old.graph != widget.graph ||
        old.start != widget.start ||
        old.route != widget.route) {
      camera.value = Matrix4.identity();
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.graph;
    return SizedBox(
      height: widget.height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: LayoutBuilder(
          builder: (c, box) {
            final size = box.biggest;
            final frame = _Frame(widget, size);
            XY point(Offset p) => frame.toPoint(camera.toScene(p));
            void pick(TapUpDetails event) {
              final p = point(event.localPosition);
              Edge? closest;
              var limit = 19 / (frame.k * camera.value.getMaxScaleOnAxis());
              for (final e in g.edges.values) {
                if (p.distanceTo(e.points.first) > limit + e.metres) continue;
                final d = e.snap(p).distance;
                if (d < limit) {
                  closest = e;
                  limit = d;
                }
              }
              if (closest != null) widget.onTap?.call(closest);
            }

            void zoom(double factor) {
              final centre = size.center(Offset.zero),
                  at = camera.toScene(centre);
              final k = (camera.value.getMaxScaleOnAxis() * factor).clamp(
                0.65,
                32.0,
              );
              camera.value = Matrix4.identity()
                ..translateByDouble(
                  centre.dx - at.dx * k,
                  centre.dy - at.dy * k,
                  0,
                  1,
                )
                ..scaleByDouble(k, k, 1, 1);
            }

            Widget control(String label, IconData icon, VoidCallback action) =>
                IconButton(
                  tooltip: label,
                  iconSize: 20,
                  color: c.ink,
                  onPressed: action,
                  icon: Icon(icon),
                );
            return Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: CustomPaint(
                    painter: _MapPainter(
                      widget,
                      camera,
                      frame,
                      c.dark,
                      c.t.startPoint,
                    ),
                  ),
                ),
                Semantics(
                  label: c.name(g),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: widget.onTap == null ? null : pick,
                    onLongPressStart: widget.moveStart == null
                        ? null
                        : (d) => widget.moveStart!(
                            g.nearest(point(d.localPosition)),
                          ),
                    child: InteractiveViewer(
                      transformationController: camera,
                      minScale: 0.65,
                      maxScale: 32,
                      boundaryMargin: const EdgeInsets.all(double.infinity),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Material(
                    elevation: 2,
                    shadowColor: Colors.black26,
                    color: c.card,
                    borderRadius: BorderRadius.circular(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        control(c.t.zoomIn, Icons.add, () => zoom(1.6)),
                        control(c.t.zoomOut, Icons.remove, () => zoom(1 / 1.6)),
                        if (widget.height > 195)
                          control(
                            c.t.reset,
                            Icons.center_focus_strong_rounded,
                            () => camera.value = Matrix4.identity(),
                          ),
                      ],
                    ),
                  ),
                ),
                if (!g.isDemo)
                  Positioned(
                    left: 0,
                    bottom: 0,
                    right: 0,
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Material(
                        color: c.card.withValues(alpha: 0.94),
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(12),
                        ),
                        child: InkWell(
                          onTap: widget.onSources,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(13, 5, 10, 5),
                            child: Text(
                              '© OpenStreetMap contributors',
                              style: type(11, color: c.green),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Frame {
  _Frame(AreaCanvas map, Size size) {
    final g = map.graph;
    final route = g.isDemo || map.route.isEmpty
        ? g.nodes.values
        : map.route.expand((id) => g.edges[id]!.points);
    // Keep an on-map GPS fix in view even after leaving the planned loop.
    final points = map.position == null
        ? route
        : route.followedBy([map.position!]);
    final xs = points.map((p) => p.x), ys = points.map((p) => p.y);
    final left = xs.reduce(math.min),
        top = ys.reduce(math.min),
        right = xs.reduce(math.max),
        bottom = ys.reduce(math.max);
    k = math.min(
      (size.width - 98) / math.max(100, right - left),
      (size.height - 88) / math.max(100, bottom - top),
    );
    offset = Offset(
      (size.width - 42 - (right + left) * k) / 2,
      (size.height -
              (g.isDemo ? (size.height < 235 ? 8 : 0) : 18) -
              (bottom + top) * k) /
          2,
    );
  }
  late final Offset offset;
  late final double k;
  Offset toScreen(XY p) => Offset(p.x * k, p.y * k) + offset;
  XY toPoint(Offset p) => XY((p.dx - offset.dx) / k, (p.dy - offset.dy) / k);
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.map, this.camera, this.frame, this.dark, this.label)
    : super(repaint: camera);
  final AreaCanvas map;
  final TransformationController camera;
  final _Frame frame;
  final bool dark;
  final String label;
  late Canvas canvas;
  late Size size;
  late double scale;
  late Offset offset;
  Offset xy(XY p) => offset + Offset(p.x * scale, p.y * scale);
  Offset pos(double x, double y) => xy(XY(x, y));
  Color tone(int day, int night) => Color(dark ? night : day);
  void line(Path path, Color color, double width) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, paint);
  }

  void caption(
    String text,
    Offset at,
    double font,
    Color color, {
    bool pill = false,
    bool street = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: type(
          font,
          color: color,
          weight: FontWeight.w800,
        ).copyWith(fontFamily: 'Manrope'),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 175);
    if (street) {
      final bounds = Rect.fromCenter(
        center: at,
        width: tp.width + 8,
        height: tp.height + 3,
      );
      if (bounds.left < 7 ||
          bounds.right > size.width - 7 ||
          bounds.top < 6 ||
          bounds.bottom > size.height - 44 ||
          (bounds.right > size.width - 63 && bounds.top < 165) ||
          tp.height > 19) {
        tp.dispose();
        return;
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(bounds, const Radius.circular(4)),
        Paint()..color = tone(0xeafffef9, 0xe5223331),
      );
    }
    if (pill) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: at,
            width: tp.width + 14,
            height: tp.height + 6,
          ),
          const Radius.circular(9),
        ),
        Paint()..color = pine,
      );
    }
    tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
    tp.dispose();
  }

  @override
  void paint(Canvas canvas, Size size) {
    this.canvas = canvas;
    this.size = size;
    final matrix = camera.value, zoom = matrix.getMaxScaleOnAxis();
    offset = MatrixUtils.transformPoint(matrix, frame.offset);
    scale = frame.k * zoom;
    final g = map.graph, demo = g.isDemo;
    canvas.drawColor(tone(0xffedece2, 0xff212226), BlendMode.src);
    if (demo) {
      _town();
    } else {
      _city();
    }
    final visible = (Offset.zero & size).inflate(18);
    final routes = map.route.toSet();
    final route = Path(),
        old = Path(),
        fresh = Path(),
        closed = Path(),
        base = Path();
    final names = <Offset, String>{};
    final heat = map.heat;
    final bands = [
      if (heat != null)
        for (final _ in heatLevels) Path(),
    ];
    for (final e in g.edges.values) {
      final p = xy(e.points.first);
      if (!visible.inflate(e.metres * scale).contains(p)) continue;
      final pts = e.points.map(xy).toList();
      final known = map.known.contains(e.id);
      base.addPolygon(pts, false);
      if (heat != null) {
        final count = heat[e.id] ?? 0;
        if (count > 0) {
          bands[heatLevels.lastIndexWhere((v) => v <= count)].addPolygon(
            pts,
            false,
          );
        }
      } else if (map.closed.contains(e.id)) {
        closed.addPolygon(pts, false);
      } else if (routes.contains(e.id)) {
        route.addPolygon(pts, false);
      } else {
        (known ? old : fresh).addPolygon(pts, false);
      }
      if (!demo &&
          e.name.isNotEmpty &&
          e.name.length < 22 &&
          p.dx > 50 &&
          p.dx < size.width - 55 &&
          p.dy > 35 &&
          p.dy < size.height - 30 &&
          !(p.dx > size.width - 100 && p.dy < 175) &&
          names.length < 6 &&
          !names.containsValue(e.name) &&
          names.keys.every((q) => (q - p).distance > 97)) {
        names[p] = e.name;
      }
    }
    final paper = tone(0xfffffef9, 0xff141518);
    final w = demo ? 3.2 : (scale * 1.8).clamp(1.35, 3.3);
    line(
      base,
      heat == null ? paper : tone(0xffc7c9c4, 0xff40434b),
      demo ? 13 : w + 2.0,
    );
    for (final (i, band) in bands.indexed) {
      line(band, heatColors[i], (demo ? 5 : w + 1) + i * 0.9);
    }
    line(
      fresh,
      demo ? tone(unseen.toARGB32(), 0xffd79f6a) : tone(0xffdfae80, 0xff998470),
      demo ? 2.5 : w,
    );
    line(old, tone(visited.toARGB32(), 0xff889cae), w + 0.8);
    line(closed, const Color(0xffb84b54), w + 1);
    line(route, paper, demo ? 12 : 9);
    line(route, tone(track.toARGB32(), 0xff72b69e), demo ? 7 : 5);
    for (final entry in names.entries) {
      caption(
        entry.value,
        entry.key - const Offset(0, 15),
        10,
        tone(0xff263832, 0xfff0f8f6),
        street: true,
      );
    }
    if (map.start != null) {
      final centre = xy(g.nodes[map.start]!);
      if (map.route.isNotEmpty) {
        var node = map.start!;
        double distance = 0;
        for (final id in map.route) {
          final e = g.edges[id]!;
          if (e.a != node && e.b != node) break;
          final a = xy(g.nodes[node]!);
          node = e.other(node);
          final b = xy(g.nodes[node]!);
          distance += (b - a).distance;
          if (distance > 38 &&
              (b - a).distance > 8 &&
              ((a + b) / 2 - centre).distance > 25) {
            distance = 0;
            canvas.save();
            canvas.translate((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
            canvas.rotate((b - a).direction);
            line(
              Path()
                ..moveTo(-3, -4)
                ..lineTo(2, 0)
                ..lineTo(-3, 4),
              pine,
              5,
            );
            line(
              Path()
                ..moveTo(-3, -4)
                ..lineTo(2, 0)
                ..lineTo(-3, 4),
              Colors.white,
              2,
            );
            canvas.restore();
            break;
          }
        }
      }
      canvas.drawCircle(centre, 13, Paint()..color = Colors.white);
      canvas.drawCircle(centre, 10.5, Paint()..color = pine);
      canvas.drawCircle(centre, 6, Paint()..color = sun);
      if (demo) {
        caption(
          label,
          centre + const Offset(0, 25),
          11,
          Colors.white,
          pill: true,
        );
      }
    }
    if (map.destination != null) {
      final at = xy(g.nodes[map.destination]!);
      canvas.drawCircle(at, 11, Paint()..color = Colors.white);
      canvas.drawCircle(at, 8, Paint()..color = pine);
      canvas.drawCircle(at, 4.5, Paint()..color = sun);
    }
    if (map.position != null) {
      final at = xy(map.position!);
      canvas.drawCircle(at, 17, Paint()..color = const Color(0x443782ef));
      canvas.drawCircle(at, 9, Paint()..color = Colors.white);
      canvas.drawCircle(at, 6, Paint()..color = const Color(0xff1673d4));
    }
    final unit = [
      1,
      2,
      5,
      10,
      20,
      50,
      100,
      200,
      500,
      1000,
    ].lastWhere((n) => n * scale < 62, orElse: () => 1);
    final x = demo ? 18.0 : size.width - 18 - unit * scale,
        y = size.height - (demo ? 15 : 32);
    final bar = Path()
      ..moveTo(x, y - 4)
      ..lineTo(x, y)
      ..lineTo(x + unit * scale, y)
      ..relativeLineTo(0, -4);
    line(bar, paper, 4);
    line(bar, tone(0xff425851, 0xffebfbf4), 1.5);
    caption(
      '$unit m',
      Offset(x + unit * scale / 2, y - 12),
      10,
      tone(0xff243f37, 0xffe6f4eb),
    );
  }

  void _city() {
    final view = (Offset.zero & size).inflate(20);
    for (final layer in map.graph.layers) {
      if (layer.points.isEmpty || (layer.kind == 'building' && scale < 0.24)) {
        continue;
      }
      final pts = layer.points.map(xy).toList();
      final p = Path()..addPolygon(pts, false);
      if (!p.getBounds().overlaps(view)) continue;
      switch (layer.kind) {
        case 'road':
          line(p, tone(0xfffdfdf8, 0xff333438), (scale * 6).clamp(2, 24));
        case 'river':
          line(p, tone(0xffadd9e2, 0xff25394b), math.max(4, scale * 38));
        default:
          canvas.drawPath(
            p,
            Paint()
              ..color = switch (layer.kind) {
                'park' => tone(0xffc7dfb3, 0xff283b30),
                'water' => tone(0xffadd9e2, 0xff25394b),
                _ => tone(0xffdad6cb, 0xff323337),
              },
          );
      }
    }
  }

  void _town() {
    final building = tone(0xffd7d6c9, 0xff333438),
        road = tone(0xfffffef8, 0xff151619);
    final grass = tone(0xffc4dfae, 0xff294038);
    void block(
      double x,
      double y,
      double w,
      double h,
      Color color, [
      double round = 5,
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(pos(x, y).dx, pos(x, y).dy, w * scale, h * scale),
          Radius.circular(round * scale),
        ),
        Paint()..color = color,
      );
    }

    for (int i = -2; i < 7; i++) {
      for (int j = -2; j < 4; j++) {
        final x = i * 200.0, y = j * 200.0;
        final park =
            (i == 1 && j == 0) ||
            (i == 3 && j == 1) ||
            (i == -1 && j == 0) ||
            (i == 0 && j == 2);
        if (park) {
          block(x + 12, y + 12, 176, 176, grass, 17);
          line(
            Path()
              ..moveTo(pos(x + 12, y + 55).dx, pos(x + 12, y + 55).dy)
              ..quadraticBezierTo(
                pos(x + 105, y + 85).dx,
                pos(x + 105, y + 85).dy,
                pos(x + 155, y + 180).dx,
                pos(x + 155, y + 180).dy,
              ),
            road,
            5 * scale,
          );
          for (final (u, v) in [
            (50, 42),
            (79, 49),
            (137, 67),
            (145, 96),
            (60, 134),
            (88, 143),
            (49, 160),
          ]) {
            canvas.drawCircle(
              pos(x + u, y + v),
              12 * scale,
              Paint()..color = tone(0xff91bd84, 0xff385347),
            );
          }
        } else {
          block(x + 24, y + 24, 62, 38, building);
          block(x + 24, y + 62, 28, 30, building);
          block(x + 123, y + 24, 52, 68, building);
          block(x + 24, y + 123, 78, 52, building);
          block(x + 119, y + 119, 56, 28, building);
          block(x + 119, y + 152, 56, 23, building);
          block(x + 56, y + 68, 30, 24, grass);
          line(
            Path()..addPolygon([
              pos(x + 12, y + 107),
              pos(x + 185, y + 107),
            ], false),
            road,
            8 * scale,
          );
          line(
            Path()..addPolygon([
              pos(x + 105, y + 12),
              pos(x + 105, y + 107),
            ], false),
            road,
            8 * scale,
          );
        }
        line(
          Path()..addPolygon([pos(x, y), pos(x + 200, y)], false),
          road,
          28 * scale,
        );
        line(
          Path()..addPolygon([pos(x, y), pos(x, y + 200)], false),
          road,
          28 * scale,
        );
      }
    }
    final river = Path()
      ..addPolygon([
        for (int y = -500; y < 950; y += 8)
          pos(935 + 55 * math.sin(y / 90), y.toDouble()),
      ], false);
    line(river, grass, 145 * scale);
    line(river, tone(0xffa9d8e6, 0xff223646), 95 * scale);
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      dark != old.dark ||
      label != old.label ||
      camera != old.camera ||
      map.graph != old.map.graph ||
      map.start != old.map.start ||
      map.position != old.map.position ||
      map.known != old.map.known ||
      map.route != old.map.route ||
      map.heat != old.map.heat ||
      map.destination != old.map.destination ||
      map.closed != old.map.closed;
}
