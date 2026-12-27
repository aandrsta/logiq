import 'dart:math';

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:material_ui/material_ui.dart';

import 'art.dart';
import 'catalog.dart';
import 'games.dart';

/// Game selection stays with Home when switching views, tabs or filters.
class GameSelector extends StatelessWidget {
  final List<Game> games;
  final Game value;
  final Set<String> saved;
  final ValueChanged<Game> select;
  final VoidCallback open;
  final VoidCallback? resume;
  final double height;

  const GameSelector({
    required this.games,
    required this.value,
    required this.saved,
    required this.select,
    required this.open,
    required this.resume,
    required this.height,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final index = games.indexOf(value);
    final scaled = MediaQuery.textScalerOf(context).scale(16) > 20;
    void step(int n) => select(games[(index + n) % games.length]);
    final controls = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Game sebelumnya',
              onPressed: () => step(-1),
              icon: const Icon(Icons.chevron_left_rounded, size: 32),
            ),
            Expanded(
              child: Semantics(
                button: true,
                liveRegion: true,
                child: InkWell(
                  onTap: open,
                  borderRadius: controlRadius,
                  child: Column(
                    children: [
                      Text(
                        value.title,
                        textAlign: TextAlign.center,
                        style: heading.copyWith(
                          fontSize: 32,
                          letterSpacing: -1.15,
                          height: 1.12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        value.tagline,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: soft, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Game berikutnya',
              onPressed: () => step(1),
              icon: const Icon(Icons.chevron_right_rounded, size: 32),
            ),
          ],
        ),
        SizedBox(height: height < 550 ? 16 : 28),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 58),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
                onPressed: resume ?? open,
                icon: const Icon(Icons.play_arrow_rounded, size: 26),
                label: Text(
                  resume == null ? 'Main' : 'Lanjutkan · ${value.title}',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              style: IconButton.styleFrom(
                backgroundColor: panel,
                side: const BorderSide(color: line),
                fixedSize: const Size.square(58),
              ),
              tooltip: 'Pilih game acak',
              icon: const Icon(Icons.shuffle_rounded),
              onPressed: () => step(1 + Random().nextInt(games.length - 1)),
            ),
          ],
        ),
        if (resume != null)
          TextButton(onPressed: open, child: const Text('Pilih tingkat lain')),
      ],
    );

    Widget wheel(double size) => SizedBox.square(
      dimension: size,
      child: _Wheel(
        key: ValueKey((games.first, games.length)),
        games: games,
        index: index,
        saved: saved,
        select: (i) => select(games[i]),
        open: open,
      ),
    );

    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth >= 600) {
          final side = min(
            box.maxWidth * .49,
            (height - 34).clamp(260.0, 400.0),
          );
          return Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Row(
              children: [
                wheel(side),
                const SizedBox(width: 24),
                Expanded(child: controls),
              ],
            ),
          );
        }
        final space = height - (scaled ? 230 : 184) - (resume == null ? 0 : 48);
        final side = min(box.maxWidth, space.clamp(260.0, 430.0));
        final gap = ((space - side) / 3).clamp(10.0, 56.0);
        return Column(
          children: [
            SizedBox(height: gap),
            wheel(side),
            SizedBox(height: gap + 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: controls,
            ),
          ],
        );
      },
    );
  }
}

class _Wheel extends StatefulWidget {
  final List<Game> games;
  final int index;
  final Set<String> saved;
  final ValueChanged<int> select;
  final VoidCallback open;

  const _Wheel({
    super.key,
    required this.games,
    required this.index,
    required this.saved,
    required this.select,
    required this.open,
  });
  @override
  State<_Wheel> createState() => _WheelState();
}

class _WheelState extends State<_Wheel> with SingleTickerProviderStateMixin {
  late final rotation = AnimationController.unbounded(
    vsync: this,
    value: widget.index.toDouble(),
  );
  double get sector => 2 * pi / widget.games.length;

  @override
  void dispose() {
    rotation.dispose();
    super.dispose();
  }

  // Keep the shortest arc through the 12 o'clock seam.
  void alignTo(int index) {
    final n = widget.games.length;
    final end = index + n * ((rotation.value - index) / n).roundToDouble();
    if (MediaQuery.disableAnimationsOf(context)) {
      rotation.value = end;
    } else {
      rotation.animateTo(
        end,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void didUpdateWidget(_Wheel old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) alignTo(widget.index);
  }

  void settle() {
    final next = rotation.value.round() % widget.games.length;
    if (next == widget.index) {
      alignTo(next);
    } else {
      widget.select(next);
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final side = box.maxWidth, center = Offset(side / 2, side / 2);
      final n = widget.games.length;
      final current = widget.games[widget.index];
      final target = max(48.0, side * .162);
      return Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: RepaintBoundary(child: CustomPaint(painter: _Face(n))),
          ),
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              dragStartBehavior: DragStartBehavior.down,
              onPanStart: (_) => rotation.stop(),
              onPanUpdate: (event) {
                final here = event.localPosition - center;
                if (here.distance < side * .22) return;
                final before = here - event.delta;
                final delta = here.direction - before.direction;
                rotation.value -= atan2(sin(delta), cos(delta)) / sector;
              },
              onPanEnd: (_) => settle(),
              onPanCancel: settle,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  for (final (i, g) in widget.games.indexed)
                    AnimatedBuilder(
                      animation: rotation,
                      builder: (_, child) => Transform.translate(
                        offset: Offset.fromDirection(
                          (i - rotation.value) * sector - pi / 2,
                          side * .407,
                        ),
                        child: child,
                      ),
                      child: Semantics(
                        label:
                            '${g.title}${widget.saved.contains(g.name) ? ', tersimpan' : ''}',
                        button: true,
                        selected: i == widget.index,
                        child: GestureDetector(
                          key: ValueKey('dial-${g.name}'),
                          behavior: HitTestBehavior.opaque,
                          onTap: i == widget.index
                              ? widget.open
                              : () => widget.select(i),
                          child: SizedBox.square(
                            dimension: target,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                GameIcon(g, size: side * .137),
                                if (widget.saved.contains(g.name))
                                  const Positioned(
                                    right: 1,
                                    bottom: 2,
                                    child: Icon(
                                      Icons.bookmark_rounded,
                                      size: 14,
                                      color: ink,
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
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.open,
            dragStartBehavior: DragStartBehavior.down,
            onHorizontalDragUpdate: (event) =>
                rotation.value -= event.delta.dx / (side * .34),
            onHorizontalDragEnd: (_) => settle(),
            onHorizontalDragCancel: settle,
            child: Semantics(
              button: true,
              label: 'Buka ${current.title}',
              onIncrease: () => widget.select((widget.index + 1) % n),
              onDecrease: () => widget.select((widget.index - 1) % n),
              child: SizedBox.square(
                dimension: side * .484,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: const Alignment(0, -.83),
                      child: Text(
                        '${(widget.index + 1).toString().padLeft(2, '0')}  /  ${n.toString().padLeft(2, '0')}',
                        textScaler: TextScaler.noScaling,
                        style: label.copyWith(
                          color: silver,
                          fontSize: side * .032,
                          letterSpacing: 1.4,
                        ),
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 200),
                      transitionBuilder: (child, a) =>
                          ScaleTransition(scale: a, child: child),
                      child: GameIcon(
                        current,
                        key: ValueKey(current),
                        size: side * .33,
                      ),
                    ),
                    Align(
                      alignment: const Alignment(0, .81),
                      child: Text(
                        current.category.toUpperCase(),
                        textScaler: TextScaler.noScaling,
                        style: label.copyWith(
                          color: panel,
                          fontSize: side * .033,
                          letterSpacing: 1.7,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

// Concentric machined edges and a recessed glass center, in 360 logical units.
class _Face extends CustomPainter {
  final int count;
  const _Face(this.count);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 360);
    canvas.translate(180, 180);
    const c = Offset.zero;
    Rect disk(double r) => Rect.fromCircle(center: c, radius: r);
    void coat(double r, Gradient g) =>
        canvas.drawCircle(c, r, Paint()..shader = g.createShader(disk(r)));
    void edge(double r, Color color, [double width = 1]) => canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = color
        ..strokeWidth = width,
    );
    const metal = SweepGradient(
      colors: [steel, panel, line, steel, panel, silver, soft, paper, steel],
      stops: [0, .13, .23, .4, .51, .66, .76, .89, 1],
    );
    const top = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [panel, Color(0xffd3d9e2), paper],
    );
    canvas.drawShadow(
      Path()..addOval(disk(171)),
      const Color(0xff566375),
      10,
      false,
    );
    coat(177, metal);
    coat(174, top);
    edge(173, panel);
    edge(169, const Color(0x228190a3));
    edge(121, Colors.white70, 1.4);
    edge(119, Colors.black12);
    for (int i = 0; i < count; i++) {
      canvas.save();
      canvas.rotate((i + .5) * pi * 2 / count);
      canvas.drawLine(
        const Offset(0, -161),
        const Offset(0, -131),
        Paint()
          ..color = Colors.black12
          ..strokeWidth = .85,
      );
      canvas.restore();
    }
    // The illuminated recess is fixed while the game symbols rotate.
    canvas.save();
    canvas.translate(0, -146.5);
    coat(29, metal);
    coat(
      27,
      const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [silver, panel],
      ),
    );
    edge(25.5, panel);
    canvas.restore();
    coat(116, metal);
    coat(
      113,
      const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xff858e9a), silver, panel],
      ),
    );
    coat(111, top);
    for (int i = 0; i < 120; i++) {
      canvas.save();
      canvas.rotate(i * pi / 60);
      canvas.drawLine(
        const Offset(0, -109),
        Offset(0, i % 5 == 0 ? -101 : -105),
        Paint()
          ..strokeWidth = i % 5 == 0 ? 1.5 : .75
          ..color = i % 5 == 0 ? graphite : steel,
      );
      canvas.restore();
    }
    canvas.drawPath(
      Path()
        ..moveTo(-5, -112)
        ..lineTo(0, -119)
        ..lineTo(5, -112)
        ..close(),
      Paint()..color = ink,
    );
    coat(98, metal);
    edge(97, panel);
    edge(95, soft, 2);
    coat(
      94,
      const RadialGradient(
        center: Alignment(-.38, -.65),
        radius: .84,
        colors: [Color(0xff515965), Color(0xff232730), Color(0xff0d1015)],
      ),
    );
    edge(89, Colors.white12);
    edge(87, Colors.black38);
  }

  @override
  bool shouldRepaint(_Face old) => count != old.count;
}
