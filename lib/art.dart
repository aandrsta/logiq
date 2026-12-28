import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'games.dart';

part 'game_art.dart';
part 'orbit.dart';

part 'hardware.dart';

const ink = Color(0xff192f30),
    graphite = Color(0xff294343),
    soft = Color(0xff485550),
    steel = Color(0xff807967),
    line = Color(0xffbeb69f),
    silver = Color(0xffd9d2bb),
    mist = Color(0xffeee5cf),
    paper = Color(0xfffffcf4),
    panel = Color(0xfffff9e9),
    warning = Color(0xff9a3022),
    pumpkin = Color(0xfff78736),
    honey = Color(0xfff4c04b),
    lcd = Color(0xffcbdbb1),
    leaf = Color(0xff195e46),
    blue = Color(0xff135c83),
    brick = Color(0xffb84917);
const heading = TextStyle(
  fontFamily: 'Space',
  fontFamilyFallback: ['Plex', 'Japanese'],
  fontSize: 22,
  fontWeight: FontWeight.w700,
  letterSpacing: -.65,
  height: 1.18,
);
const label = TextStyle(
  fontFamily: 'Plex',
  fontSize: 13,
  fontWeight: FontWeight.w600,
  letterSpacing: .7,
  color: soft,
);
const counter = TextStyle(
  fontFamily: 'Counter',
  fontSize: 17,
  fontWeight: FontWeight.w500,
  color: ink,
  height: 1.2,
);
const lift = [
  BoxShadow(color: Color(0x35332920), offset: Offset(1, 2), blurRadius: 3),
];

const controlCorner = Radius.circular(6);
const controlRadius = BorderRadius.all(controlCorner);
const controlShape = RoundedRectangleBorder(borderRadius: controlRadius);

ThemeData logiqTheme(bool feedback) {
  const field = OutlineInputBorder(
    borderRadius: controlRadius,
    borderSide: BorderSide(color: steel),
  );
  return ThemeData(
    fontFamily: 'Plex',
    fontFamilyFallback: const ['Japanese'],
    splashFactory: NoSplash.splashFactory,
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
      backgroundColor: mist,
      modalBackgroundColor: mist,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      dragHandleColor: line,
      dragHandleSize: Size(42, 4),
    ),
    dialogTheme: const DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: controlRadius),
      backgroundColor: paper,
      titleTextStyle: TextStyle(
        fontFamily: 'Plex',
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
          fontFamily: 'Plex',
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: keyStyle(feedback: feedback),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: keyStyle(face: pumpkin, feedback: feedback),
    ),
    listTileTheme: ListTileThemeData(
      enableFeedback: feedback,
      textColor: ink,
      iconColor: soft,
      subtitleTextStyle: const TextStyle(
        fontFamily: 'Plex',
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
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? ink : silver,
      ),
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? honey : soft,
      ),
      thumbIcon: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? const Icon(Icons.check)
            : const Icon(Icons.remove),
      ),
    ),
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
      contentTextStyle: TextStyle(fontFamily: 'Plex', color: paper),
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

  @override
  Widget build(BuildContext context) {
    if (tap != null) {
      return OutlinedButton(
        style: const ButtonStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.zero),
        ),
        onPressed: tap,
        child: Padding(padding: padding, child: child),
      );
    }
    return Material(
      color: color,
      shape: const RoundedRectangleBorder(
        borderRadius: controlRadius,
        side: BorderSide(color: line),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class QuestionCard extends StatelessWidget {
  final Widget child;
  const QuestionCard(this.child, {super.key});
  @override
  Widget build(BuildContext context) => Display(child: child);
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

class SectionTabs extends StatelessWidget {
  final Iterable<String> sections;
  final String selected;
  final ValueChanged<String> onSelect;
  const SectionTabs(this.sections, this.selected, this.onSelect, {super.key});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final stack =
          MediaQuery.textScalerOf(context).scale(14) > 17 || box.maxWidth < 310;
      final keys = [
        for (final title in sections)
          Semantics(
            selected: title == selected,
            child: OutlinedButton(
              style:
                  keyStyle(
                    face: title == selected ? honey : panel,
                    selected: title == selected,
                  ).copyWith(
                    padding: const WidgetStatePropertyAll(
                      EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    ),
                  ),
              onPressed: () => onSelect(title),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ];
      return stack
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: keys,
            )
          : Row(children: [for (final k in keys) Expanded(child: k)]);
    },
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
        constraints: const BoxConstraints(maxWidth: 600),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: graphite,
            border: Border(top: BorderSide(color: steel, width: 2)),
          ),
          child: Row(
            children: [
              for (final tab in _Tab.values)
                Expanded(
                  flex: tab.index == 0 ? 12 : 10,
                  child: Semantics(
                    label: tab.label,
                    selected: tab.index == page,
                    button: true,
                    excludeSemantics: true,
                    onTap: () => select(tab.index),
                    child: OutlinedButton(
                      style:
                          keyStyle(
                            face: page == tab.index
                                ? const Color(0xffe5d9b9)
                                : panel,
                            selected: page == tab.index,
                          ).copyWith(
                            padding: const WidgetStatePropertyAll(
                              EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                            ),
                            minimumSize: const WidgetStatePropertyAll(
                              Size(48, 68),
                            ),
                          ),
                      onPressed: () => select(tab.index),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (page == tab.index) const Led(),
                              CustomPaint(
                                size: const Size.square(24),
                                painter: _TabGlyph(tab, tab.index == page),
                              ),
                              if (page == tab.index) const SizedBox(width: 10),
                            ],
                          ),
                          Text(
                            tab.label,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              height: 1.3,
                            ),
                          ),
                        ],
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
      final unit = min(box.maxWidth / (box.maxWidth < 320 ? 4 : 5), 80.0);
      return Wrap(
        alignment: WrapAlignment.center,
        children: [
          for (final (i, name) in names.indexed)
            SizedBox.square(
              dimension: unit,
              child: Semantics(
                selected: name == selected,
                button: true,
                label:
                    '$name, ${earned.contains(name) ? 'terbuka' : 'terkunci'}${pinned.contains(name) ? ', disematkan' : ''}',
                child: InkWell(
                  enableFeedback:
                      Theme.of(context).listTileTheme.enableFeedback ?? false,
                  onTap: () => onSelect(name),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: earned.contains(name)
                            ? [ink, leaf, blue, warning][i % 4]
                            : silver,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: earned.contains(name) ? honey : steel,
                          width: 2,
                        ),
                        boxShadow: [
                          if (name == selected)
                            const BoxShadow(color: brick, spreadRadius: 2),
                          if (earned.contains(name)) ...lift,
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(
                            symbols[i],
                            color: earned.contains(name) ? honey : soft,
                            size: unit * .42,
                          ),
                          if (pinned.contains(name) || !earned.contains(name))
                            Align(
                              alignment: Alignment.bottomRight,
                              child: Icon(
                                earned.contains(name)
                                    ? Icons.push_pin
                                    : Icons.lock,
                                color: ink,
                                size: 16,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
