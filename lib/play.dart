import 'dart:ui' show FontFeature, ViewFocusEvent, ViewFocusState;
import 'dart:async';

import 'package:flutter/gestures.dart' show DragStartBehavior;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'art.dart';
import 'circuits.dart';
import 'puzzle_views.dart';
import 'challenge_views.dart';
import 'games.dart';
import 'player.dart';

class Play extends StatefulWidget {
  final Player player;
  final Round round;
  const Play(this.player, this.round, {super.key});
  @override
  State<Play> createState() => _PlayState();
}

class _PlayState extends State<Play> with WidgetsBindingObserver {
  Player get p => widget.player;
  Round get s => widget.round;
  Data get d => s.data;
  Game get game => s.game;
  final text = TextEditingController();
  final scroll = ScrollController();
  Timer? ticker;
  final seconds = ValueNotifier<int>(0);
  bool busy = false, committed = false, saveFailed = false, exiting = false;
  bool recordBest = false, focused = true;
  bool get running =>
      mounted && focused && !paused && !busy && !s.done && !exiting;
  bool paused = false, note = false, peek = false, reading = false;
  int selected = -1;
  String feedback = '';
  late final Set<String> previous;
  @override
  void initState() {
    super.initState();
    previous = p.earned.keys.toSet();
    WidgetsBinding.instance.addObserver(this);
    seconds.value = s.displaySeconds;
    text.text = d['draft'] ?? '';
    feedback = d['message'] ?? '';
    note = d['note'] == true;
    selected = d['selected'] ?? -1;
    peek = d['peek'] == true;
    reading = d['reading'] == true;
    paused =
        WidgetsBinding.instance.lifecycleState != null &&
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed;
    if (!paused) startClock();
  }

  void startClock() {
    ticker?.cancel();
    var last = 0;
    ticker = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!running) return;
      final int ticks = (d['part'] ?? 0) + timer.tick - last;
      last = timer.tick;
      d['part'] = ticks % 10;
      d['elapsed'] += ticks ~/ 10;
      if (s.timed && s.remaining <= 0) {
        d['elapsed'] = d['turn'] + 20;
        d['part'] = s.turnPart;
      }
      seconds.value = s.displaySeconds;
      if (s.failed) {
        setState(() => d['done'] = true);
        finish();
      }
    });
  }

  void top() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void pause() {
    if (!running) return;
    ticker?.cancel();
    top();
    setState(() => paused = true);
  }

  void resume() {
    if (!focused ||
        !paused ||
        busy ||
        exiting ||
        (WidgetsBinding.instance.lifecycleState != null &&
            WidgetsBinding.instance.lifecycleState !=
                AppLifecycleState.resumed)) {
      return;
    }
    setState(() {
      paused = false;
      saveFailed = false;
    });
    startClock();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) pause();
  }

  @override
  void didChangeViewFocus(ViewFocusEvent event) {
    if (event.viewId != View.of(context).viewId) return;
    if (event.state == ViewFocusState.unfocused) pause();
    focused = event.state == ViewFocusState.focused;
  }

  @override
  void dispose() {
    ticker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    p.discard(s);
    seconds.dispose();
    text.dispose();
    scroll.dispose();
    sudokuTransform.dispose();
    mazeTransform.dispose();
    super.dispose();
  }

  void leave([String? destination]) {
    if (!mounted || exiting || busy) return;
    exiting = true;
    Navigator.pop(context, destination);
  }

  Future<void> store() async {
    if (!paused || busy || exiting) return;
    setState(() => busy = true);
    d.addAll({
      'selected': selected,
      'peek': peek,
      'draft': text.text,
      'message': feedback,
      'note': note,
      'reading': reading,
    });
    final ok = await p.storeRound(s);
    if (!mounted) return;
    setState(() {
      busy = false;
      saveFailed = !ok;
    });
    if (ok) leave();
  }

  Future<void> end() async {
    if (!paused || busy || exiting) return;
    setState(() => busy = true);
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: const Text('Akhiri sesi?'),
        content: const Text(
          'Progres ronde ini akan hilang. Kamu tidak mendapat XP atau Gold.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Akhiri'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    setState(() => busy = false);
    if (yes == true) {
      p.discard(s);
      leave();
    }
  }

  Future<void> finish() async {
    if (busy || committed || !mounted) return;
    ticker?.cancel();
    top();
    recordBest = p.isBest(s);
    setState(() => busy = true);
    final ok = await p.record(s);
    if (mounted) {
      setState(() {
        busy = false;
        committed = ok;
      });
    }
  }

  void act(VoidCallback action) {
    if (!running) return;
    setState(action);
    if (p.state['sound']) SystemSound.play(SystemSoundType.click);
    if (p.state['haptic']) HapticFeedback.selectionClick();
    if (s.done) finish();
  }

  Widget button(String title, VoidCallback? tap) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: FilledButton(onPressed: tap, child: Text(title)),
  );
  Widget input(bool chain) {
    void send() {
      final word = text.text.toLowerCase().trim();
      if (word.isEmpty) {
        if (running) setState(() => feedback = 'Ketik kata terlebih dahulu.');
        return;
      }
      act(() {
        if (chain) {
          feedback = s.connect(word, p.bank);
          if (feedback.isEmpty) feedback = '✓ Tersambung';
          seconds.value = s.displaySeconds;
        } else {
          s.answer(word);
          feedback = 'Coba lagi · ${3 - d['tries']} kesempatan';
        }
        text.clear();
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: text,
                scrollPadding: const EdgeInsets.only(bottom: 100),
                autocorrect: false,
                enableSuggestions: false,
                maxLength: 32,
                onSubmitted: (_) => send(),
                onEditingComplete: () {},
                decoration: InputDecoration(
                  hintText: 'Ketik kata',
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 14,
                  ),
                  counterText: '',
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: send,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              child: const Text('Jawab'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Semantics(
          liveRegion: true,
          child: Text(
            feedback.isEmpty ? ' ' : feedback,
            style: TextStyle(color: feedback.startsWith('✓') ? ink : warning),
          ),
        ),
      ],
    );
  }

  Widget choices(List options) {
    void choose(String value) => act(() {
      s.answer(value);
      top();
    });
    if (game == Game.math) {
      return LayoutBuilder(
        builder: (context, box) {
          final narrow =
              MediaQuery.textScalerOf(context).scale(16) > 23 &&
              box.maxWidth < 320;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final v in options)
                SizedBox(
                  width: narrow ? box.maxWidth : (box.maxWidth - 12) / 2,
                  child: OutlinedButton(
                    style: keyStyle(feedback: false).copyWith(
                      minimumSize: WidgetStatePropertyAll(
                        Size(48, narrow ? 58 : 92),
                      ),
                    ),
                    onPressed: () => choose(v),
                    child: Text(v, style: heading.copyWith(fontSize: 30)),
                  ),
                ),
            ],
          );
        },
      );
    }
    return Column(
      children: [
        for (final (i, v) in options.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OutlinedButton(
              style: keyStyle(feedback: false),
              onPressed: () => choose(v),
              child: Row(
                children: [
                  Text('ABCD'[i], style: counter.copyWith(color: blue)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      v,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> quiz() {
    final q = s.current, guess = game == Game.guess;
    final String answer = q['a'];
    final show = d['feedback'] != null;
    return [
      LinearProgressIndicator(
        value: (s.index + (show ? 1 : 0)) / s.questions.length,
        minHeight: 5,
        borderRadius: BorderRadius.circular(6),
      ),
      const SizedBox(height: 16),
      Text(
        'SOAL ${s.index + 1} / ${s.questions.length}     •     ${s.score} BENAR',
        style: label,
      ),
      const SizedBox(height: 12),
      QuestionCard(
        Column(
          children: [
            const SizedBox(height: 14),
            Text(
              q['q'],
              textAlign: game == Game.logic
                  ? TextAlign.start
                  : TextAlign.center,
              style: heading.copyWith(
                color: ink,
                fontFamily: game == Game.vocab && s.level >= 3
                    ? 'Japanese'
                    : game == Game.logic
                    ? 'Plex'
                    : 'Space',
                fontSize: game == Game.logic
                    ? 17
                    : guess
                    ? 19
                    : game == Game.math
                    ? 36
                    : 28,
                height: 1.35,
              ),
              locale: game == Game.vocab && s.level >= 3
                  ? const Locale('ja')
                  : null,
            ),
            if (game == Game.logic && !show)
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: blue,
                  disabledForegroundColor: soft,
                ),
                onPressed: q['revealed'] == true
                    ? null
                    : () => act(() => q['revealed'] = true),
                icon: const Icon(Icons.lightbulb_outline),
                label: Text(
                  q['revealed'] == true ? q['hint'] : 'Lihat petunjuk',
                  style: const TextStyle(color: blue),
                ),
              ),
            if (guess) ...[
              const SizedBox(height: 16),
              Text(
                s.mask,
                style: heading.copyWith(color: ink),
                textAlign: TextAlign.center,
              ),
              if (!show) ...[
                Text(
                  '${3 - d['tries']} kesempatan',
                  style: const TextStyle(color: blue),
                ),
              ],
            ],
            if ((q['reading'] ?? '') != '')
              TextButton(
                style: TextButton.styleFrom(foregroundColor: blue),
                onPressed: () => act(() => reading = !reading),
                child: Text(reading || show ? q['reading'] : 'Lihat bacaan'),
              ),
            const SizedBox(height: 14),
          ],
        ),
      ),
      const SizedBox(height: 16),
      if (show) ...[
        Text(
          d['feedback'] ? 'Benar!' : 'Jawabanmu · ${q['given']}',
          style: heading.copyWith(color: d['feedback'] ? leaf : warning),
        ),
        Text('Jawaban benar · $answer', style: heading),
        if (q['example'] != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              q['example'],
              style: const TextStyle(fontSize: 18, color: soft),
            ),
          ),
        button(
          'Selanjutnya',
          () => act(() {
            reading = false;
            feedback = '';
            top();
            s.next();
          }),
        ),
      ] else if (guess) ...[
        input(false),
        TextButton.icon(
          onPressed: q['letter'] != null ? null : () => act(s.revealLetter),
          icon: const Icon(Icons.lightbulb_outline),
          label: Text(q['letter'] != null ? 'Huruf dibuka' : 'Buka satu huruf'),
        ),
        Text(
          q['letter'] == null
              ? 'Jika dibantu, bonus jawaban benar turun dari 2 menjadi 1 Gold (4 jadi 2 XP).'
              : 'Bonus benar · 1 Gold dan 2 XP',
          textAlign: TextAlign.center,
          style: const TextStyle(color: graphite, fontSize: 13),
        ),
      ] else
        choices(q['options']),
    ];
  }

  List<Widget> chain() {
    final List used = d['used'];
    final String word = used.last;
    final starts =
        (d['starts'] as List? ??
                [
                  0,
                  for (int i = 1; i < used.length; i++)
                    if (!used[i].startsWith(
                      used[i - 1][used[i - 1].length - 1],
                    ))
                      i,
                ])
            .toSet();
    return [
      Text('${s.score} / 10 SAMBUNGAN', style: label),
      const SizedBox(height: 12),
      Display(
        child: Center(
          child: Text.rich(
            TextSpan(
              style: heading.copyWith(fontSize: 26),
              children: [
                TextSpan(
                  text: word.substring(0, word.length - 1).toUpperCase(),
                ),
                TextSpan(
                  text: word[word.length - 1].toUpperCase(),
                  style: const TextStyle(
                    color: ink,
                    decoration: TextDecoration.underline,
                    decorationThickness: 2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 14),
      Text(
        'Sekarang ketik kata berawalan ${word[word.length - 1].toUpperCase()}',
        style: const TextStyle(color: ink, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      input(true),
      const SizedBox(height: 14),
      Text(
        'Kata awal · ${[for (final i in starts) used[i]].join(' · ').toUpperCase()}',
        style: const TextStyle(color: soft),
      ),
      if (s.score > 0)
        Text(
          'Jawabanmu · ${[for (final (i, w) in used.indexed)
            if (!starts.contains(i)) w].join(' → ').toUpperCase()}',
        ),
    ];
  }

  Widget grid(Widget Function(int) build) => AspectRatio(
    aspectRatio: 1,
    child: Column(
      children: [
        for (int y = 0; y < s.size; y++)
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int x = 0; x < s.size; x++)
                  Expanded(child: build(y * s.size + x)),
              ],
            ),
          ),
      ],
    ),
  );
  List<Widget> colors() {
    final n = s.size;
    final palette = [
      [0xffffcf60, 0xffff428d, 0xff46efd1, 0xff6754fc],
      [0xffb5ff82, 0xff03b3b3, 0xffffad67, 0xffc4429a],
      [0xfffff397, 0xfffa784f, 0xff6391ff, 0xff681b85],
      [0xffffa0c6, 0xffb25aff, 0xff52ffe8, 0xff004996],
    ][d['palette']].map(Color.new).toList();
    Color color(int i) {
      final x = (i % n) / (n - 1), y = (i ~/ n) / (n - 1);
      return Color.lerp(
        Color.lerp(palette[0], palette[1], x),
        Color.lerp(palette[2], palette[3], x),
        y,
      )!;
    }

    return [
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('${d['moves']} langkah', style: label),
          TextButton.icon(
            onPressed: () => setState(() {
              peek = !peek;
              selected = -1;
            }),
            icon: const Icon(Icons.visibility),
            label: Text(peek ? 'Kembali' : 'Lihat target'),
          ),
        ],
      ),
      ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: grid((i) {
          final int v = peek ? i : s.tiles[i];
          final lock = corner(i, n);
          final coord = '${'ABCDE'[v ~/ n]}${v % n + 1}';
          return Semantics(
            label: 'Ubin $coord ${lock ? 'terkunci' : ''}',
            selected: selected == i,
            button: !lock,
            child: GestureDetector(
              onTap: peek || lock
                  ? null
                  : () {
                      if (selected == -1) {
                        setState(() => selected = i);
                      } else {
                        act(() {
                          s.swap(i, selected);
                          selected = -1;
                        });
                      }
                    },
              child: Container(
                decoration: BoxDecoration(
                  color: color(v),
                  border: Border.all(
                    color: selected == i ? paper : ink,
                    width: selected == i ? 4 : 1,
                  ),
                ),
                alignment: Alignment.center,
                child: FittedBox(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (lock || selected == i)
                        Icon(
                          lock ? Icons.lock_rounded : Icons.check_circle,
                          color: color(v).computeLuminance() > .4 ? ink : paper,
                          size: 18,
                        ),
                      if (p.state['assist'])
                        Text(
                          '$coord\n${'•' * (v % n + 1)}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            height: 1.1,
                            fontWeight: FontWeight.bold,
                            color: color(v).computeLuminance() > .4
                                ? ink
                                : paper,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Pola dan koordinat'),
        subtitle: const Text('Huruf untuk baris, titik untuk kolom.'),
        value: p.state['assist'],
        onChanged: (v) {
          p.setting('assist', v);
          setState(() {});
        },
      ),
      Text(game.help, style: const TextStyle(color: soft)),
    ];
  }

  Offset drag = Offset.zero;
  bool zoomMaze = false;
  void resetDrag(DragStartDetails e) => drag = Offset.zero;
  void trackDrag(DragUpdateDetails e) => drag += e.delta;
  void finishDrag(DragEndDetails e) {
    if (drag.distance < 8) return;
    move(
      drag.dx.abs() > drag.dy.abs()
          ? (drag.dx < 0 ? -1 : 1)
          : (drag.dy < 0 ? -s.size : s.size),
    );
  }

  void move(int delta) => act(() {
    final at = s.index;
    s.move(delta);
    followPlayer();
    feedback = s.index == at ? 'Ada dinding. Pilih arah lain.' : '';
  });
  final mazeTransform = TransformationController();
  double mazeSide = 0;
  void followPlayer() {
    final scale = mazeTransform.value.getMaxScaleOnAxis();
    if (!zoomMaze || scale <= 1) return;
    final n = s.size;
    double offset(int i) => (mazeSide * (.5 - (i + .5) * scale / n)).clamp(
      mazeSide * (1 - scale),
      0,
    );
    mazeTransform.value = Matrix4.identity()
      ..translateByDouble(offset(s.index % n), offset(s.index ~/ n), 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  Widget labyrinth(BuildContext context, BoxConstraints box) {
    final n = s.size;
    final wide = box.maxWidth >= 440 && box.maxHeight < 460;
    final double side = box.maxHeight < (wide ? 200 : 450) ? 48 : 56;
    const gap = 12.0;
    final padHeight = side * 2 + gap;
    Widget arrow(int delta, IconData icon, String title) => SizedBox.square(
      dimension: side,
      child: IconButton.filledTonal(
        tooltip: title,
        onPressed: () => move(delta),
        icon: Icon(icon),
        iconSize: 28,
        style: IconButton.styleFrom(
          backgroundColor: ink,
          foregroundColor: panel,
          highlightColor: silver,
          side: const BorderSide(color: line),
        ),
      ),
    );
    final controls = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        arrow(-n, Icons.arrow_upward_rounded, 'Atas'),
        const SizedBox(height: gap),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            arrow(-1, Icons.arrow_back_rounded, 'Kiri'),
            const SizedBox(width: gap),
            arrow(n, Icons.arrow_downward_rounded, 'Bawah'),
            const SizedBox(width: gap),
            arrow(1, Icons.arrow_forward_rounded, 'Kanan'),
          ],
        ),
      ],
    );
    final status = SizedBox(
      height: 48,
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                feedback.isNotEmpty
                    ? 'Ada dinding'
                    : '${d['moves']} langkah · ideal ${d['best']}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: feedback.isEmpty ? soft : graphite,
                ),
              ),
            ),
          ),
          TextButton.icon(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 4),
            ),
            onPressed: () => act(() {
              zoomMaze = !zoomMaze;
              mazeTransform.value = Matrix4.identity();
              if (zoomMaze) {
                mazeTransform.value = Matrix4.diagonal3Values(2, 2, 1);
                followPlayer();
              }
            }),
            icon: Icon(zoomMaze ? Icons.zoom_out : Icons.zoom_in),
            label: Text(
              zoomMaze ? 'Tutup zoom' : 'Mode zoom',
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
    final board = Expanded(
      child: LayoutBuilder(
        builder: (context, area) {
          mazeSide = area.biggest.shortestSide;
          return Center(
            child: SizedBox.square(
              dimension: mazeSide,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                dragStartBehavior: DragStartBehavior.down,
                onHorizontalDragStart: zoomMaze ? null : resetDrag,
                onVerticalDragStart: zoomMaze ? null : resetDrag,
                onHorizontalDragUpdate: zoomMaze ? null : trackDrag,
                onVerticalDragUpdate: zoomMaze ? null : trackDrag,
                onHorizontalDragEnd: zoomMaze ? null : finishDrag,
                onVerticalDragEnd: zoomMaze ? null : finishDrag,
                child: IgnorePointer(
                  ignoring: !zoomMaze,
                  child: InteractiveViewer(
                    key: ValueKey(zoomMaze),
                    transformationController: mazeTransform,
                    panEnabled: zoomMaze,
                    scaleEnabled: zoomMaze,
                    maxScale: 4,
                    child: ColoredBox(
                      color: const Color(0xfff5ddad),
                      child: grid((i) {
                        final int mask = s.tiles[i];
                        BorderSide wall(int v) => mask & v == 0
                            ? const BorderSide(color: ink, width: 1.2)
                            : BorderSide.none;
                        return Container(
                          decoration: BoxDecoration(
                            border: Border(
                              top: wall(8),
                              left: wall(4),
                              bottom: wall(2),
                              right: wall(1),
                            ),
                          ),
                          child: i == s.index
                              ? ColoredBox(
                                  color: pumpkin,
                                  child: CustomPaint(painter: Pilot(p.wear)),
                                )
                              : i == n * n - 1
                              ? const FittedBox(
                                  child: Icon(Icons.flag, color: graphite),
                                )
                              : null,
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
    // Share spare vertical space below the controls once the board is full width.
    final extra = (box.maxHeight - box.maxWidth - padHeight - 72).clamp(0, 180);
    return Padding(
      padding: EdgeInsets.fromLTRB(12, 0, 12, 8 + extra / 3),
      child: Column(
        children: [
          status,
          if (wide)
            Expanded(
              child: Row(
                children: [board, const SizedBox(width: 16), controls],
              ),
            )
          else ...[
            board,
            SizedBox(height: (box.maxHeight - padHeight - 230).clamp(6, 22)),
            controls,
          ],
        ],
      ),
    );
  }

  List<Widget> circuits() {
    final lights = game == Game.lights;
    final lit = lights ? <int>{} : s.lit;
    return [
      Display(
        child: Text(
          s.progress,
          style: heading.copyWith(color: ink, fontSize: 18),
        ),
      ),
      const SizedBox(height: 12),
      grid(
        (i) => Padding(
          padding: EdgeInsets.all(lights ? 3 : 1),
          child: lights
              ? lightTile(i, s.tiles[i] == 1, () => act(() => s.press(i)))
              : Semantics(
                  label:
                      'Jalur ${i + 1}, ${[
                        for (final e in const {1: "kanan", 2: "bawah", 4: "kiri", 8: "atas"}.entries)
                          if ((s.tiles[i] & e.key) != 0) e.value,
                      ].join(", ")}${i == d['source']
                          ? ', sumber'
                          : s.receivers.contains(i)
                          ? ', penerima'
                          : ''}${lit.contains(i) ? ', menyala' : ''}',
                  button: true,
                  child: SignalTile(
                    s.tiles[i],
                    lit.contains(i),
                    i == d['source'],
                    s.receivers.contains(i),
                    () => act(() => s.turn(i)),
                  ),
                ),
        ),
      ),
      const SizedBox(height: 12),
      if (lights)
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: d['undo'].isEmpty ? null : () => act(s.undoLight),
              child: const Text('Urungkan'),
            ),
            OutlinedButton(
              onPressed: d['undo'].isEmpty ? null : () => act(s.restartLights),
              child: const Text('Ulangi'),
            ),
          ],
        ),
      const SizedBox(height: 12),
      Text(
        lights ? 'Padamkan semua lampu. Satu ketukan membalik pola +.' : 'Ketuk ubin untuk memutar 90° searah jarum jam. Hubungkan petir ke semua cincin.',
        style: const TextStyle(color: soft),
      ),
    ];
  }

  final sudokuTransform = TransformationController();
  List<Widget> sudoku() {
    final editable = selected >= 0 && d['base'][selected] == '0';
    final conflicts = {
      for (int i = 0; i < 81; i++)
        if (clash(s.tiles, i)) i,
    };
    final List undo = d['undo'];
    return [
      InteractiveViewer(
        transformationController: sudokuTransform,
        maxScale: 3,
        child: grid((i) {
          final int v = s.tiles[i];
          final fixed = d['base'][i] != '0';
          final int notes = d['notes'][i];
          BorderSide edge(bool major) =>
              BorderSide(width: major ? 2 : .85, color: major ? ink : steel);
          return Semantics(
            button: true,
            selected: selected == i,
            label:
                'Baris ${i ~/ 9 + 1}, kolom ${i % 9 + 1}, ${v == 0 ? 'kosong' : v}${fixed ? ', terkunci' : ''}${conflicts.contains(i) ? ', konflik' : ''}',
            child: GestureDetector(
              onTap: () => act(() => selected = i),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: conflicts.contains(i)
                      ? (selected == i ? const Color(0xff742533) : warning)
                      : selected == i
                      ? ink
                      : selected >= 0 && v != 0 && s.tiles[selected] == v
                      ? silver
                      : panel,
                  border: Border(
                    top: edge(i ~/ 9 % 3 == 0),
                    left: edge(i % 3 == 0),
                    right: edge(i % 9 == 8),
                    bottom: edge(i >= 72),
                  ),
                ),
                child: FittedBox(
                  child: v != 0
                      ? Text(
                          '$v',
                          style: heading.copyWith(
                            decoration: conflicts.contains(i)
                                ? TextDecoration.underline
                                : null,
                            fontWeight: fixed
                                ? FontWeight.w800
                                : FontWeight.w400,
                            color: conflicts.contains(i) || selected == i
                                ? panel
                                : fixed
                                ? ink
                                : blue,
                          ),
                        )
                      : Text(
                          [
                            for (int j = 1; j <= 9; j++)
                              '${notes & (1 << j) != 0 ? j : " "}${j % 3 == 0 && j < 9 ? "\n" : ""}',
                          ].join(),
                          style: TextStyle(
                            fontFamily: 'Counter',
                            fontSize: 9,
                            height: 1,
                            color: selected == i ? panel : ink,
                          ),
                        ),
                ),
              ),
            ),
          );
        }),
      ),
      const SizedBox(height: 8),
      Stack(
        children: [
          const Visibility(
            visible: false,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: Text('Angka ganda. Ubah atau urungkan.'),
          ),
          Semantics(
            liveRegion: true,
            child: Text(
              conflicts.isNotEmpty
                  ? 'Angka ganda. Ubah atau urungkan.'
                  : !editable
                  ? 'Pilih sel kosong. Angka tebal terkunci.'
                  : note
                  ? 'Catatan aktif · Tandai kandidat.'
                  : 'Baris ${selected ~/ 9 + 1}  ·  Kolom ${selected % 9 + 1}',
              style: TextStyle(color: conflicts.isNotEmpty ? warning : soft),
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 6,
        runSpacing: 6,
        children: [
          for (int i = 1; i <= 9; i++)
            SizedBox(
              width: 52,
              child: OutlinedButton(
                style: keyStyle(feedback: false).copyWith(
                  padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                ),
                onPressed: editable && (!note || s.tiles[selected] == 0)
                    ? () => act(() => s.digit(selected, i, note))
                    : null,
                child: Text('$i', style: heading),
              ),
            ),
        ],
      ),
      Wrap(
        alignment: WrapAlignment.center,
        children: [
          IconButton(
            tooltip: 'Perbesar papan',
            onPressed: () =>
                sudokuTransform.value = Matrix4.diagonal3Values(1.6, 1.6, 1),
            icon: const Icon(Icons.zoom_in),
          ),
          IconButton(
            tooltip: 'Atur ulang zoom',
            onPressed: () => sudokuTransform.value = Matrix4.identity(),
            icon: const Icon(Icons.zoom_out_map),
          ),
          FilterChip(
            label: const Text('Catatan'),
            selected: note,
            onSelected: (v) => act(() => note = v),
          ),
          IconButton(
            tooltip: 'Hapus',
            onPressed: editable
                ? () => act(() => s.digit(selected, 0, false))
                : null,
            icon: const Icon(Icons.backspace_outlined),
          ),
          IconButton(
            tooltip: 'Urungkan',
            onPressed: undo.isEmpty
                ? null
                : () => act(() {
                    selected = undo.last[0];
                    s.back();
                  }),
            icon: const Icon(Icons.undo),
          ),
        ],
      ),
      Text(game.help, style: const TextStyle(color: soft)),
    ];
  }

  Widget award(String text, {bool record = false}) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 4,
    children: [
      Icon(
        record ? Icons.stars : Icons.star,
        color: record ? leaf : brick,
        size: 18,
      ),
      Text(
        text,
        style: record
            ? const TextStyle(color: leaf, fontWeight: FontWeight.bold)
            : const TextStyle(color: ink),
      ),
    ],
  );

  List<Widget> result() {
    final (xp, goldAmount) = s.reward;
    if (!committed) {
      return [
        if (busy)
          const Display(child: Text('Menyimpan hasil…', style: heading))
        else ...[
          const Text('Hasil belum tersimpan. Periksa ruang penyimpanan.'),
          button('Coba lagi', finish),
        ],
      ];
    }
    return [
      const Center(child: Text('HASIL', style: label)),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Center(
          child: CircleAvatar(
            radius: 36,
            backgroundColor: s.failed ? warning : honey,
            child: Icon(
              s.failed ? Icons.timer_off_outlined : Icons.emoji_events_outlined,
              color: s.failed ? panel : ink,
              size: 40,
            ),
          ),
        ),
      ),
      Center(
        child: Text(
          s.failed
              ? game == Game.memory
                    ? 'Kesempatan habis'
                    : 'Waktu habis'
              : 'Sesi selesai!',
          style: heading.copyWith(fontSize: 28),
        ),
      ),
      const SizedBox(height: 16),
      Container(
        decoration: const BoxDecoration(
          color: paper,
          border: Border(top: BorderSide(color: ink, width: 6)),
          boxShadow: lift,
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Display(
              child: Text(
                s.isQuiz
                    ? '${s.score} / ${s.questions.length} benar'
                    : game == Game.chain
                    ? '${s.score} sambungan'
                    : '${s.elapsed} detik',
                style: heading,
              ),
            ),
            const SizedBox(height: 12),
            if (game == Game.color ||
                game == Game.maze ||
                game == Game.lights ||
                game == Game.signal)
              Text('${d['moves']} langkah'),
            if (game == Game.logic)
              Text(
                '${s.questions.where((q) => q['revealed'] == true).length} petunjuk dipakai',
              ),
            if (game == Game.crossword || game == Game.signal) Text(s.progress),
            if (game == Game.memory) Text('${s.score} dari 5 pola selesai'),
            if (game == Game.differences)
              Text('${s.progress} · ${3 - d['hints']} petunjuk dipakai'),
            if (s.failed)
              Text(
                game == Game.memory
                    ? 'Tiga kesalahan pada ronde ${s.index + 1}. Coba lagi dari pola pertama.'
                    : 'Batas 20 detik per kata terlewati. Tidak ada hadiah.',
              )
            else if (recordBest)
              award('Rekor baru', record: true)
            else
              Text(
                'Rekor · ${p.recordText(game, game.levels[s.level])}',
                style: const TextStyle(color: ink),
              ),
            if (!s.failed) const Divider(height: 24),
            if (!s.failed)
              Text(
                '+$xp XP    +$goldAmount Gold',
                style: heading.copyWith(color: graphite),
              ),
            for (final badge in p.earned.keys.where(
              (k) => !previous.contains(k),
            ))
              award(badge),
          ],
        ),
      ),
      if (game == Game.logic) ...[
        const SizedBox(height: 16),
        Text(
          'Soal terakhir · ${s.current['a']}',
          style: const TextStyle(fontWeight: FontWeight.bold, color: ink),
        ),
        Text(s.current['example']),
      ],
      if (game != Game.color) button('Main lagi', () => leave('again')),
      const SizedBox(height: 10),
      OutlinedButton(onPressed: leave, child: const Text('Beranda')),
      TextButton(onPressed: () => leave('shop'), child: const Text('Ke toko')),
      if (s.isQuiz) ...[
        const Text('Pembahasan', style: heading),
        for (final q in s.questions)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              (q['correct'] ?? (q['given'] == q['a']))
                  ? Icons.check_circle
                  : Icons.cancel,
              color: (q['correct'] ?? (q['given'] == q['a'])) ? ink : warning,
            ),
            title: Text('${q['q']} ${q['reading'] ?? ''}'),
            subtitle: Text(
              [
                'Benar · ${q['a']}',
                'Kamu · ${q['given']}',
                if (q['example'] != null) q['example'],
              ].join('\n'),
            ),
          ),
      ],
    ];
  }

  Widget clock() => ValueListenableBuilder<int>(
    valueListenable: seconds,
    builder: (context, v, child) => Display(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Text(
        s.timed
            ? '$v detik'
            : '${v ~/ 60}:${(v % 60).toString().padLeft(2, '0')}',
        style: counter.copyWith(
          fontSize: 16,
          color: s.timed && v <= 5 ? warning : ink,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    ),
  );

  List<Widget> pausePanel() => [
    Center(child: GameIcon(game, size: 84)),
    const SizedBox(height: 12),
    const Center(child: Text('Permainan dijeda', style: heading)),
    const SizedBox(height: 12),
    Display(child: Text(s.progress, textAlign: TextAlign.center)),
    if (saveFailed)
      const Text(
        'Gagal menyimpan. Ronde masih di sini.',
        style: TextStyle(color: graphite),
      ),
    button('Lanjutkan', busy ? null : resume),
    const SizedBox(height: 10),
    OutlinedButton.icon(
      onPressed: busy ? null : store,
      icon: const Icon(Icons.save_outlined),
      label: Text(saveFailed ? 'Coba lagi' : 'Simpan & keluar'),
    ),
    TextButton(
      onPressed: busy ? null : end,
      child: const Text('Akhiri sesi', style: TextStyle(color: warning)),
    ),
    const Divider(),
    const Text(
      'Hanya “Simpan & keluar” yang menyimpan ronde setelah aplikasi ditutup.',
      style: TextStyle(color: soft),
    ),
    const SizedBox(height: 12),
    Text(game.help),
  ];
  // Board actions supply a single sound and haptic via act().
  static final boardTheme = logiqTheme(false);
  @override
  Widget build(BuildContext context) => PopScope<String>(
    canPop: s.done && committed,
    onPopInvokedWithResult: (didPop, result) {
      if (!didPop) pause();
    },
    child: Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: s.done ? (committed ? leave : null) : pause,
        ),
        titleSpacing: 0,
        title: game == Game.maze
            ? const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('Labirin', style: heading),
              )
            : const Stripes(width: 35),
        actions: [
          if (!s.done) ...[
            clock(),
            const SizedBox(width: 8),
            Tooltip(
              message: 'Jeda',
              excludeFromSemantics: true,
              child: OutlinedButton(
                onPressed: paused ? null : pause,
                child: const Icon(Icons.pause, semanticLabel: 'Jeda'),
              ),
            ),
            const SizedBox(width: 10),
          ],
        ],
      ),
      body: Theme(
        data: paused || s.done ? Theme.of(context) : boardTheme,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: game == Game.differences
                    ? 950
                    : (game == Game.memory)
                    ? (MediaQuery.sizeOf(context).height - 285).clamp(
                        288.0,
                        500.0,
                      )
                    : 500,
              ),
              child: game == Game.maze && !s.done && !paused
                  ? LayoutBuilder(builder: labyrinth)
                  : SingleChildScrollView(
                      controller: scroll,
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (!paused && !s.done)
                            Row(
                              children: [
                                GameIcon(game, size: 40),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(game.title, style: heading),
                                      Text(game.levels[s.level], style: label),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          else
                            Text(
                              '${game.title} · ${game.levels[s.level]}',
                              textAlign: TextAlign.center,
                              style: label,
                            ),
                          const SizedBox(height: 12),
                          if (s.done)
                            ...result()
                          else if (paused)
                            ...pausePanel()
                          else
                            ...switch (game) {
                              Game.differences => [ScenePair(s, act)],
                              Game.memory => [
                                MemoryBoard(s, act, () => running),
                              ],
                              Game.color => colors(),
                              Game.sudoku => sudoku(),
                              Game.lights || Game.signal => circuits(),
                              Game.crossword => [CrosswordView(s, act)],
                              Game.chain => chain(),
                              _ => quiz(),
                            },
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    ),
  );
}
