part of 'art.dart';

class Orbit extends CustomPainter {
  final String? banner;
  const Orbit([this.banner]);

  @override
  bool shouldRepaint(Orbit old) => banner != old.banner;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final tint = switch (banner) {
      'Samudra' => const Color(0xff88aebd),
      'Senja' => const Color(0xffc4a6a1),
      _ => line,
    };
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(.96, -.7),
          radius: 1.55,
          colors: [Color.lerp(tint, graphite, .38)!, graphite, ink],
          stops: const [0, .58, 1],
        ).createShader(rect),
    );
    final rng = Random(19);
    for (int i = 0; i < 100; i++) {
      final point = Offset(
        size.width * rng.nextDouble(),
        size.height * rng.nextDouble(),
      );
      canvas.drawCircle(
        point,
        rng.nextDouble() * .85,
        Paint()..color = panel.withValues(alpha: .12 + rng.nextDouble() * .46),
      );
    }
    final r = min(size.height * .47, size.width * .16);
    canvas.save();
    canvas.translate(size.width - r * .99, size.height * .54);
    canvas.scale(r);
    canvas.rotate(-.43);
    for (final a in [1.8, 2.3, 2.65, 3.9]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: a * 2, height: a * 1.1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .01
          ..color = Colors.white24,
      );
    }

    void ring(bool front) {
      for (final (width, thickness, opacity) in [
        (1.29, .022, .5),
        (1.46, .12, .95),
        (1.58, .046, .8),
        (1.7, .013, .9),
      ]) {
        final bounds = Rect.fromCenter(
          center: Offset.zero,
          width: 2 * width,
          height: width * .5,
        );
        canvas.drawArc(
          bounds,
          front ? 0 : pi,
          pi,
          false,
          Paint()
            ..shader = LinearGradient(
              colors: [
                steel,
                tint,
                panel,
                tint,
                soft,
              ].map((e) => e.withValues(alpha: opacity)).toList(),
            ).createShader(bounds)
            ..style = PaintingStyle.stroke
            ..strokeWidth = thickness,
        );
      }
    }

    ring(false);
    final planet = Rect.fromCircle(center: Offset.zero, radius: 1);
    canvas.drawCircle(
      Offset.zero,
      1,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.32, -.87),
          radius: .94,
          colors: [panel, tint, steel, graphite, ink, soft],
          stops: const [0, .26, .49, .68, .84, 1],
        ).createShader(planet),
    );
    canvas.save();
    canvas.clipPath(Path()..addOval(planet));
    for (int i = 0; i < 64; i++) {
      final y = rng.nextDouble() * 2 - 1;
      canvas.drawArc(
        Rect.fromLTWH(-1.28, y - .51, 2.56, .68),
        0,
        pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .002 + rng.nextDouble() * .035
          ..color = (i.isEven ? ink : panel).withValues(
            alpha: .025 + rng.nextDouble() * .07,
          ),
      );
    }
    canvas.restore();
    ring(true);
    canvas.drawCircle(
      const Offset(-1.23, -.91),
      .13,
      Paint()
        ..shader =
            const RadialGradient(
              center: Alignment(-.45, -.65),
              radius: .79,
              colors: [panel, steel, ink],
            ).createShader(
              Rect.fromCircle(center: const Offset(-1.23, -.91), radius: .13),
            ),
    );
    canvas.restore();
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x22171a21), Color(0x80171a21), Color(0x00171a21)],
          stops: [0, .59, .78],
        ).createShader(rect),
    );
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
    circle(50, 50, 45, soft);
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
    plate(50, 82, 30, 5, 3, _metal);
    for (final x in [15.0, 85.0]) {
      plate(x, 50, 13, 22, 7, _metal);
    }
    plate(50, 47, 69, 60, 29, _metal);
    plate(50, 50, 60, 38, 20, _carbon);
    plate(
      50,
      51,
      55,
      32,
      16,
      const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [graphite, Color(0xff08090e), ink],
      ),
    );
    final blink = t > .95 ? 2.0 : 13.0;
    for (final x in [39.0, 61.0]) {
      plate(x, 51, 6, blink, 3, const LinearGradient(colors: [panel, silver]));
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
