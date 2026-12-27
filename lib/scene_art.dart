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
    final paint = Paint()..isAntiAlias = false;
    void box(int x, int y, int w, int h, Color c) => canvas.drawRect(
      Rect.fromLTWH(x.toDouble(), y.toDouble(), w.toDouble(), h.toDouble()),
      paint..color = c,
    );
    const pink = Color(0xfffe707e),
        sea = Color(0xff3489ae),
        leaf = Color(0xff168177),
        wood = Color(0xff934656),
        lilac = Color(0xff9580df);
    final id = scene.sky;
    final sky = [
      const Color(0xff35266c),
      sea,
      panel,
      const Color(0xff31386c),
      const Color(0xff477eee),
      const Color(0xff794c98),
      const Color(0xff201944),
      const Color(0xff6d74d8),
      const Color(0xff55358b),
    ][id];
    final ground = [
      wood,
      leaf,
      const Color(0xff555076),
      sea,
      leaf,
      wood,
      const Color(0xff27615b),
      wood,
      lilac,
    ][id];
    final random = Random(173 + id);
    for (int y = 0; y < 70; y += 3) {
      box(0, y, 160, 3, Color.lerp(sky, id.isEven ? pink : gold, y / 95)!);
    }
    for (int i = 0; i < 32; i++) {
      box(random.nextInt(160), random.nextInt(37), 1, 1, paper);
    }
    for (int i = 0; i < 160; i += 10) {
      final y = 35 + random.nextInt(15);
      if ([1, 4, 6, 8].contains(id)) {
        for (int j = 0; j < 7; j++) {
          box(i - j * 2, y + 4 * j, 4 * j + 3, 6, Color.lerp(sky, leaf, .6)!);
        }
      } else {
        box(i, y, 10, 30, Color.lerp(sky, ink, .4)!);
        for (int b = y + 3; b < 58; b += 5) {
          box(i + 2, b, 2, 2, random.nextBool() ? gold : sky);
          box(i + 6, b, 2, 2, sky);
        }
      }
    }
    final horizon = id == 3 ? 47 : 61;
    box(0, horizon, 160, 90 - horizon, ground);
    for (int y = horizon; y < 90; y += 7) {
      box(0, y, 160, 1, Color.lerp(ground, ink, .35)!);
      for (int k = 0; k < 10; k++) {
        box(random.nextInt(160), y + 3, 5, 1, Color.lerp(ground, paper, .32)!);
      }
    }
    void sprite(int x, int y, String kind, [bool alt = false]) {
      void p(int a, int b, int w, int h, Color color) =>
          box(x + a, y + b, w, h, color);
      void disk(int radius, Color c, [int dx = 0, int dy = 0]) {
        for (int i = -radius; i <= radius; i++) {
          final n = sqrt(radius * radius - i * i).round();
          p(dx - n, dy + i, n * 2 + 1, 1, c);
        }
      }

      switch (kind) {
        case 'moon':
        case 'sun':
          disk(9, kind == 'moon' ? paper : gold);
          if (alt) {
            disk(7, sky, 3, -2);
          } else {
            p(-4, -5, 5, 2, paper);
            p(2, 3, 4, 2, kind == 'moon' ? soft : pink);
          }
        case 'star':
          for (int i = 0; i < 4; i++) {
            p(i - 4, -2 * i - 2, 9 - 2 * i, 5 + 4 * i, gold);
            p(-2 * i - 2, i - 4, 5 + 4 * i, 9 - 2 * i, gold);
          }
          if (alt) {
            p(-3, -3, 7, 7, sky);
          } else {
            p(-1, -4, 3, 9, paper);
          }
        case 'cloud':
          p(-11, 1, 23, 4, soft);
          p(-9, -3, 18, 6, paper);
          p(alt ? 1 : -6, -7, 7, 5, paper);
          if (alt) {
            for (final a in [-6, 0, 6]) {
              p(a, 7, 2, 3, sea);
            }
          }
        case 'awning':
          p(-10, -4, 20, 16, wood);
          p(-8, -4, 16, 11, ink);
          p(-11, 5, 22, 5, gold);
          p(-10, 8, 20, 2, pink);
          for (int i = 0; i < 5; i++) {
            final a = -10 + i * 4;
            p(
              a,
              -9,
              4,
              i.isEven ? 10 : 8,
              i.isEven ? (alt ? mint : pink) : paper,
            );
            if (!alt || i.isEven) p(a, 2, 3, 3, i.isEven ? gold : mint);
          }
          if (alt) p(-5, -12, 10, 3, mint);
        case 'cart':
          p(-10, -3, 21, 8, pink);
          p(-10, 0, 21, 2, gold);
          for (final a in [-6, 6]) {
            p(a - 3, 4, 6, 6, ink);
            p(a - 1, 6, 2, 2, soft);
          }
          for (int i = 0; i < (alt ? 2 : 4); i++) {
            p(-9 + i * 5, -7, 4, 4, gold);
            p(-8 + i * 5, -9, 2, 2, leaf);
          }
        case 'tree':
          p(-2, 1, 4, 11, wood);
          for (int i = 0; i < 3; i++) {
            p(-4 - i * 3, -11 + i * 6, 9 + i * 6, 7, leaf);
            p(-3 - i * 3, -11 + i * 6, 6 + i * 4, 2, mint);
          }
          if (alt) {
            for (final a in [-5, 1, 6]) {
              p(a, a == 1 ? -6 : 1, 4, 4, pink);
            }
          }
        case 'flower':
          p(-6, 3, 13, 8, wood);
          p(-7, 3, 15, 2, gold);
          p(-1, -4, 3, 7, leaf);
          disk(5, pink, alt ? 4 : -4, -5);
          disk(2, gold, alt ? 4 : -4, -5);
          p(alt ? -6 : 1, -1, 6, 3, mint);
        case 'bot':
          p(-1, -11, 2, 4, ink);
          p(-2, -12, 4, 3, pink);
          p(-9, -7, 18, 13, soft);
          p(-7, -5, 14, 7, ink);
          for (final a in alt ? [0] : [-4, 4]) {
            p(a - 1, -4, 3, 5, mint);
          }
          p(-6, 6, 12, 4, sea);
          p(-5, 10, 3, 2, ink);
          p(2, 10, 3, 2, ink);
          if (alt) {
            p(-12, -4, 3, 6, gold);
            p(9, -4, 3, 6, gold);
          }
        case 'clock':
          disk(10, ink);
          disk(8, paper);
          p(-1, -6, 2, 7, wood);
          p(alt ? -6 : 0, 0, 7, 2, ink);
          p(-1, -1, 3, 3, pink);
        case 'crate':
          p(-10, -9, 20, 19, wood);
          p(-8, -7, 16, 15, gold);
          for (int i = 0; i < 7; i++) {
            p(-8 + i * 2, -7 + i * 2, 4, 3, wood);
            if (!alt) p(4 - i * 2, -7 + i * 2, 4, 3, wood);
          }
        case 'tower':
          p(-6, -8, 12, 21, paper);
          p(-8, -11, 16, 5, pink);
          p(-4, -5, 8, 5, ink);
          for (int i = 0; i < (alt ? 1 : 2); i++) {
            p(-6, 2 + i * 6, 12, 4, pink);
          }
        case 'boat':
          p(-12, 4, 25, 4, ink);
          p(-9, 8, 19, 2, wood);
          p(-1, -11, 2, 16, wood);
          for (int i = 0; i < 5; i++) {
            p(
              alt ? -1 - i * 2 : 1,
              -9 + i * 2,
              2 + i * 2,
              2,
              alt ? gold : paper,
            );
          }
        case 'fish':
          p(-7, -4, 14, 9, gold);
          p(alt ? 7 : -11, -5, 5, 11, pink);
          p(alt ? -5 : 3, -2, 3, 3, ink);
        case 'kite':
          for (int i = -8; i <= 8; i++) {
            final a = 8 - i.abs();
            p(-a, i, 2 * a + 1, 1, i < 0 ? gold : pink);
          }
          p(0, 8, 1, 5, paper);
          p(-2, 10, 5, 2, mint);
          if (alt) {
            p(-2, -6, 5, 13, ink);
            p(-6, -1, 13, 3, ink);
          }
        case 'flag':
          p(-1, -10, 2, 22, ink);
          p(alt ? -11 : 1, -10, 11, 9, pink);
          p(alt ? -8 : 4, -8, 4, 4, gold);
        case 'train':
          p(-12, -7, 24, 15, sea);
          p(-12, -9, 24, 3, paper);
          p(-12, 3, 24, 3, gold);
          for (int a = -9; a < 10; a += 7) {
            if (!alt || a != -2) p(a, -4, 5, 5, ink);
          }
          p(-9, 8, 5, 4, ink);
          p(4, 8, 5, 4, ink);
        case 'tent':
          for (int i = 0; i < 11; i++) {
            p(-i, -10 + 2 * i, i * 2 + 1, 2, gold);
          }
          p(alt ? 0 : -5, 1, 6, 11, ink);
        case 'fire':
          p(-10, 7, 20, 4, wood);
          disk(7, pink);
          p(-3, -11, 5, 7, pink);
          p(-3, -3, 6, 10, gold);
          if (alt) {
            p(-9, -9, 4, 12, gold);
            p(6, -8, 4, 11, gold);
          }
      }
    }

    switch (id) {
      case 0:
        sprite(151, 48, 'awning');
        for (int i = 0; i < 5; i++) {
          box(50 + i * 20, 0, 1, 11, ink);
          box(48 + i * 20, 10, 6, 8, pink);
          box(49 + i * 20, 11, 4, 4, gold);
        }
      case 2:
        for (final x in [10, 61, 140]) {
          box(x, 0, 5, 61, ink);
          box(x + 1, 0, 2, 61, sea);
        }
        box(0, 30, 160, 4, wood);
        box(0, 58, 160, 5, ink);
      case 5:
        box(0, 59, 160, 3, ink);
        for (final x in [49, 74]) {
          sprite(x, 49, 'train');
        }
    }
    for (final spot in objects(id)) {
      final (x, y, k) = spot;
      final alt = second && scene.changes.contains(spot);
      final hard = scene.changes.length == 7;
      final medium = scene.changes.length == 5;
      sprite(
        x,
        y,
        k,
        alt &&
            !hard &&
            (!medium ||
                !['moon', 'sun', 'bot', 'tree', 'fire', 'awning'].contains(k)),
      );
      if (hard) {
        // Small structural details, with the same material on both sides.
        switch (k) {
          case 'bot':
          case 'train':
            box(x - 5, y - 4, 3, 3, mint);
            box(x + 2, y - 4, 3, 3, mint);
            box(x + (alt ? 2 : -5), y - 4, 3, 3, ink);
          case 'awning':
          case 'crate':
          case 'cart':
          case 'boat':
            box(x - 5, y - 3, 12, 7, gold);
            for (int j = 0; j < 5; j++) {
              box(x - 4 + j * 2, y + (alt ? 2 - j : j - 2), 2, 2, ink);
            }
          case 'tower':
          case 'clock':
          case 'tent':
            box(x - 4, y - 3, 9, 4, gold);
            box(x + (alt ? -4 : 1), y - 3, 4, 4, ink);
          case 'tree':
          case 'flower':
          case 'fire':
            box(x - 4, y, 10, 2, ink);
            box(x + (alt ? 3 : -4), y - 4, 3, 4, ink);
          default:
            box(x - 4, y - 3, 3, 3, wood);
            box(x + 2, y - 3, 3, 3, wood);
            box(x + (alt ? 2 : -4), y + 1, 3, 3, wood);
        }
      } else if (medium &&
          ['moon', 'sun', 'bot', 'tree', 'fire', 'awning'].contains(k)) {
        for (final dx in [-5, 0, 5]) {
          box(x + dx - 2, y - 2, 4, 4, ink);
          box(x + dx - 2, y + (alt && dx == 0 ? 2 : -5), 4, 3, lilac);
        }
      }
    }
    for (final i in [...found, if (hint >= 0) hint]) {
      final (x, y, _) = scene.changes[i];
      if (i == hint) {
        final area = Rect.fromLTWH(
          (x - 30.0).clamp(2, 98),
          (y - 22.0).clamp(2, 44),
          60,
          44,
        );
        canvas.drawRect(
          area,
          paint
            ..style = PaintingStyle.fill
            ..color = gold.withValues(alpha: .12),
        );
        canvas.drawRect(
          area,
          paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = gold,
        );
        continue;
      }
      final center = Offset(x.toDouble(), y.toDouble());
      canvas.drawCircle(
        center,
        12,
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = ink,
      );
      canvas.drawCircle(
        center,
        12,
        paint
          ..strokeWidth = 1.5
          ..color = i == hint ? gold : mint,
      );
      if (i != hint) {
        canvas.drawCircle(
          center + const Offset(8, -8),
          4,
          paint
            ..style = PaintingStyle.fill
            ..color = ink,
        );
        canvas.drawLine(
          center + const Offset(6, -8),
          center + const Offset(8, -6),
          paint..color = mint,
        );
        canvas.drawLine(
          center + const Offset(8, -6),
          center + const Offset(11, -10),
          paint,
        );
      }
    }
  }
}
