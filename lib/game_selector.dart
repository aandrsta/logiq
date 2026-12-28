import 'dart:math';

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'art.dart';
import 'catalog.dart';
import 'games.dart';

class GameSelector extends StatelessWidget {
  final List<Game> games;
  final Game value;
  final double height;
  final Round? saved;
  final ValueChanged<Game> select;
  final VoidCallback open;
  final VoidCallback? resume;
  final bool haptic;
  const GameSelector({
    super.key,
    required this.games,
    required this.value,
    required this.height,
    required this.saved,
    required this.select,
    required this.open,
    required this.resume,
    required this.haptic,
  });
  @override
  Widget build(BuildContext context) {
    final index = games.indexOf(value), count = games.length;
    final large = MediaQuery.textScalerOf(context).scale(16) > 20;
    final compact = height < 500 || large;
    final double display =
        (height - (large ? 410 : 280) - (saved == null ? 0 : 106)).clamp(
          compact ? 94.0 : 132.0,
          compact ? 150.0 : 292.0,
        );
    final space = compact ? 8.0 : 18.0;
    final resumeLabel = 'Lanjutkan · ${value.title}';
    void choose(int next) {
      if (haptic) HapticFeedback.selectionClick();
      select(games[next]);
    }

    void step(int n) => choose((index + n) % count);
    Widget arrow(int direction) => SizedBox.square(
      dimension: 52,
      child: OutlinedButton(
        style: const ButtonStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.zero),
        ),
        onPressed: count > 1 ? () => step(direction) : null,
        child: Icon(
          direction < 0 ? Icons.arrow_left : Icons.arrow_right,
          size: 42,
          semanticLabel: direction < 0 ? 'Game sebelumnya' : 'Game berikutnya',
        ),
      ),
    );
    final name = Text(
      value.title,
      style: heading.copyWith(fontSize: compact ? 28 : 36, letterSpacing: -1.1),
    );
    final cover = Display(
      padding: const EdgeInsets.fromLTRB(16, 14, 19, 14),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                '${(index + 1).toString().padLeft(2, '0')} / ${count.toString().padLeft(2, '0')}',
                style: counter,
              ),
              if (saved != null) const Icon(Icons.bookmark, size: 19),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  value.category,
                  textAlign: TextAlign.end,
                  style: label.copyWith(color: ink, fontSize: 15),
                ),
              ),
            ],
          ),
          CustomPaint(
            painter: const _ScreenMarks(),
            child: SizedBox(
              width: double.infinity,
              height: display - 54,
              child: Center(
                child: AnimatedSwitcher(
                  duration: motion(context, 90),
                  child: GameIcon(
                    value,
                    key: ValueKey(value),
                    size: min(188, display - 54),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    final play = FilledButton.icon(
      style: const ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(48, 62)),
      ),
      onPressed: resume ?? open,
      icon: const Icon(Icons.play_arrow_rounded, size: 30),
      label: Text(
        saved == null
            ? 'Main'
            : MediaQuery.sizeOf(context).width < 390 || large
            ? 'Lanjutkan'
            : resumeLabel,
        semanticsLabel: saved == null ? null : resumeLabel,
        textAlign: TextAlign.center,
        style: heading.copyWith(fontSize: saved == null ? 23 : 18),
      ),
    );
    final random = Tooltip(
      message: 'Pilih game acak',
      child: OutlinedButton(
        onPressed: count <= 1
            ? null
            : () => step(1 + Random().nextInt(count - 1)),
        style: const ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size(72, 62)),
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          ),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.shuffle, size: 23),
            Text('Acak', style: TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: space),
        Semantics(
          container: true,
          button: true,
          label: 'Buka ${value.title}. ${value.tagline}',
          onTap: open,
          excludeSemantics: true,
          child: InkWell(
            enableFeedback:
                Theme.of(context).listTileTheme.enableFeedback ?? false,
            onTap: open,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: double.infinity, child: cover),
                SizedBox(height: space),
                name,
                Text(
                  value.tagline,
                  style: const TextStyle(
                    fontSize: 17,
                    height: 1.4,
                    color: soft,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: space),
        Row(
          children: [
            Tooltip(message: 'Game sebelumnya', child: arrow(-1)),
            const SizedBox(width: 8),
            Expanded(
              child: _Tuner(
                key: ValueKey(games.first),
                index: index,
                count: count,
                games: games,
                select: choose,
                step: step,
              ),
            ),
            const SizedBox(width: 8),
            Tooltip(message: 'Game berikutnya', child: arrow(1)),
          ],
        ),
        SizedBox(height: space),
        if (saved != null) ...[
          Text(
            'Tersimpan · ${value.levels[saved!.level]} · ${saved!.progress}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
        ],
        Row(
          children: [
            Expanded(child: play),
            const SizedBox(width: 10),
            random,
          ],
        ),
        if (saved != null) ...[
          TextButton(onPressed: open, child: const Text('Pilih tingkat lain')),
          const Text(
            'Simpan lagi sebelum keluar.',
            textAlign: TextAlign.center,
            style: label,
          ),
        ] else if (!compact && height > 590) ...[
          const SizedBox(height: 26),
          const CustomPaint(size: Size.fromHeight(32), painter: _Grille()),
        ],
      ],
    );
  }
}

class _ScreenMarks extends CustomPainter {
  const _ScreenMarks();
  @override
  bool shouldRepaint(_ScreenMarks old) => false;
  @override
  void paint(Canvas c, Size s) {
    if (s.height < 90) return;
    final p = Paint()
      ..color = const Color(0x70192f30)
      ..strokeWidth = 1.5;
    for (int side = 0; side < 2; side++) {
      c.save();
      if (side == 1) {
        c.translate(s.width, 0);
        c.scale(-1, 1);
      }
      for (int i = -4; i <= 4; i++) {
        final y = s.height / 2 + 8 * i;
        c.drawLine(
          Offset(1, y),
          Offset(
            i == 0
                ? 14
                : i.isEven
                ? 9
                : 5,
            y,
          ),
          p,
        );
      }
      c.restore();
    }
  }
}

class _Grille extends CustomPainter {
  const _Grille();
  @override
  bool shouldRepaint(_Grille old) => false;
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..strokeCap = StrokeCap.round;
    for (int i = -4; i <= 4; i++) {
      final top = Offset(s.width / 2 + i * 12 + 4, 5);
      final end = top + const Offset(-8, 22);
      c.drawLine(
        top,
        end + const Offset(0, 1),
        p
          ..color = panel
          ..strokeWidth = 6,
      );
      c.drawLine(
        top,
        end,
        p
          ..color = steel
          ..strokeWidth = 5,
      );
      c.drawLine(
        top,
        end - const Offset(0, 1),
        p
          ..color = soft
          ..strokeWidth = 3,
      );
    }
  }
}

class _Tuner extends StatefulWidget {
  final int index, count;
  final List<Game> games;
  final ValueChanged<int> select, step;
  const _Tuner({
    super.key,
    required this.index,
    required this.count,
    required this.games,
    required this.select,
    required this.step,
  });
  @override
  State<_Tuner> createState() => _TunerState();
}

class _TunerState extends State<_Tuner> {
  double travel = 0;
  int start = 0, last = 0;
  bool wrap = false;
  @override
  void didUpdateWidget(_Tuner old) {
    super.didUpdateWidget(old);
    wrap = (widget.index - old.index).abs() > 1;
  }

  @override
  Widget build(BuildContext context) {
    final index = widget.index;
    final n = widget.count;
    return Semantics(
      container: true,
      label: 'Pilih permainan',
      value: '${widget.games[index].title}, ${index + 1} dari $n',
      increasedValue: widget.games[(index + 1) % n].title,
      decreasedValue: widget.games[(index - 1) % n].title,
      liveRegion: true,
      onIncrease: () => widget.step(1),
      onDecrease: () => widget.step(-1),
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
              widget.step(-1),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
              widget.step(1),
        },
        child: Focus(
          child: Builder(
            builder: (context) => GestureDetector(
              key: const ValueKey('rel'),
              behavior: HitTestBehavior.opaque,
              dragStartBehavior: DragStartBehavior.down,
              onHorizontalDragStart: (_) {
                travel = 0;
                start = last = index;
              },
              onHorizontalDragUpdate: (event) {
                travel += event.delta.dx;
                // The same thumb movement steps once even in a two-game filter.
                final next = (start + (travel / 24).round()).clamp(0, n - 1);
                if (next != last) {
                  last = next;
                  widget.select(next);
                }
              },
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: index.toDouble()),
                duration: motion(context, wrap ? 0 : 110),
                curve: Curves.easeOutCubic,
                builder: (context, position, _) => CustomPaint(
                  size: const Size(double.infinity, 56),
                  painter: _Scale(position, n, Focus.of(context).hasFocus),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Scale extends CustomPainter {
  final double index;
  final int count;
  final bool focus;
  const _Scale(this.index, this.count, this.focus);
  @override
  bool shouldRepaint(_Scale old) =>
      index != old.index || count != old.count || focus != old.focus;
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = ink
      ..strokeWidth = 2;
    if (focus) {
      c.drawRect(
        Offset.zero & s,
        Paint()
          ..color = blue
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );
    }
    final pitch = (s.width - 16) / max(count - 1, 1);
    c.drawLine(const Offset(8, 28), Offset(s.width - 8, 28), p);
    for (int i = 0; i < count; i++) {
      final x = 8 + pitch * i;
      c.drawLine(Offset(x, 18), Offset(x, 38), p);
      if (i < count - 1 && pitch > 14) {
        c.drawLine(
          Offset(x + pitch / 2, 25),
          Offset(x + pitch / 2, 31),
          p..strokeWidth = 1,
        );
      }
      p.strokeWidth = 2;
    }
    final x = 8 + pitch * index;
    final r = RRect.fromRectAndRadius(
      Rect.fromLTWH(x - 3, 10, 6, 36),
      const Radius.circular(3),
    );
    c.drawRRect(r.shift(const Offset(1, 2)), p..color = ink);
    c.drawRRect(r, p..color = brick);
    c.drawRRect(r.deflate(1), p..color = pumpkin);
  }
}
