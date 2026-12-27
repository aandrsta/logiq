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

ThemeData logiqTheme(bool feedback) {
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
  final field = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: line),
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
        shape: shape,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        enableFeedback: feedback,
        minimumSize: const Size(48, 50),
        shape: shape,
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
      shape: StadiumBorder(),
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

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      boxShadow: lift,
    ),
    child: Material(
      color: color,
      borderRadius: BorderRadius.circular(20),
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

class GameTile extends StatelessWidget {
  final Game game;
  final String description;
  final bool saved;
  final VoidCallback onTap;
  const GameTile(
    this.game,
    this.description,
    this.saved,
    this.onTap, {
    super.key,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Box(
      Ink(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [panel, Color(0xffedf0f5), panel],
            stops: [0, .58, 1],
          ),
          border: Border.all(color: panel, width: 1.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(13, 9, 11, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Center(child: GameIcon(game, size: 86)),
                  Align(
                    alignment: Alignment.topRight,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: saved ? ink : panel,
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          saved
                              ? Icons.bookmark_rounded
                              : Icons.north_east_rounded,
                          color: saved ? panel : graphite,
                          size: 16,
                          semanticLabel: saved ? 'Tersimpan' : 'Pilih level',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                game.title,
                style: heading.copyWith(fontSize: 16, letterSpacing: -.45),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: const TextStyle(
                  fontFamily: "Roboto",
                  color: soft,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
      padding: EdgeInsets.zero,
      tap: onTap,
    ),
  );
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

class Dock extends StatelessWidget {
  final int page;
  final ValueChanged<int> select;
  const Dock(this.page, this.select, {super.key});
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Align(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Material(
            borderRadius: BorderRadius.circular(34),
            color: ink,
            elevation: 5,
            shadowColor: Colors.black38,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Row(
                children: [
                  for (final (i, (icon, title)) in const [
                    (Icons.home_rounded, 'Beranda'),
                    (Icons.shopping_bag_outlined, 'Toko'),
                    (Icons.person_outline_rounded, 'Profil'),
                  ].indexed)
                    Expanded(
                      flex: i == page ? 14 : 10,
                      child: Semantics(
                        selected: i == page,
                        button: true,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(28),
                          onTap: () => select(i),
                          child: Ink(
                            height: 50,
                            decoration: BoxDecoration(
                              color: i == page ? paper : Colors.transparent,
                              borderRadius: BorderRadius.circular(28),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      icon,
                                      size: 21,
                                      color: i == page ? ink : silver,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      title,
                                      style: TextStyle(
                                        fontFamily: "Roboto",
                                        color: i == page ? ink : silver,
                                        fontSize: 13,
                                        fontWeight: i == page
                                            ? FontWeight.bold
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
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
      ),
    ),
  );
}
