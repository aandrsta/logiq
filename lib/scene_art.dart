import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'art.dart';
import 'scenes.dart';

class SceneArt extends CustomPainter {
  final Scene scene;
  final bool second;
  final List<int> found;
  final int hint;
  SceneArt(this.scene, this.second, this.found, this.hint);
  @override
  bool shouldRepaint(SceneArt old) =>
      old.scene != scene ||
      old.second != second ||
      old.found.length != found.length ||
      old.hint != hint;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 160, size.height / 90);
    final id = scene.sky, random = Random(173 + id);
    final night = [0, 3, 5, 6, 8].contains(id);
    final sky = night ? ink : soft;
    final horizon = id == 3 ? 47.0 : 61.0;

    void rect(
      double x,
      double y,
      double w,
      double h,
      Color color, [
      double r = 1,
    ]) => canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
      Paint()..color = color,
    );
    void oval(double x, double y, double rx, double ry, Color color) =>
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
          Paint()..color = color,
        );
    void dot(double x, double y, double r, Color color) =>
        oval(x, y, r, r, color);
    void path(Path p, Color color) =>
        canvas.drawPath(p, Paint()..color = color);
    void stroke(Path p, Color color, [double width = 1.5]) => canvas.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = color
        ..strokeWidth = width,
    );
    void segment(
      double x,
      double y,
      double a,
      double b,
      Color color, [
      double width = 1.5,
    ]) => stroke(
      Path()
        ..moveTo(x, y)
        ..lineTo(a, b),
      color,
      width,
    );
    void gradient(Rect area, Color a, Color b) => canvas.drawRect(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [a, b],
        ).createShader(area),
    );

    gradient(const Rect.fromLTWH(0, 0, 160, 75), sky, night ? steel : paper);
    for (int i = 0; i < 60; i++) {
      dot(
        random.nextDouble() * 160,
        random.nextDouble() * 44,
        random.nextDouble() * .57,
        panel,
      );
    }
    if ([1, 4, 6, 8].contains(id)) {
      for (int i = 0; i < 2; i++) {
        final hills = Path()..moveTo(0, 45);
        for (int j = 0; j < 4; j++) {
          hills.quadraticBezierTo(
            j * 40 + 20,
            12 + random.nextDouble() * 24 + i * 10,
            j * 40 + 40,
            48 + i * 4,
          );
        }
        path(
          hills
            ..lineTo(160, 65)
            ..lineTo(0, 65)
            ..close(),
          i == 0 ? Colors.white24 : Colors.black26,
        );
      }
    } else {
      for (double x = -1; x < 160; x += 10) {
        final y = 30 + random.nextDouble() * 20;
        rect(x, y, 9, 34, Colors.black26, 3);
        for (double i = y + 4; i < horizon; i += 4) {
          rect(x + 2, i, random.nextBool() ? 2 : 5, 1, Colors.white38);
        }
      }
    }
    gradient(
      Rect.fromLTRB(0, horizon, 160, 90),
      id == 3 ? graphite : soft,
      night ? ink : line,
    );
    for (int i = 0; i < 28; i++) {
      final x = random.nextDouble() * 160,
          y = horizon + random.nextDouble() * (90 - horizon);
      segment(x, y, x + random.nextDouble() * 12, y, Colors.white24, .7);
    }
    if (id == 0) {
      stroke(
        Path()
          ..moveTo(0, -6)
          ..quadraticBezierTo(84, 21, 160, -6),
        ink,
        1,
      );
      for (double x = 50; x < 145; x += 17) {
        final y = 7.5 - (x - 80) * (x - 80) * .0021;
        segment(x, y, x, y + 4, ink, 1);
        oval(x, y + 5, 2.6, 3.6, paper);
      }
    } else if (id == 2) {
      for (final x in [10.0, 61.0, 140.0]) {
        rect(x, 0, 4, horizon, graphite);
        rect(x, 0, 1, horizon, steel);
      }
      rect(0, 30, 160, 2, ink);
      rect(0, 58, 160, 4, ink);
    } else if (id == 5) {
      rect(0, 58, 160, 3, ink);
    }

    void object(Spot spot) {
      final (x, y, kind) = spot;
      final alt = second && scene.changes.contains(spot);
      final hard = scene.changes.length == 7;
      final medium = scene.changes.length == 5;
      // Hard variants move a small internal detail, keeping the silhouette.
      final change = alt && !hard;
      canvas.save();
      canvas.translate(x.toDouble(), y.toDouble());
      if (y > 42 && kind != 'flag') oval(0, 10, 11, 1.8, Colors.black26);
      switch (kind) {
        case 'moon':
        case 'sun':
          dot(0, 0, 9, panel);
          if (change) {
            dot(2, -1, medium ? 4 : 7, graphite);
          } else {
            dot(-3, -3, 2.5, line);
            dot(3, 3, 1.5, line);
          }
        case 'star':
          final star = Path();
          for (int i = 0; i < 10; i++) {
            final a = pi * (i / 5 - .5), r = i.isEven ? 10.0 : 4.7;
            if (i == 0) {
              star.moveTo(0, -r);
            } else {
              star.lineTo(r * cos(a), r * sin(a));
            }
          }
          path(star..close(), panel);
          if (change) dot(0, 0, medium ? 3 : 4, graphite);
        case 'cloud':
          rect(-11, -2, 22, 7, panel, 4);
          dot(change ? 4 : -3, -2, 6, panel);
          if (change && !medium) {
            for (final a in [-5.0, 0.0, 5.0]) {
              segment(a, 7, a - 1, 9, panel);
            }
          }
        case 'awning':
          rect(-10, -6, 20, 17, graphite, 2);
          rect(-8, -4, 16, 9, ink);
          rect(-11, 5, 22, 3, paper);
          for (int i = 0; i < 5; i++) {
            rect(
              -10 + i * 4,
              -9,
              4,
              10,
              i.isEven ? (change ? ink : steel) : panel,
              2,
            );
            if (i.isEven) dot(-8 + i * 4, 3, 1.5, silver);
          }
          if (change && !medium) rect(-6, -12, 12, 3, panel);
        case 'cart':
          rect(-10, -3, 20, 9, panel, 3);
          for (final a in [-6.0, 6.0]) {
            dot(a, 7, 3, ink);
            dot(a, 7, 1.3, silver);
          }
          for (int i = 0; i < (change ? (medium ? 3 : 2) : 4); i++) {
            dot(i * 5 - 7.5, -5, 2.6, graphite);
            segment(i * 5 - 7.5, -7, i * 5 - 6.5, -9, paper, 1);
          }
        case 'tree':
          rect(-1, 1, 2, 10, ink);
          for (int i = 0; i < 3; i++) {
            final a = 6.0 + 2 * i, b = -11.0 + i * 5;
            path(
              Path()
                ..moveTo(0, b)
                ..lineTo(a, b + 8)
                ..quadraticBezierTo(0, b + 11, -a, b + 8)
                ..close(),
              i == 1 ? graphite : ink,
            );
            segment(0, b, -a, b + 8, silver, .9);
          }
          if (change) {
            dot(0, -5, 2, paper);
            dot(4, 2, 2, paper);
            if (!medium) dot(-4, 2, 2, paper);
          }
        case 'flower':
          segment(0, 5, change ? 4 : -4, -4, ink, 1.8);
          oval(change ? -3 : 3, 0, 3, 1.6, graphite);
          dot(change ? 4 : -4, -5, 5, paper);
          dot(change ? 4 : -4, -5, 2, ink);
          rect(-6, 3, 12, 8, graphite, 3);
          rect(-7, 3, 14, 2, paper);
        case 'bot':
          segment(0, -6, 0, -10, ink);
          dot(0, -10, 2, panel);
          rect(-6, 2, 12, 9, graphite, 3);
          rect(-10, -7, 20, 14, panel, 6);
          rect(-8, -5, 16, 9, ink, 4);
          for (final x in change ? [0.0] : [-4.0, 4.0]) {
            rect(x - 1, -3, 2, 5, panel);
          }
          if (change && !medium) {
            for (final x in [-11.0, 11.0]) {
              rect(x - 1, -3, 2, 6, ink);
            }
          }
        case 'clock':
          dot(0, 0, 10.5, ink);
          dot(0, 0, 9, panel);
          segment(0, -6, 0, 0, ink, 2);
          segment(0, 0, change ? -6 : 6, 0, ink, 2);
          dot(0, 0, 1.6, soft);
        case 'crate':
          rect(-10, -9, 20, 19, silver, 3);
          rect(-8, -7, 16, 15, graphite, 2);
          segment(-6, -5, 6, 6, silver, 2);
          if (!change) segment(6, -5, -6, 6, silver, 2);
        case 'tower':
          path(
            Path()
              ..moveTo(-5, -9)
              ..lineTo(5, -9)
              ..lineTo(7, 11)
              ..lineTo(-7, 11)
              ..close(),
            panel,
          );
          rect(-7, -11, 14, 4, ink);
          rect(-4, -6, 8, 5, graphite);
          rect(-6, 1, 12, 3, graphite);
          if (!change) rect(-6, 6, 12, 3, graphite);
        case 'boat':
          path(
            Path()
              ..moveTo(-12, 4)
              ..lineTo(12, 4)
              ..lineTo(7, 10)
              ..lineTo(-7, 10)
              ..close(),
            ink,
          );
          segment(0, -10, 0, 4, ink);
          path(
            Path()
              ..moveTo(0, -10)
              ..lineTo(change ? -9 : 9, 2)
              ..lineTo(0, 2)
              ..close(),
            paper,
          );
        case 'fish':
          if (change) canvas.scale(-1, 1);
          path(
            Path()
              ..moveTo(-11, -5)
              ..lineTo(-4, 0)
              ..lineTo(-11, 5)
              ..close(),
            panel,
          );
          oval(0, 0, 7, 5, panel);
          dot(4, -1, 1.5, ink);
        case 'kite':
          path(
            Path()
              ..moveTo(-8, 0)
              ..lineTo(0, -9)
              ..lineTo(8, 0)
              ..lineTo(0, 9)
              ..close(),
            panel,
          );
          stroke(
            Path()
              ..moveTo(0, 8)
              ..quadraticBezierTo(0, 12, 4, 12),
            panel,
            1,
          );
          if (change) {
            segment(-6, 0, 6, 0, ink, 2);
            segment(0, -6, 0, 6, ink, 2);
          }
        case 'flag':
          segment(0, -10, 0, 11, ink);
          rect(change ? -10 : 0, -10, 10, 9, panel, 2);
          dot(change ? -5 : 5, -6, 2, graphite);
        case 'train':
          rect(-12, -8, 24, 16, panel, 5);
          rect(-11, 3, 22, 2, steel);
          for (final a in [-7.0, 0.0, 7.0]) {
            if (!change || a != 0) rect(a - 2.5, -5, 5, 6, ink, 2);
          }
          for (final a in [-7.0, 7.0]) {
            dot(a, 9, 2.5, ink);
          }
        case 'tent':
          path(
            Path()
              ..moveTo(0, -10)
              ..lineTo(11, 10)
              ..lineTo(-11, 10)
              ..close(),
            panel,
          );
          rect(change ? 0 : -5, 1, 5, 9, graphite, 2);
        case 'fire':
          segment(-9, 9, 9, 9, ink, 3);
          path(
            Path()
              ..moveTo(0, -11)
              ..cubicTo(23, 14, -19, 14, -5, -4)
              ..quadraticBezierTo(0, 0, 0, -11),
            panel,
          );
          if (change) oval(1, 2, 3, 5, graphite);
      }
      if (hard) {
        final dx = alt ? 3.0 : -3.0;
        switch (kind) {
          case 'bot':
          case 'train':
            segment(dx - 1, -3, dx + 1, 1, ink, 3);
            dot(dx, -1, 1.9, panel);
          case 'crate':
          case 'tent':
          case 'awning':
          case 'cart':
          case 'boat':
            rect(-5, -2, 10, 5, panel);
            segment(-3, alt ? 2 : -1, 3, alt ? -1 : 2, ink, 1.8);
          case 'tree':
          case 'fire':
          case 'flower':
            dot(dx, 1, 2.6, ink);
            dot(dx, 1, 1.7, panel);
          case 'clock':
            segment(0, 0, dx, 5, graphite, 2);
          case 'tower':
            rect(dx - 1.7, -5, 3.4, 4, panel);
          case 'flag':
            rect(1, -8, 7, 5, panel);
            dot(4 + dx * .65, -4.5, 2, ink);
          default:
            dot(dx, 0, 2, graphite);
        }
      }
      canvas.restore();
    }

    if (id == 5) {
      object((49, 49, 'train'));
      object((74, 49, 'train'));
    }
    for (final spot in objects(id)) {
      object(spot);
    }
    for (final i in [...found, if (hint >= 0) hint]) {
      final (x, y, _) = scene.changes[i];
      final center = Offset(x.toDouble(), y.toDouble());
      if (i == hint) {
        final area = Rect.fromLTWH(
          (x - 30.0).clamp(2, 98),
          (y - 22.0).clamp(2, 44),
          60,
          44,
        );
        final outline = Path()
          ..addRRect(RRect.fromRectAndRadius(area, const Radius.circular(6)));
        path(outline, Colors.white12);
        stroke(outline, ink, 3);
        stroke(outline, panel);
      } else {
        final outline = Path()
          ..addOval(Rect.fromCircle(center: center, radius: 12));
        stroke(outline, ink, 3);
        stroke(outline, panel);
        canvas.save();
        canvas.translate(x + 8.0, y - 8.0);
        dot(0, 0, 4.6, ink);
        stroke(
          Path()
            ..moveTo(-2, 0)
            ..lineTo(-.5, 1.6)
            ..lineTo(2.3, -1.6),
          panel,
          1.2,
        );
        canvas.restore();
      }
    }
  }
}
