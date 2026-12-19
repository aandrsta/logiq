import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'games.dart';

const ink = Color(0xff10132a),
    panel = Color(0xff212648),
    mint = Color(0xff69f3ce),
    gold = Color(0xffffce63),
    soft = Color(0xffbec4e6),
    paper = Color(0xfffff7eb);
const accents = [
  mint,
  Color(0xffff93c4),
  gold,
  Color(0xffa9a0ff),
  Color(0xffffa782),
  Color(0xff75d8ff),
  Color(0xffb7ef83),
];
const heading = TextStyle(
  fontSize: 20,
  fontWeight: FontWeight.w900,
  letterSpacing: -.5,
);
const label = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w800,
  letterSpacing: 1.4,
  color: soft,
);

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
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Color.lerp(color, Colors.black, .45)!,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withValues(alpha: .1), width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: tap,
        child: Padding(padding: padding, child: child),
      ),
    ),
  );
}

class Portrait extends StatefulWidget {
  final Data wear;
  final String? photo;
  final bool still;
  final double size;
  const Portrait(
    this.wear, {
    this.photo,
    this.still = false,
    this.size = 84,
    super.key,
  });
  @override
  State<Portrait> createState() => _PortraitState();
}

class _PortraitState extends State<Portrait>
    with SingleTickerProviderStateMixin {
  late final AnimationController clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );
  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stopped = widget.still || MediaQuery.disableAnimationsOf(context);
    if (stopped) {
      clock.stop();
    } else if (!clock.isAnimating) {
      clock.repeat();
    }
    final photo = widget.photo;
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: clock,
        child: photo == null
            ? null
            : Padding(
                padding: EdgeInsets.all(widget.size * .12),
                child: ClipOval(
                  child: Image.memory(
                    base64Decode(photo),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) =>
                        CustomPaint(painter: Pixel('avatar', widget.wear)),
                  ),
                ),
              ),
        builder: (context, child) => CustomPaint(
          painter: child == null
              ? Pixel('avatar', widget.wear, clock.value)
              : null,
          foregroundPainter: Pixel('frame', widget.wear, clock.value),
          child: child,
        ),
      ),
    );
  }
}

class LogiqMark extends CustomPainter {
  static const glyphs = [
    [16, 16, 16, 16, 16, 16, 31],
    [14, 17, 17, 17, 17, 17, 14],
    [15, 16, 16, 23, 17, 17, 15],
    [31, 4, 4, 4, 4, 4, 31],
    [14, 17, 17, 17, 21, 18, 13],
  ];
  @override
  void paint(Canvas canvas, Size size) {
    final pixel = size.width / 34;
    final paint = Paint()..isAntiAlias = false;
    for (final (letter, rows) in glyphs.indexed) {
      for (final (row, mask) in rows.indexed) {
        for (int x = 0; x < 5; x++) {
          if ((mask & (16 >> x)) == 0) continue;
          final rect = Rect.fromLTWH(
            (letter * 7 + x) * pixel,
            row * pixel,
            pixel,
            pixel,
          );
          canvas.drawRect(
            rect.shift(Offset(0, pixel)),
            paint..color = const Color(0xff326683),
          );
          canvas.drawRect(rect, paint..color = letter == 4 ? gold : mint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(LogiqMark oldDelegate) => false;
}

class Pixel extends CustomPainter {
  final String kind;
  final Data wear;
  final double t;
  Pixel(this.kind, [this.wear = const {}, this.t = 0]);
  @override
  bool shouldRepaint(Pixel old) => true;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = false;
    final sky = kind == 'sky';
    final unit = sky
        ? max(1.0, (size.width / 125).floorToDouble())
        : size.width / 24;
    final w = (size.width / unit).ceil(), h = (size.height / unit).ceil();
    canvas.scale(unit);
    void rect(num x, num y, num a, num b, Color c) {
      canvas.drawRect(
        Rect.fromLTWH(x.toDouble(), y.toDouble(), a.toDouble(), b.toDouble()),
        paint..color = c,
      );
    }

    void shine(int x, int y, Color c) {
      rect(x - 1, y, 3, 1, c);
      rect(x, y - 1, 1, 3, c);
    }

    if (sky) {
      final palette = switch (wear['Banner']) {
        'Samudra' => [
          0xff14537e,
          0xff59dec7,
          0xff24869f,
          0xff165674,
          0xff123356,
        ],
        'Senja' => [0xff943776, 0xffffad69, 0xffd45170, 0xff943966, 0xff522955],
        _ => [0xff42348e, 0xfff192a6, 0xff9960b5, 0xff614299, 0xff352b69],
      };
      final colors = palette.map(Color.new).toList();
      for (int y = 0; y < h; y++) {
        rect(
          0,
          y,
          w,
          1,
          Color.lerp(colors[0], colors[1], min(1, y / h * 1.3))!,
        );
      }
      final rng = Random(16);
      for (int i = 0; i < 50; i++) {
        int x = rng.nextInt(w), y = rng.nextInt(h);
        if (i % 7 == 0) {
          shine(x, y, paper);
        } else {
          rect(x, y, 1, 1, soft);
        }
      }
      for (int y = -8; y <= 8; y++) {
        int dx = sqrt(72 - y * y).floor();
        rect(w - 20 - dx, h ~/ 2 + y, dx * 2, 1, const Color(0xffffde9c));
      }
      for (int i = 0; i < 6; i++) {
        final x = rng.nextInt(w), y = rng.nextInt(h ~/ 2) + h ~/ 4;
        rect(x, y, 18, 2, const Color(0x77ffe9e0));
        rect(x + 4, y - 2, 8, 2, const Color(0x77ffe9e0));
      }
      for (int layer = 0; layer < 3; layer++) {
        for (int x = 0; x < w; x += 2) {
          final tall =
              (h * (.37 - layer * .11) +
                      sin(x * .09 + layer * 4) * 4 +
                      sin(x * .27) * 2)
                  .round();
          rect(x, h - tall, 2, tall, colors[2 + layer]);
          if (layer == 2 && rng.nextInt(5) == 0) {
            for (int a = 1; a <= 3; a++) {
              rect(x - a, h - tall - 10 + a * 2, 2 * a, 4, colors[4]);
            }
          }
        }
      }
      return;
    }
    if (kind == 'avatar') {
      final hair = switch (wear['Rambut']) {
        'Lavender' => const Color(0xffcaa1ff),
        'Jeruk' => const Color(0xffff8848),
        _ => const Color(0xff553353),
      };
      final suit = switch (wear['Baju']) {
        'Hoodie laut' => const Color(0xff4eaaff),
        'Jaket sakura' => const Color(0xffff78af),
        _ => mint,
      };
      const skin = Color(0xffffc28d);
      const rows = [
        '       ##########       ',
        '     ##hhhhhhhhhh##     ',
        '    #hhhHHHhhhhhhhh#    ',
        '   #hhHHHHhhhhhhhhhh#   ',
        '   #hhhhhhhhhhhhhhhh#   ',
        '   #hhhhhhhhhsshhhhh#   ',
        '   #hhhhhhssssssshhh#   ',
        '  ##hhsshhsssssssshh##  ',
        '  #shhsssssssssssshhs#  ',
        '  #sssseesssssseessss#  ',
        '  #sssseesssssseessss#  ',
        '   #sppsssssssssspps#   ',
        '    ##sssssm mssss##    ',
        '      ###ssssss###      ',
        '     #ccc######ccc#     ',
        '    #ccccwwwwwwcccc#    ',
        '    #cc#cccccccc#cc#    ',
        '    #ss#ccwwwwcc#ss#    ',
        '     ###cccccccc###     ',
        '       ##########       ',
        '       #bb####bb#       ',
        '      #www#  #www#      ',
        '      #####  #####      ',
      ];
      final palette = {
        '#': ink,
        'h': hair,
        'H': Color.lerp(hair, paper, .38)!,
        's': skin,
        'c': suit,
        'w': paper,
        'b': panel,
        'm': ink,
        'p': const Color(0xffed7f77),
        'e': ink,
      };
      for (int y = 0; y < rows.length; y++) {
        for (int x = 0; x < rows[y].length; x++) {
          final v = rows[y][x];
          if (v != ' ') {
            rect(
              x,
              y + 1,
              1,
              1,
              v == 'e' && y == 9 && t > .94 ? skin : palette[v]!,
            );
          }
        }
      }
      rect(11, 13, 3, 1, ink);
      if (wear['Topi'] == 'Baret stroberi') {
        rect(4, 3, 16, 3, Colors.redAccent);
        rect(6, 1, 12, 3, Colors.redAccent);
        rect(11, 0, 2, 1, mint);
        rect(8, 2, 3, 1, paper);
      }
      if (wear['Topi'] == 'Mahkota surya') {
        rect(6, 3, 12, 3, gold);
        for (final x in [6, 11, 16]) {
          rect(x, 1, 2, 3, gold);
        }
        rect(11, 4, 2, 2, Colors.redAccent);
      }
      if (wear['Aksesori'] == 'Kacamata') {
        rect(4, 10, 16, 1, ink);
        for (final x in [5, 14]) {
          rect(x, 10, 5, 3, ink);
          rect(x + 1, 10, 1, 1, paper);
        }
      }
      if (wear['Aksesori'] == 'Syal') {
        rect(6, 15, 12, 2, Colors.redAccent);
        rect(14, 16, 2, 4, Colors.redAccent);
      }
      return;
    }
    if (kind == 'frame') {
      if (wear['Bingkai'] != null) {
        final c = wear['Bingkai'] == 'Emas' ? gold : mint;
        for (final x in [0, 20]) {
          for (final y in [0, 20]) {
            rect(x, y == 0 ? 0 : 23, 4, 1, c);
            rect(x == 0 ? 0 : 23, y, 1, 4, c);
          }
        }
      }
      if (wear['Efek'] != null) {
        for (int i = 0; i < 6; i++) {
          final a = 2 * pi * (i / 6 + t);
          shine(
            (12 + 10 * cos(a)).round(),
            (12 + 10 * sin(a)).round(),
            wear['Efek'] == 'Bintang' ? gold : accents[1],
          );
        }
      }
      return;
    }
    final game = Game.values.byName(kind), c = accents[game.index];
    void tile(int x, int y, int width, int height, Color color) {
      rect(x, y + 1, width, height, ink);
      rect(x, y, width, height, color);
      rect(x + 1, y, width - 2, 1, Color.lerp(color, paper, .5)!);
    }

    switch (game) {
      case Game.math:
        tile(4, 1, 16, 21, c);
        rect(6, 4, 12, 5, ink);
        rect(14, 5, 2, 3, mint);
        for (int i = 0; i < 9; i++) {
          rect(
            7 + 4 * (i % 3),
            11 + 3 * (i ~/ 3),
            3,
            2,
            i == 8 ? Colors.redAccent : panel,
          );
        }
      case Game.color:
      case Game.sudoku:
        for (int i = 0; i < 9; i++) {
          int x = 2 + 7 * (i % 3), y = 2 + 7 * (i ~/ 3);
          tile(
            x,
            y,
            6,
            6,
            game == Game.color
                ? accents[(i * 3) % 7]
                : [1, 5, 6].contains(i)
                ? paper
                : c,
          );
          if (game == Game.sudoku && i.isEven) {
            rect(x + 2, y + 1, 2, 4, ink);
          }
        }
      case Game.maze:
        tile(2, 2, 20, 19, c);
        rect(2, 5, 14, 2, ink);
        rect(14, 5, 2, 6, ink);
        rect(6, 9, 10, 2, ink);
        rect(6, 9, 2, 9, ink);
        rect(11, 14, 11, 2, ink);
        rect(10, 16, 2, 5, ink);
        rect(18, 6, 2, 8, ink);
        rect(17, 17, 3, 3, Colors.redAccent);
      case Game.guess:
        tile(2, 3, 20, 15, c);
        rect(5, 17, 5, 4, c);
        rect(9, 5, 6, 2, ink);
        rect(14, 7, 2, 3, ink);
        rect(11, 9, 4, 2, ink);
        rect(11, 11, 2, 1, ink);
        rect(11, 14, 2, 2, ink);
      case Game.vocab:
        tile(2, 5, 20, 15, c);
        tile(3, 3, 8, 15, paper);
        tile(13, 3, 8, 15, paper);
        for (int y = 6; y <= 14; y += 3) {
          rect(4, y, 6, 1, panel);
          rect(14, y, 5, 1, panel);
        }
      case Game.chain:
        for (int i = 0; i < 2; i++) {
          int a = 2 + i * 8;
          tile(a, a, 12, 11, i == 0 ? c : mint);
          rect(a + 3, a + 3, 6, 5, ink);
        }
        rect(8, 9, 8, 4, paper);
    }
  }
}
