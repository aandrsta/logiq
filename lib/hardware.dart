part of 'art.dart';

Duration motion(BuildContext context, int ms) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: ms);

// Keep the hit rectangle fixed as the keycap travels inside the housing.
ButtonStyle keyStyle({
  Color face = panel,
  bool selected = false,
  bool? feedback,
}) => ButtonStyle(
  enableFeedback: feedback,
  shape: const WidgetStatePropertyAll(controlShape),
  minimumSize: const WidgetStatePropertyAll(Size(48, 52)),
  elevation: const WidgetStatePropertyAll(0),
  backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
  overlayColor: const WidgetStatePropertyAll(Colors.transparent),
  side: const WidgetStatePropertyAll(BorderSide.none),
  foregroundColor: WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.disabled)
        ? soft
        : face == ink
        ? panel
        : ink,
  ),
  textStyle: const WidgetStatePropertyAll(
    TextStyle(
      fontFamily: 'Plex',
      fontWeight: FontWeight.w700,
      fontSize: 16,
      height: 1.24,
    ),
  ),
  padding: const WidgetStatePropertyAll(
    EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  ),
  backgroundBuilder: (context, states, child) => Keycap(
    face: face,
    down: selected || states.contains(WidgetState.pressed),
    focused: states.contains(WidgetState.focused),
    disabled: states.contains(WidgetState.disabled),
    child: child!,
  ),
);

class Keycap extends StatelessWidget {
  final Color face;
  final bool down, focused, disabled;
  final Widget child;
  const Keycap({
    super.key,
    this.face = panel,
    this.down = false,
    this.focused = false,
    this.disabled = false,
    required this.child,
  });
  @override
  Widget build(BuildContext context) {
    final c = disabled ? silver : face;
    final dark = c == ink;
    final edge = focused
        ? (dark ? honey : blue)
        : disabled
        ? line
        : dark
        ? const Color(0xff0c1c1d)
        : const Color(0xff776b50);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: disabled ? line : const Color(0xff39392e),
        borderRadius: controlRadius,
      ),
      child: AnimatedPadding(
        duration: motion(context, down ? 45 : 85),
        curve: Curves.easeOutCubic,
        padding: disabled
            ? EdgeInsets.zero
            : EdgeInsets.only(top: down ? 2 : 0, bottom: down ? 1 : 3),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: controlRadius,
            border: Border.all(color: edge, width: focused ? 2.5 : 1),
            gradient: LinearGradient(
              begin: const Alignment(-.25, -1),
              end: Alignment.bottomCenter,
              colors: [
                Color.lerp(c, Colors.white, dark ? 0.12 : .4)!,
                c,
                Color.lerp(c, ink, down ? 0.14 : .085)!,
              ],
              stops: const [0, .3, 1],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: dark ? Colors.white10 : Colors.white54,
                  width: .75,
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class Stripes extends StatelessWidget {
  final double width;
  const Stripes({super.key, this.width = 34});
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(width, width * .58), painter: const _Bands());
}

class _Bands extends CustomPainter {
  const _Bands();
  @override
  bool shouldRepaint(_Bands old) => false;
  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 32, s.height / 18);
    for (final (i, color) in [brick, honey, ink].indexed) {
      final x = i * 9.0;
      c.drawPath(
        Path()
          ..moveTo(x, 18)
          ..lineTo(x + 7, 0)
          ..lineTo(x + 14, 0)
          ..lineTo(x + 7, 18)
          ..close(),
        Paint()..color = color,
      );
    }
  }
}

class Brand extends StatelessWidget {
  const Brand({super.key});
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Logiq',
    header: true,
    excludeSemantics: true,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Stripes(width: 45),
          const SizedBox(width: 7),
          Text(
            'LOGIQ',
            style: heading.copyWith(
              fontSize: 35,
              letterSpacing: -1.9,
              color: ink,
            ),
          ),
        ],
      ),
    ),
  );
}

class Led extends StatelessWidget {
  const Led({super.key});
  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 10,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: brick),
      gradient: const RadialGradient(
        center: Alignment(-.25, -.25),
        colors: [panel, honey, pumpkin],
      ),
      boxShadow: const [BoxShadow(color: Color(0x66f78736), blurRadius: 4)],
    ),
  );
}

class Display extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const Display({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    super.key,
  });
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: const _Bezel(),
    child: Padding(
      padding: padding,
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: ink),
        child: child,
      ),
    ),
  );
}

class _Bezel extends CustomPainter {
  const _Bezel();
  @override
  bool shouldRepaint(_Bezel old) => false;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final cut = min(18.0, min(w, h) * .2);
    Path rim(double p) => Path()
      ..moveTo(p, 9)
      ..quadraticBezierTo(p, p, 9, p)
      ..lineTo(w - cut - p * .45, p)
      ..lineTo(w - p, cut + p * .45)
      ..lineTo(w - p, h - 9)
      ..quadraticBezierTo(w - p, h - p, w - 9, h - p)
      ..lineTo(9, h - p)
      ..quadraticBezierTo(p, h - p, p, h - 9)
      ..close();
    final rect = Offset.zero & size;
    void layer(double inset, List<Color> colors, List<double> stops) =>
        canvas.drawPath(
          rim(inset),
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: colors,
              stops: stops,
            ).createShader(rect),
        );
    layer(0, [steel, panel], [0, 1]);
    layer(1, [ink, graphite, ink], [0, .65, 1]);
    layer(
      4,
      [const Color(0xff708268), lcd, const Color(0xffc4d4a9)],
      [0, min(.32, 13 / h), 1],
    );
  }
}

// A short list keeps every option reachable even with large text.
class SelectorKey extends StatelessWidget {
  final Iterable<String> options;
  final String value, title;
  final ValueChanged<String> onChanged;
  final List<int>? counts;
  const SelectorKey({
    super.key,
    required this.options,
    required this.value,
    required this.title,
    required this.onChanged,
    this.counts,
  });
  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: () async {
      final next = await showModalBottomSheet<String>(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
            ? AnimationStyle.noAnimation
            : null,
        builder: (ctx) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(title, style: heading)),
                    IconButton(
                      tooltip: 'Tutup',
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                for (final (i, item) in options.indexed)
                  ListTile(
                    selected: item == value,
                    selectedTileColor: lcd,
                    title: Text(item),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (counts != null)
                          Text('${counts![i]}', style: counter),
                        if (item == value) const Icon(Icons.check),
                      ],
                    ),
                    onTap: () => Navigator.pop(ctx, item),
                  ),
              ],
            ),
          ),
        ),
      );
      if (next != null && context.mounted) onChanged(next);
    },
    child: Row(
      children: [
        Expanded(child: Text(value)),
        const Icon(Icons.expand_more),
      ],
    ),
  );
}
