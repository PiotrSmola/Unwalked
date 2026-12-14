import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../domain/graph.dart';
import '../domain/city.dart';

const pine = Color(0xff075748);
const sun = Color(0xffffb344);

extension Design on BuildContext {
  Strings get t => Strings.of(this)!;
  bool get dark => Theme.of(this).brightness == Brightness.dark;
  Color get ink => dark ? const Color(0xfff2f2f3) : const Color(0xff122f29);
  Color get green => dark ? const Color(0xff88bfa9) : pine;
  Color get mute => dark ? const Color(0xffafb1b6) : const Color(0xff536c64);
  Color get line => dark ? const Color(0xff343537) : const Color(0xffdbe5e0);
  Color get card => dark ? const Color(0xff18191b) : Colors.white;
  Color get tint => dark ? const Color(0xff222f2b) : const Color(0xffe6f4eb);
  Color get warm => dark ? const Color(0xffe9ad72) : const Color(0xffa34a08);
  bool get large => MediaQuery.textScalerOf(this).scale(14) > 18;
  String name(Area graph) => graph.isDemo
      ? t.training
      : '${City.forKey(graph.key)?.title ?? graph.key} · ${t.centre}';
  String numFmt(num n, [int decimals = 1]) => NumberFormat.decimalPatternDigits(
    locale: t.localeName,
    decimalDigits: decimals,
  ).format(n);
  String distance(int mm, {bool km = false}) => km || mm >= 1000000
      ? '${numFmt(mm / 1000000)} km'
      : '${numFmt(mm / 1000, 0)} m';
  String percent(int mm, Graph g) =>
      '${numFmt(100 * mm / g.total, mm > 0 && mm * 100 < g.total ? 2 : 1)}%';
  String stamp(DateTime date) =>
      DateFormat('d MMM yyyy · HH:mm', t.localeName).format(date);
}

String durationText(int millis) {
  final d = Duration(milliseconds: millis);
  String two(int i) => i.toString().padLeft(2, '0');
  return [
    if (d.inHours > 0) two(d.inHours),
    two(d.inMinutes % 60),
    two(d.inSeconds % 60),
  ].join(':');
}

TextStyle type(
  double size, {
  Color? color,
  FontWeight weight = FontWeight.w700,
}) => TextStyle(
  fontSize: size,
  fontWeight: weight,
  letterSpacing: size >= 20 ? -0.7 : 0,
  height: 1.28,
  color: color,
);

ThemeData theme(Brightness mode) {
  final dark = mode == Brightness.dark;
  final green = dark ? const Color(0xff88bfa9) : pine;
  final background = dark ? const Color(0xff0b0c0d) : const Color(0xfff8faf7);
  final scheme = ColorScheme.fromSeed(seedColor: pine, brightness: mode)
      .copyWith(
        primary: green,
        secondaryContainer: dark ? const Color(0xff303634) : null,
        onSecondaryContainer: dark ? const Color(0xffeeeeee) : null,
        surfaceContainer: dark ? const Color(0xff17181a) : null,
        surfaceContainerLow: dark ? const Color(0xff131416) : null,
        surfaceContainerHigh: dark ? const Color(0xff202123) : null,
        surfaceContainerHighest: dark ? const Color(0xff2e2f32) : null,
        onSurfaceVariant: dark ? const Color(0xffbfc1c5) : null,
        outline: dark ? const Color(0xff75787a) : null,
        surfaceTint: dark ? Colors.transparent : null,
        surface: background,
        onSurface: dark ? const Color(0xfff2f2f3) : const Color(0xff122f29),
        onPrimary: dark ? const Color(0xff0b0c0d) : Colors.white,
      );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
  return ThemeData(
    colorScheme: scheme,
    brightness: mode,
    fontFamily: 'Manrope',
    scaffoldBackgroundColor: background,
    splashFactory: InkRipple.splashFactory,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 54),
        shape: shape,
        textStyle: type(16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 50),
        shape: shape,
        textStyle: type(15),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(textStyle: type(14)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: background,
      showDragHandle: true,
    ),
    dividerTheme: DividerThemeData(
      color: dark ? const Color(0xff343537) : const Color(0xffdbe5e0),
    ),
  );
}

class Brand extends StatelessWidget {
  const Brand({super.key});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      CustomPaint(
        size: const Size.square(32),
        painter: _Mark(context.green, Theme.of(context).colorScheme.surface),
      ),
      const SizedBox(width: 8),
      Text(
        'Unwalked',
        style: type(23, weight: FontWeight.w800, color: context.ink),
      ),
    ],
  );
}

class _Mark extends CustomPainter {
  const _Mark(this.color, this.background);
  final Color color, background;
  @override
  void paint(Canvas canvas, Size size) {
    final sole = Path()
      ..moveTo(7.5, 17)
      ..cubicTo(9, 9, 15, 1, 22, 1)
      ..cubicTo(28, 1, 31, 5, 29.5, 10)
      ..cubicTo(28, 15, 22, 17, 20, 22)
      ..close()
      ..moveTo(6.3, 19.5)
      ..lineTo(18.9, 24.6)
      ..lineTo(17.2, 28.1)
      ..cubicTo(14.5, 34.4, 1.2, 30, 4.2, 23.5)
      ..close();
    canvas.drawPath(sole, Paint()..color = color);
    final trail = Path()
      ..moveTo(11.5, 19)
      ..lineTo(14.2, 12.6)
      ..lineTo(20, 14.4)
      ..lineTo(22.5, 8);
    canvas.drawPath(
      trail,
      Paint()
        ..color = background
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 2.3,
    );
    canvas.drawCircle(const Offset(22.5, 8), 4.3, Paint()..color = background);
    canvas.drawCircle(
      const Offset(22.5, 8),
      2.85,
      Paint()..color = const Color(0xfffca344),
    );
  }

  @override
  bool shouldRepaint(_Mark old) =>
      color != old.color || background != old.background;
}

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = 16});
  final Widget child;
  final double padding;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      color: context.card,
      border: Border.all(color: context.line),
    ),
    child: child,
  );
}

Widget bar(BuildContext context, double value, {double height = 8}) =>
    ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(
        value: value.clamp(0, 1),
        minHeight: height,
        backgroundColor: context.line,
        color: context.green,
      ),
    );

Future<bool> confirm(
  BuildContext context,
  String title,
  String body, {
  String? action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        scrollable: true,
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(c.t.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(action ?? c.t.confirm),
          ),
        ],
      ),
    ) ??
    false;

Widget gap([double n = 16]) => SizedBox(height: n);
Widget spread(List<Widget> children) => Wrap(
  alignment: WrapAlignment.spaceBetween,
  crossAxisAlignment: WrapCrossAlignment.center,
  spacing: 8,
  runSpacing: 6,
  children: children,
);

class Stat extends StatelessWidget {
  const Stat(this.label, this.value, {super.key, this.color});
  final String label, value;
  final Color? color;
  @override
  Widget build(BuildContext c) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: type(13, color: c.mute, weight: FontWeight.w600),
      ),
      gap(3),
      Text(
        value,
        style: type(22, color: color ?? c.ink, weight: FontWeight.w800),
      ),
    ],
  );
}

Future<T?> sheet<T>(BuildContext context, List<Widget> children) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            20 + MediaQuery.viewInsetsOf(c).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: children,
          ),
        ),
      ),
    );
