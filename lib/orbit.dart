part of 'art.dart';

class Orbit extends CustomPainter {
  final String? banner;
  const Orbit([this.banner]);

  @override
  bool shouldRepaint(Orbit old) => banner != old.banner;
  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final colors = switch (banner) {
      'Samudra' => [const Color(0xff8acdc4), blue, ink],
      'Senja' => [const Color(0xffffd687), pumpkin, warning],
      _ => [lcd, const Color(0xff8da889), leaf],
    };
    canvas.drawRect(bounds, Paint()..color = colors.first);
    canvas.drawCircle(
      Offset(size.width * .75, size.height * .26),
      size.shortestSide * .15,
      Paint()..color = panel,
    );
    for (int i = 1; i <= 2; i++) {
      final h = size.height * (.34 + .19 * i);
      final path = Path()
        ..moveTo(0, h)
        ..quadraticBezierTo(
          size.width * .35,
          h - size.height * .27,
          size.width,
          h,
        )
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(path, Paint()..color = colors[i]);
    }
  }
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
                        CustomPaint(painter: Pilot(widget.wear)),
                  ),
                ),
              ),
        builder: (context, child) => CustomPaint(
          painter: child == null ? Pilot(widget.wear, clock.value) : null,
          foregroundPainter: Pilot(widget.wear, clock.value, true),
          child: child,
        ),
      ),
    );
  }
}

class Pilot extends CustomPainter {
  final Data wear;
  final double t;
  final bool frame;
  const Pilot(this.wear, [this.t = 0, this.frame = false]);
  @override
  bool shouldRepaint(Pilot old) =>
      old.wear != wear || t != old.t || old.frame != frame;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 100);
    const center = Offset(50, 50);
    final paint = Paint();
    void circle(double x, double y, double r, Color c) =>
        canvas.drawCircle(Offset(x, y), r, paint..color = c);
    void lineTo(Offset a, Offset b, Color c, double w) => canvas.drawLine(
      a,
      b,
      Paint()
        ..color = c
        ..strokeCap = StrokeCap.round
        ..strokeWidth = w,
    );
    void plate(double x, double y, double w, double h, double r, Gradient g) {
      final rect = Rect.fromCenter(center: Offset(x, y), width: w, height: h);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(r)),
        Paint()..shader = g.createShader(rect),
      );
    }

    if (frame) {
      final trim = switch (wear['Bingkai']) {
        'Emas' => const Color(0xffe7cea3),
        'Aurora' => const Color(0xffb8e7e6),
        _ => Colors.white38,
      };
      canvas.drawCircle(
        center,
        45,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = wear['Bingkai'] == null ? 1 : 4
          ..color = trim,
      );
      if (wear['Efek'] != null) {
        for (int i = 0; i < 6; i++) {
          final a = pi * 2 * (i / 6 + t),
              d = Offset(50 + 45 * cos(a), 50 + 45 * sin(a));
          if (wear['Efek'] == 'Bintang') {
            lineTo(d - const Offset(4, 0), d + const Offset(4, 0), panel, 2);
            lineTo(d - const Offset(0, 4), d + const Offset(0, 4), panel, 2);
          } else {
            circle(d.dx, d.dy, 4, const Color(0xffffcddd));
          }
        }
      }
      return;
    }

    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: 44)),
    );
    final suit = switch (wear['Baju']) {
      'Jaket sakura' => const Color(0xffd598ab),
      'Hoodie laut' => const Color(0xff6290b3),
      _ => silver,
    };
    plate(
      50,
      95,
      70,
      52,
      24,
      LinearGradient(colors: [suit, panel, suit, soft]),
    );
    plate(50, 81, 42, 20, 10, _carbon);
    for (int i = 0; i < 3; i++) {
      lineTo(
        Offset(39 + i * 8, 85),
        Offset(44 + i * 8, 79),
        [pumpkin, honey, lcd][i],
        4,
      );
    }
    for (final x in [15.0, 85.0]) {
      plate(x, 50, 13, 22, 7, _metal);
    }
    plate(50, 47, 75, 60, 13, _metal);
    plate(50, 50, 63, 38, 10, _carbon);
    plate(
      50,
      51,
      55,
      32,
      8,
      const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [graphite, Color(0xff08090e), ink],
      ),
    );
    final blink = t > .95 ? 2.0 : 13.0;
    for (final x in [39.0, 61.0]) {
      plate(x, 51, 6, blink, 3, const LinearGradient(colors: [panel, honey]));
      if (wear['Aksesori'] == 'Kacamata') {
        canvas.drawCircle(
          Offset(x, 51),
          11,
          Paint()
            ..color = silver
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
      }
    }
    if (wear['Rambut'] != null) {
      canvas.drawPath(
        Path()
          ..moveTo(22, 39)
          ..quadraticBezierTo(19, 12, 55, 17)
          ..quadraticBezierTo(72, 16, 77, 35)
          ..quadraticBezierTo(66, 34, 57, 27)
          ..lineTo(61, 38)
          ..lineTo(46, 30)
          ..quadraticBezierTo(42, 37, 22, 39),
        paint
          ..color = wear['Rambut'] == 'Jeruk'
              ? const Color(0xffdfa16a)
              : const Color(0xffbba7e6),
      );
    }
    if (wear['Aksesori'] == 'Syal') {
      lineTo(
        const Offset(66, 77),
        const Offset(75, 95),
        const Color(0xffa04259),
        10,
      );
      lineTo(
        const Offset(29, 76),
        const Offset(70, 76),
        const Color(0xffcf6879),
        10,
      );
    }
    canvas.restore();
    if (wear['Topi'] == 'Baret stroberi') {
      canvas.save();
      canvas.translate(47, 19);
      canvas.rotate(-.16);
      plate(
        0,
        0,
        60,
        23,
        12,
        const LinearGradient(colors: [Color(0xfff296a3), Color(0xff9b3545)]),
      );
      lineTo(const Offset(0, -10), const Offset(2, -15), soft, 4);
      canvas.restore();
    } else if (wear['Topi'] == 'Mahkota surya') {
      canvas.drawPath(
        Path()
          ..moveTo(30, 25)
          ..lineTo(25, 4)
          ..lineTo(41, 15)
          ..lineTo(50, 1)
          ..lineTo(59, 15)
          ..lineTo(75, 4)
          ..lineTo(70, 25)
          ..close(),
        paint..color = const Color(0xffe5c283),
      );
      circle(50, 18, 3, panel);
    }
  }
}
