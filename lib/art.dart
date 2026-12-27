import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'games.dart';

part 'game_art.dart';
part 'orbit.dart';

const ink = Color(0xff171a21),
    graphite = Color(0xff343a44),
    soft = Color(0xff58616f),
    steel = Color(0xff8b94a1),
    line = Color(0xffc7cdd5),
    silver = Color(0xffdce1e8),
    mist = Color(0xffeef1f5),
    paper = Color(0xfffafbfc),
    panel = Colors.white,
    warning = Color(0xff99394a);

const heading = TextStyle(
  fontFamily: "Roboto",
  fontSize: 21,
  fontWeight: FontWeight.w700,
  letterSpacing: -.6,
);
const label = TextStyle(
  fontFamily: "Roboto",
  fontSize: 12,
  fontWeight: FontWeight.w600,
  letterSpacing: 1.15,
  color: soft,
);
const lift = [
  BoxShadow(color: Color(0x0f263244), offset: Offset(0, 5), blurRadius: 12),
  BoxShadow(color: Color(0x0c263244), offset: Offset(0, 1), blurRadius: 2),
];

const controlCorner = Radius.circular(6);
const controlRadius = BorderRadius.all(controlCorner);
const controlShape = RoundedRectangleBorder(borderRadius: controlRadius);

ThemeData logiqTheme(bool feedback) {
  const field = OutlineInputBorder(
    borderRadius: controlRadius,
    borderSide: BorderSide(color: line),
  );
  return ThemeData(
    scaffoldBackgroundColor: mist,
    colorScheme: ColorScheme.fromSeed(
      seedColor: graphite,
      dynamicSchemeVariant: DynamicSchemeVariant.monochrome,
      surface: mist,
      onSurface: ink,
      onSurfaceVariant: soft,
      primary: ink,
      onPrimary: panel,
      secondary: graphite,
      secondaryContainer: silver,
      onSecondaryContainer: ink,
      outline: steel,
      outlineVariant: line,
      error: warning,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: mist,
      foregroundColor: ink,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 18,
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        shape: controlShape,
        minimumSize: const Size.square(48),
        enableFeedback: feedback,
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: paper,
      modalBackgroundColor: paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      dragHandleColor: line,
      dragHandleSize: Size(42, 4),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: paper,
      titleTextStyle: TextStyle(
        fontFamily: "Roboto",
        fontSize: 21,
        fontWeight: FontWeight.bold,
        color: ink,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: controlShape,
        enableFeedback: feedback,
        minimumSize: const Size.square(48),
        textStyle: const TextStyle(
          fontFamily: "Roboto",
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        enableFeedback: feedback,
        minimumSize: const Size(48, 50),
        side: const BorderSide(color: line),
        backgroundColor: paper,
        shape: controlShape,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        enableFeedback: feedback,
        minimumSize: const Size(48, 50),
        shape: controlShape,
        textStyle: const TextStyle(
          fontFamily: "Roboto",
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    listTileTheme: ListTileThemeData(
      enableFeedback: feedback,
      textColor: ink,
      iconColor: soft,
      subtitleTextStyle: const TextStyle(
        fontFamily: "Roboto",
        color: soft,
        fontSize: 13,
        height: 1.4,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      fillColor: panel,
      border: field,
      enabledBorder: field,
      filled: true,
      focusedBorder: field.copyWith(
        borderSide: const BorderSide(width: 1.6, color: ink),
      ),
    ),
    dividerColor: line,
    chipTheme: const ChipThemeData(
      side: BorderSide.none,
      shape: controlShape,
      backgroundColor: silver,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: ink,
      linearTrackColor: silver,
      borderRadius: BorderRadius.all(Radius.circular(8)),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: ink,
      contentTextStyle: TextStyle(fontFamily: "Roboto", color: paper),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

class Box extends StatelessWidget {
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final VoidCallback? tap;
  const Box(
    this.child, {
    this.color = panel,
    this.tap,
    this.padding = const EdgeInsets.all(16),
    super.key,
  });

  BorderRadius get radius =>
      tap == null ? BorderRadius.circular(20) : controlRadius;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(borderRadius: radius, boxShadow: lift),
    child: Material(
      color: color,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        enableFeedback: false,
        onTap: tap,
        child: Padding(padding: padding, child: child),
      ),
    ),
  );
}

class QuestionCard extends StatelessWidget {
  final Widget child;
  const QuestionCard(this.child, {super.key});

  @override
  Widget build(BuildContext context) => Material(
    color: ink,
    borderRadius: BorderRadius.circular(22),
    clipBehavior: Clip.antiAlias,
    child: CustomPaint(
      painter: const _QuestionBackdrop(),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}

class _QuestionBackdrop extends CustomPainter {
  const _QuestionBackdrop();
  @override
  bool shouldRepaint(_QuestionBackdrop old) => false;
  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    canvas.drawRect(
      area,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [graphite, ink, Color(0xff292f39)],
        ).createShader(area),
    );
    final pen = Paint()
      ..color = Colors.white12
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8;
    for (final center in [area.bottomLeft, area.topRight]) {
      for (final r in [36.0, 48.0, 68.0, 96.0]) {
        canvas.drawCircle(center, r, pen);
      }
    }
  }
}

class GameIcon extends StatelessWidget {
  final Game game;
  final double size;
  const GameIcon(this.game, {this.size = 52, super.key});
  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(size: Size.square(size), painter: _GameArt(game)),
  );
}

class LogiqMark extends CustomPainter {
  const LogiqMark();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 132, size.height / 26);
    final pen = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.6
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(3, 3)
        ..lineTo(3, 17)
        ..quadraticBezierTo(3, 23, 10, 23)
        ..lineTo(23, 23),
      pen,
    );
    for (final x in [40.0, 115.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, 13), width: 25, height: 20),
          const Radius.circular(9),
        ),
        pen,
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(84, 3)
        ..lineTo(70, 3)
        ..cubicTo(57, 3, 57, 23, 70, 23)
        ..lineTo(82, 23)
        ..quadraticBezierTo(85, 23, 85, 20)
        ..lineTo(85, 13)
        ..lineTo(74, 13),
      pen,
    );
    canvas.drawLine(const Offset(94, 1), const Offset(94, 25), pen);
    canvas.drawLine(const Offset(117, 15), const Offset(130, 25), pen);
  }

  @override
  bool shouldRepaint(LogiqMark oldDelegate) => false;
}

class SectionTabs extends StatelessWidget {
  final Iterable<String> sections;
  final String selected;
  final ValueChanged<String> onSelect;
  const SectionTabs(this.sections, this.selected, this.onSelect, {super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: line)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: box.maxWidth),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final title in sections)
                Semantics(
                  button: true,
                  selected: title == selected,
                  child: InkWell(
                    onTap: () => onSelect(title),
                    child: Container(
                      alignment: Alignment.center,
                      constraints: const BoxConstraints(
                        minHeight: 48,
                        minWidth: 48,
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: box.maxWidth < 325 ? 5 : 9,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            width: 2.5,
                            color: title == selected ? ink : Colors.transparent,
                          ),
                        ),
                      ),
                      child: Text(
                        title,
                        style: TextStyle(
                          fontWeight: title == selected
                              ? FontWeight.bold
                              : FontWeight.w500,
                          color: title == selected ? ink : soft,
                          fontSize: sections.length > 4 ? 13 : 15,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class Dock extends StatelessWidget {
  final int page;
  final ValueChanged<int> select;
  const Dock(this.page, this.select, {super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Align(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Divider(
              height: 1,
              thickness: 1,
              indent: 16,
              endIndent: 16,
              color: silver,
            ),
            Row(
              children: [
                for (final tab in _Tab.values)
                  Expanded(
                    child: Semantics(
                      label: tab.label,
                      selected: tab.index == page,
                      button: true,
                      child: InkResponse(
                        radius: 26,
                        onTap: () => select(tab.index),
                        child: SizedBox(
                          height: 60,
                          child: Center(
                            child: CustomPaint(
                              size: const Size.square(28),
                              painter: _TabGlyph(tab, tab.index == page),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

enum _Tab {
  home('Beranda'),
  shop('Toko'),
  profile('Profil');

  final String label;
  const _Tab(this.label);
}

class _TabGlyph extends CustomPainter {
  final _Tab tab;
  final bool active;
  const _TabGlyph(this.tab, this.active);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 28);
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.85
      ..color = active ? ink : soft;
    final shape = Path();
    switch (tab) {
      case _Tab.home:
        shape
          ..moveTo(4, 12)
          ..quadraticBezierTo(4, 10.6, 5.3, 9.6)
          ..lineTo(12, 4.3)
          ..quadraticBezierTo(14, 2.7, 16, 4.3)
          ..lineTo(22.7, 9.6)
          ..quadraticBezierTo(24, 10.6, 24, 12)
          ..lineTo(24, 20)
          ..quadraticBezierTo(24, 24, 20, 24)
          ..lineTo(8, 24)
          ..quadraticBezierTo(4, 24, 4, 20)
          ..close();
      case _Tab.shop:
        shape
          ..moveTo(7.5, 8)
          ..lineTo(20.5, 8)
          ..quadraticBezierTo(22.6, 8, 22.8, 10.2)
          ..lineTo(23.8, 20)
          ..quadraticBezierTo(24.2, 24, 20, 24)
          ..lineTo(8, 24)
          ..quadraticBezierTo(3.8, 24, 4.2, 20)
          ..lineTo(5.2, 10.2)
          ..quadraticBezierTo(5.4, 8, 7.5, 8)
          ..close();
        canvas.drawPath(
          Path()
            ..moveTo(10, 8)
            ..cubicTo(10, 1, 18, 1, 18, 8),
          outline,
        );
      case _Tab.profile:
        shape
          ..addOval(Rect.fromCircle(center: const Offset(14, 8.5), radius: 5))
          ..moveTo(4.5, 23.5)
          ..cubicTo(4.5, 14, 23.5, 14, 23.5, 23.5)
          ..close();
    }
    if (active) canvas.drawPath(shape, Paint()..color = ink);
    canvas.drawPath(shape, outline);
    if (tab == _Tab.home) {
      canvas.drawLine(
        const Offset(11, 19),
        const Offset(17, 19),
        outline..color = active ? mist : soft,
      );
    }
  }

  @override
  bool shouldRepaint(_TabGlyph old) => old.active != active || old.tab != tab;
}

class Medals extends StatelessWidget {
  final List<String> names;
  final Set<String> earned, pinned;
  final String selected;
  final ValueChanged<String> onSelect;
  const Medals({
    required this.names,
    required this.selected,
    required this.earned,
    required this.pinned,
    required this.onSelect,
    super.key,
  });

  static const symbols = [
    Icons.flag_rounded,
    Icons.star_rounded,
    Icons.translate_rounded,
    Icons.explore_rounded,
    Icons.diamond_rounded,
    Icons.route_rounded,
    Icons.bolt_rounded,
    Icons.lightbulb_rounded,
    Icons.search_rounded,
    Icons.grid_view_rounded,
    Icons.lightbulb_outline_rounded,
    Icons.abc_rounded,
    Icons.electrical_services_rounded,
  ];
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final unit = min(box.maxWidth / 5, 82.0);
      final slots = <(int, double, double)>[];
      int i = 0, row = 0;
      while (i < names.length) {
        final count = min(row.isEven ? 4 : 5, names.length - i);
        for (int x = 0; x < count; x++) {
          slots.add((
            i++,
            box.maxWidth / 2 + unit * (x - count / 2),
            row * unit * .88,
          ));
        }
        row++;
      }
      return SizedBox(
        height: unit * (row * .88 + .24),
        child: Stack(
          children: [
            for (final (index, x, y) in slots)
              Positioned(
                left: x,
                top: y,
                width: unit,
                height: unit * 1.12,
                child: Semantics(
                  button: true,
                  selected: selected == names[index],
                  label:
                      '${names[index]}, ${earned.contains(names[index]) ? 'terbuka' : 'terkunci'}',
                  child: GestureDetector(
                    onTap: () => onSelect(names[index]),
                    child: CustomPaint(
                      painter: _Medallion(
                        selected == names[index],
                        earned.contains(names[index]),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(
                            symbols[index],
                            size: unit * .44,
                            color: selected == names[index]
                                ? panel
                                : earned.contains(names[index])
                                ? ink
                                : soft,
                          ),
                          if (pinned.contains(names[index]))
                            const Align(
                              alignment: Alignment(0, .82),
                              child: Icon(
                                Icons.push_pin_rounded,
                                size: 14,
                                color: steel,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _Medallion extends CustomPainter {
  final bool selected, earned;
  const _Medallion(this.selected, this.earned);
  @override
  bool shouldRepaint(_Medallion old) =>
      old.selected != selected || old.earned != earned;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    final r = size.width * .504;
    final path = Path()
      ..addPolygon([
        for (int i = 0; i < 6; i++)
          Offset.fromDirection(i * pi / 3 - pi / 2, r),
      ], true);
    final area = path.getBounds();
    canvas.drawPath(
      path,
      Paint()
        ..shader =
            (selected
                    ? _carbon
                    : earned
                    ? _metal
                    : const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [paper, silver],
                      ))
                .createShader(area),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..color = selected
            ? ink
            : earned
            ? steel
            : line,
    );
    canvas.scale(.87);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = selected ? Colors.white38 : panel,
    );
  }
}
