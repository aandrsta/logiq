part of 'art.dart';

// Original instrument pictograms. All paths are specified on a 96-unit grid.
// Small marks drop the secondary engraving to keep the silhouette legible.
const _metal = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [paper, mist, Color(0xffc4b491)],
);
const _carbon = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [graphite, ink, Color(0xff0c2122)],
);

class _GameArt extends CustomPainter {
  final Game game;
  const _GameArt(this.game);
  @override
  bool shouldRepaint(_GameArt old) => game != old.game;
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 96);
    final small = size.width < 48;
    final pen = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = small ? 6 : 3.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final solid = Paint()..color = ink;
    void path(List<double> points) {
      final p = Path()..moveTo(points[0], points[1]);
      for (int i = 2; i < points.length; i += 2) {
        p.lineTo(points[i], points[i + 1]);
      }
      c.drawPath(p, pen);
    }

    void plate(
      double x,
      double y,
      double w,
      double h, {
      double r = 4,
      bool fill = false,
    }) {
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
        fill ? solid : pen,
      );
    }

    void dot(double x, double y, double r, {bool fill = false}) =>
        c.drawCircle(Offset(x, y), r, fill ? solid : pen);
    void stamp(String value, double x, double y, double font) {
      final t = TextPainter(
        text: TextSpan(
          text: value,
          style: TextStyle(
            fontFamily: 'Space',
            fontSize: font,
            color: ink,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      t.paint(c, Offset(x - t.width / 2, y - t.height / 2));
      t.dispose();
    }

    switch (game) {
      case Game.math:
        plate(17, 6, 62, 84, r: 8);
        plate(25, 15, 46, 16, r: 3, fill: true);
        path([29, 47, 43, 47]);
        path([36, 40, 36, 54]);
        path([55, 47, 68, 47]);
        path([30, 65, 42, 77]);
        path([30, 77, 42, 65]);
        path([55, 67, 68, 67]);
        path([55, 75, 68, 75]);
      case Game.lights:
        c.drawPath(
          Path()
            ..moveTo(36, 67)
            ..cubicTo(36, 54, 23, 55, 23, 37)
            ..cubicTo(23, 6, 73, 6, 73, 37)
            ..cubicTo(73, 55, 60, 54, 60, 67)
            ..close(),
          pen,
        );
        path([37, 75, 59, 75]);
        path([41, 83, 55, 83]);
        if (!small) path([46, 88, 50, 88]);
        c.drawPath(
          Path()
            ..moveTo(44, 66)
            ..lineTo(39, 38)
            ..quadraticBezierTo(48, 51, 57, 38)
            ..lineTo(52, 66),
          pen,
        );
        path([11, 11, 18, 18]);
        path([78, 18, 85, 11]);
        path([6, 36, 13, 36]);
        path([83, 36, 90, 36]);
      case Game.crossword:
        for (final (x, y, l) in [
          (11.0, 11.0, 'B'),
          (51.0, 11.0, 'U'),
          (11.0, 51.0, 'O'),
        ]) {
          plate(x, y, 34, 34);
          stamp(l, x + 17, y + 17, 25);
        }
        if (!small) {
          path([56, 68, 80, 68, 74, 62]);
          path([80, 68, 74, 74]);
        }
      case Game.signal:
        path([19, 52, 9, 52, 9, 29, 36, 29]);
        path([63, 29, 83, 29, 83, 63, 65, 63, 65, 75]);
        dot(65, 83, 7);
        c.drawPath(
          Path()
            ..moveTo(54, 5)
            ..lineTo(24, 51)
            ..lineTo(43, 51)
            ..lineTo(34, 82)
            ..lineTo(68, 35)
            ..lineTo(49, 35)
            ..close(),
          solid,
        );
      case Game.maze:
        path([12, 30, 12, 8, 86, 8, 86, 52]);
        path([12, 48, 12, 86, 49, 86]);
        path([30, 8, 30, 50, 50, 50, 50, 28, 68, 28]);
        path([12, 67, 48, 67]);
        dot(12, 39, 4, fill: true);
        path([65, 87, 65, 53, 88, 62, 65, 71]);
      case Game.differences:
        path([62, 21, 60, 10, 6, 22, 18, 77, 26, 75]);
        plate(32, 26, 56, 59);
        dot(71, 43, 6);
        path([33, 71, 48, 49, 61, 66, 69, 57, 87, 72]);
      case Game.guess:
        plate(25, 8, 46, 34);
        path([18, 30, 12, 30, 12, 51, 6, 78, 90, 78, 84, 51, 84, 30, 78, 30]);
        path([13, 48, 83, 48]);
        stamp('?', 48, 25, 26);
        for (int i = 0; i < 5; i++) {
          dot(22 + i * 13, 58, 3, fill: true);
        }
        path([27, 69, 69, 69]);
      case Game.chain:
        plate(9, 14, 78, 31, r: 7);
        path([21, 29, 75, 29]);
        path([26, 30, 26, 73, 19, 84, 64, 84, 71, 73, 71, 30]);
        stamp('Aa', 48, 55, 25);
        if (!small) path([35, 72, 58, 72]);
      case Game.sudoku:
        plate(9, 9, 78, 78);
        for (final i in [35.0, 61.0]) {
          path([9, i, 87, i]);
          path([i, 9, i, 87]);
        }
        stamp('9', 48, 48, 21);
        if (!small) {
          stamp('5', 22, 22, 21);
          stamp('2', 74, 74, 21);
        }
      case Game.vocab:
        path([
          48,
          26,
          37,
          18,
          8,
          18,
          8,
          73,
          37,
          73,
          48,
          80,
          59,
          73,
          88,
          73,
          88,
          18,
          59,
          18,
          48,
          26,
          48,
          80,
        ]);
        stamp('A', 28, 46, 28);
        path([57, 36, 79, 36]);
        path([68, 29, 68, 36]);
        path([75, 37, 68, 51, 57, 59]);
        path([60, 42, 68, 52, 79, 59]);
      case Game.logic:
        plate(10, 8, 55, 74);
        path([22, 23, 52, 23]);
        path([22, 35, 41, 35]);
        path([22, 49, 30, 49]);
        dot(57, 58, 20, fill: true);
        c.drawCircle(const Offset(57, 58), 15, Paint()..color = lcd);
        path([71, 73, 87, 89]);
        stamp('?', 57, 58, 23);
      case Game.memory:
      case Game.color:
        for (int i = 0; i < 9; i++) {
          final x = 10.0 + i % 3 * 27, y = 10.0 + i ~/ 3 * 27;
          final dark = game == Game.color
              ? [0, 2, 6, 8].contains(i)
              : [1, 4, 5].contains(i);
          plate(x, y, 22, 22, r: game == Game.memory ? 7 : 2, fill: dark);
        }
    }
  }
}
