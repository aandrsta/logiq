part of 'art.dart';

const _metal = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [panel, silver, Color(0xff8d98a8), Color(0xfff8fbff), line, steel],
  stops: [0, .27, .49, .58, .75, 1],
);
const _carbon = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [steel, graphite, ink, Color(0xff535d6b)],
  stops: [0, .39, .71, 1],
);

class _GameArt extends CustomPainter {
  final Game game;
  const _GameArt(this.game);
  @override
  bool shouldRepaint(_GameArt old) => old.game != game;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    canvas.save();
    canvas.translate(50, 90);
    canvas.scale(1, .16);
    canvas.drawCircle(
      Offset.zero,
      40,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x50263140), Color(0x00263140)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: 40)),
    );
    canvas.restore();
    canvas.translate(50, 46);
    canvas.rotate(-.18);
    canvas.scale(1, .96);

    Path slab(double x, double y, double w, double h, [double radius = 4]) =>
        Path()..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, y), width: w, height: h),
            Radius.circular(radius),
          ),
        );
    Path disk(double x, double y, double r) =>
        Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r));
    void fill(Path path, Color color) =>
        canvas.drawPath(path, Paint()..color = color);
    void stroke(Path path, Color color, double width) => canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = color
        ..strokeWidth = width,
    );
    void bevel(Path shape, {bool dark = false, int depth = 5}) {
      final bounds = shape.getBounds();
      final side = Paint()
        ..shader = const LinearGradient(
          colors: [ink, steel, graphite, ink, steel, graphite],
          stops: [0, .12, .36, .68, .84, 1],
        ).createShader(bounds);
      for (int i = depth; i > 0; i--) {
        canvas.drawPath(shape.shift(Offset(-i * .7, i.toDouble())), side);
      }
      canvas.drawPath(
        shape,
        Paint()..shader = (dark ? _carbon : _metal).createShader(bounds),
      );
      stroke(shape, dark ? soft : steel, 1);
      canvas.save();
      canvas.clipPath(shape);
      stroke(
        shape.shift(const Offset(.6, 1)),
        dark ? Colors.white30 : Colors.white70,
        1.4,
      );
      canvas.restore();
    }

    void letter(String text, double x, double y, double font, Color color) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: 'Roboto',
            color: color,
            fontWeight: FontWeight.w700,
            fontSize: font,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        Offset(x - painter.width / 2, y - painter.height / 2),
      );
      painter.dispose();
    }

    Path cross(double x, double y) => Path.combine(
      PathOperation.union,
      slab(x, y, 32, 10),
      slab(x, y, 10, 32),
    );

    switch (game) {
      case Game.math:
        bevel(cross(-17, -18));
        bevel(slab(21, -17, 30, 10), dark: true);
        canvas.save();
        canvas.translate(-18, 19);
        canvas.rotate(pi / 4);
        bevel(cross(0, 0), dark: true);
        canvas.restore();
        for (final y in [12.0, 25.0]) {
          bevel(slab(21, y, 30, 9));
        }
      case Game.lights:
        bevel(slab(0, 28, 23, 14, 7), dark: true);
        for (final y in [18.0, 24.0]) {
          bevel(slab(0, y, 26, 5), depth: 2);
        }
        bevel(
          Path()
            ..moveTo(-12, 14)
            ..cubicTo(-12, 4, -26, 2, -26, -13)
            ..cubicTo(-26, -47, 26, -47, 26, -13)
            ..cubicTo(26, 2, 12, 4, 12, 14)
            ..close(),
          depth: 4,
        );
        stroke(
          Path()
            ..moveTo(-4, 13)
            ..lineTo(-4, -6)
            ..cubicTo(-4, -16, -15, -12, -10, -6)
            ..cubicTo(-7, -1, 8, -1, 11, -7)
            ..cubicTo(14, -14, 4, -15, 4, -6)
            ..lineTo(4, 13),
          graphite,
          2.7,
        );
        stroke(
          Path()
            ..moveTo(-19, -14)
            ..quadraticBezierTo(-17, -26, -6, -29),
          panel,
          3.5,
        );
        for (final x in [-1.0, 1.0]) {
          for (final dy in [-17.0, 0.0, 17.0]) {
            stroke(
              Path()
                ..moveTo(33 * x, -12 + dy * .82)
                ..lineTo(40 * x, -12 + dy),
              soft,
              3,
            );
          }
        }
      case Game.crossword:
      case Game.vocab:
        for (final (x, y, c, dark) in [
          if (game == Game.crossword) ...[
            (0, -25, 'A', false),
            (-25, 0, 'B', false),
            (0, 0, 'C', true),
            (25, 0, 'D', false),
            (0, 25, 'E', true),
          ] else ...[
            (-15, -14, 'A', true),
            (14, 13, 'B', false),
          ],
        ]) {
          final w = game == Game.crossword ? 24.0 : 43.0;
          bevel(
            slab(x.toDouble(), y.toDouble(), w, w, 5),
            dark: dark,
            depth: 4,
          );
          letter(c, x.toDouble(), y.toDouble(), w * .67, dark ? panel : ink);
        }
      case Game.signal:
        final bolt = Path()
          ..moveTo(12, -40)
          ..lineTo(-23, 3)
          ..lineTo(-4, 3)
          ..lineTo(-11, 36)
          ..lineTo(26, -10)
          ..lineTo(7, -10)
          ..close();
        bevel(
          Path.combine(
            PathOperation.difference,
            disk(0, -2, 34),
            disk(0, -2, 28),
          ),
          dark: true,
          depth: 4,
        );
        bevel(bolt);
      case Game.maze:
        bevel(slab(0, -2, 66, 66, 12), dark: true);
        stroke(
          Path()
            ..moveTo(-23, 5)
            ..lineTo(-23, -25)
            ..lineTo(10, -25)
            ..moveTo(22, -25)
            ..lineTo(22, 7)
            ..lineTo(0, 7)
            ..lineTo(0, 20)
            ..lineTo(22, 20)
            ..moveTo(-23, 21)
            ..lineTo(-11, 21)
            ..lineTo(-11, -13)
            ..lineTo(10, -13)
            ..lineTo(10, -4),
          silver,
          5,
        );
        fill(disk(-23, 6, 4), panel);
      case Game.differences:
        canvas.rotate(.14);
        canvas.save();
        canvas.translate(17, 16);
        canvas.rotate(-pi / 4);
        bevel(slab(0, 0, 12, 41, 6), dark: true);
        canvas.restore();
        fill(disk(-8, -10, 24), silver);
        bevel(
          Path.combine(
            PathOperation.difference,
            disk(-8, -10, 28),
            disk(-8, -10, 20),
          ),
        );
        stroke(
          Path()
            ..moveTo(-22, -10)
            ..quadraticBezierTo(-20, -21, -9, -24),
          panel,
          4,
        );
      case Game.guess:
        bevel(
          Path.combine(
            PathOperation.union,
            slab(0, -6, 67, 53, 15),
            Path()
              ..moveTo(-21, 15)
              ..lineTo(-22, 34)
              ..lineTo(0, 15)
              ..close(),
          ),
        );
        letter('?', 0, -8, 44, ink);
      case Game.chain:
        canvas.rotate(pi / 4);
        for (final y in [-17.0, 17.0]) {
          bevel(
            Path.combine(
              PathOperation.difference,
              slab(0, y, 32, 48, 16),
              slab(0, y, 15, 32, 8),
            ),
            dark: y < 0,
          );
        }
        bevel(slab(0, 0, 9, 31), depth: 3);
      case Game.logic:
        bevel(
          Path.combine(
            PathOperation.difference,
            Path.combine(
              PathOperation.union,
              slab(0, 5, 56, 55, 8),
              disk(-1, -26, 11),
            ),
            disk(27, 5, 10),
          ),
        );
        fill(disk(-8, 4, 9), graphite);
        fill(disk(-8, 4, 4), silver);
      case Game.sudoku:
      case Game.color:
      case Game.memory:
        for (int i = 0; i < 9; i++) {
          final x = (i % 3 - 1) * 23.0, y = (i ~/ 3 - 1) * 23.0;
          final dark = [0, 4, 5, 7].contains(i);
          bevel(slab(x, y, 21, 21, 5), dark: dark, depth: 4);
          if (game == Game.sudoku && dark) letter('${i + 1}', x, y, 16, panel);
          if (game == Game.memory && dark) fill(disk(x, y, 3), paper);
        }
    }
  }
}
