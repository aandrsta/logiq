import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'art.dart';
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
  late final Timer ticker;
  bool paused = false, note = false, peek = false, reading = false;
  int selected = -1;
  String feedback = '';
  late final Set<String> previous;
  @override
  void initState() {
    super.initState();
    previous = p.earned.keys.toSet();
    WidgetsBinding.instance.addObserver(this);
    ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (paused || s.done) return;
      setState(() {
        d['elapsed']++;
        if (s.failed) d['done'] = true;
      });
      if (s.done || s.elapsed % 5 == 0) save();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && !s.done && !paused) {
      setState(() => paused = true);
      save();
    }
  }

  @override
  void dispose() {
    ticker.cancel();
    WidgetsBinding.instance.removeObserver(this);
    if (!s.done) p.record(s);
    text.dispose();
    scroll.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final oldError = p.error;
    await p.record(s);
    if (mounted && (s.done || oldError != p.error)) setState(() {});
  }

  void act(VoidCallback action) {
    if (paused || s.done) return;
    setState(action);
    if (p.state['sound']) SystemSound.play(SystemSoundType.click);
    if (p.state['haptic']) HapticFeedback.selectionClick();
    save();
    if (s.done) {
      FocusScope.of(context).unfocus();
      if (scroll.hasClients) scroll.jumpTo(0);
    }
  }

  Widget button(String title, VoidCallback tap) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: FilledButton(onPressed: tap, child: Text(title)),
  );
  Widget input(bool chain) {
    void send() {
      final word = text.text.toLowerCase().trim();
      if (word.isEmpty) return;
      act(() {
        if (chain) {
          feedback = s.connect(word, p.bank);
        } else {
          s.answer(word);
        }
        text.clear();
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: text,
          autocorrect: false,
          enableSuggestions: false,
          maxLength: 32,
          onSubmitted: (_) => send(),
          decoration: InputDecoration(
            labelText: chain ? 'Kata berikutnya' : 'Jawabanmu',
            counterText: '',
          ),
        ),
        button('Jawab', send),
        if (feedback.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(feedback, style: const TextStyle(color: gold)),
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
        minHeight: 6,
      ),
      const SizedBox(height: 20),
      Text(
        'SOAL ${s.index + 1} / ${s.questions.length}     •     ${s.score} BENAR',
        style: label,
      ),
      const SizedBox(height: 12),
      Box(
        Column(
          children: [
            const SizedBox(height: 14),
            Text(
              q['q'],
              textAlign: TextAlign.center,
              style: heading.copyWith(fontSize: guess ? 20 : 32),
            ),
            if (guess) ...[
              const SizedBox(height: 16),
              Text(
                [
                  answer[0],
                  ...List.filled(answer.length - 2, '_'),
                  answer[answer.length - 1],
                ].join(' ').toUpperCase(),
                style: heading.copyWith(color: mint),
              ),
              Text('${3 - d['tries']} kesempatan'),
            ],
            if ((q['reading'] ?? '') != '')
              TextButton(
                onPressed: () => setState(() => reading = !reading),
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
          style: heading.copyWith(color: d['feedback'] ? mint : gold),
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
            s.next();
          }),
        ),
      ] else if (guess)
        input(false)
      else
        for (final (i, v) in (q['options'] as List).indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Box(
              Row(
                children: [
                  Text('ABCD'[i], style: heading.copyWith(color: mint)),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Text(
                      v,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              tap: () => act(() => s.answer(v)),
            ),
          ),
    ];
  }

  List<Widget> chain() {
    final List used = d['used'];
    final String word = used.last;
    return [
      Text('${s.score} / 10 SAMBUNGAN', style: label),
      const SizedBox(height: 12),
      Box(
        Column(
          children: [
            Text(word.toUpperCase(), style: heading.copyWith(fontSize: 26)),
            const SizedBox(height: 8),
            Text(
              'Awali dengan ${word[word.length - 1].toUpperCase()}',
              style: heading.copyWith(color: mint),
            ),
            if (s.timed)
              Text(
                '${s.remaining} detik',
                style: heading.copyWith(color: gold),
              ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      input(true),
      const SizedBox(height: 16),
      Text(used.join(' → '), style: const TextStyle(color: soft)),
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
      Row(
        children: [
          Expanded(child: Text('${d['moves']} langkah', style: label)),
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
                child: lock
                    ? const Icon(
                        Icons.lock_rounded,
                        color: Colors.black54,
                        size: 18,
                      )
                    : p.state['assist']
                    ? Text(
                        coord,
                        style: TextStyle(
                          color: color(v).computeLuminance() > .4 ? ink : paper,
                        ),
                      )
                    : null,
              ),
            ),
          );
        }),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Bantuan koordinat'),
        value: p.state['assist'],
        onChanged: (v) {
          setState(() => p.state['assist'] = v);
          p.save();
        },
      ),
      Text(game.help, style: const TextStyle(color: soft)),
    ];
  }

  void move(int delta) => act(() => s.move(delta));
  List<Widget> labyrinth() {
    final n = s.size;
    Widget arrow(int delta, IconData icon, String title) =>
        IconButton.filledTonal(
          tooltip: title,
          onPressed: () => move(delta),
          icon: Icon(icon),
          iconSize: 30,
        );
    return [
      Text('${d['moves']} LANGKAH   ·   IDEAL ${d['best']}', style: label),
      const SizedBox(height: 16),
      GestureDetector(
        onHorizontalDragEnd: (e) => move((e.primaryVelocity ?? 0) < 0 ? -1 : 1),
        onVerticalDragEnd: (e) => move((e.primaryVelocity ?? 0) < 0 ? -n : n),
        child: ColoredBox(
          color: panel,
          child: grid((i) {
            final int mask = s.tiles[i];
            BorderSide wall(int v) => mask & v == 0
                ? const BorderSide(color: soft, width: 1)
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
                  ? CustomPaint(painter: Pixel('avatar', p.wear))
                  : i == n * n - 1
                  ? const FittedBox(child: Icon(Icons.flag, color: gold))
                  : null,
            );
          }),
        ),
      ),
      const SizedBox(height: 12),
      Center(child: arrow(-n, Icons.arrow_upward, 'Atas')),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          arrow(-1, Icons.arrow_back, 'Kiri'),
          arrow(n, Icons.arrow_downward, 'Bawah'),
          arrow(1, Icons.arrow_forward, 'Kanan'),
        ],
      ),
    ];
  }

  List<Widget> sudoku() {
    return [
      InteractiveViewer(
        maxScale: 3,
        child: grid((i) {
          final int v = s.tiles[i];
          final fixed = d['base'][i] != '0';
          final int notes = d['notes'][i];
          BorderSide edge(bool major) => BorderSide(
            width: major ? 1.3 : .4,
            color: major ? soft : const Color(0xff50577a),
          );
          return GestureDetector(
            onTap: () => setState(() => selected = i),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected == i
                    ? const Color(0xff4c587b)
                    : selected >= 0 && v != 0 && s.tiles[selected] == v
                    ? const Color(0xff35496a)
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
                          color: clash(s.tiles, i)
                              ? Colors.redAccent
                              : fixed
                              ? paper
                              : mint,
                        ),
                      )
                    : Text(
                        [
                          for (int j = 1; j <= 9; j++)
                            '${notes & (1 << j) != 0 ? j : " "}${j % 3 == 0 && j < 9 ? "\n" : ""}',
                        ].join(),
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 9,
                          height: 1,
                          color: gold,
                        ),
                      ),
              ),
            ),
          );
        }),
      ),
      const SizedBox(height: 12),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 6,
        runSpacing: 6,
        children: [
          for (int i = 1; i <= 9; i++)
            SizedBox(
              width: 52,
              child: FilledButton.tonal(
                style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () => act(() => s.digit(selected, i, note)),
                child: Text('$i', style: heading),
              ),
            ),
        ],
      ),
      Wrap(
        alignment: WrapAlignment.center,
        children: [
          FilterChip(
            label: const Text('Catatan'),
            selected: note,
            onSelected: (v) => setState(() => note = v),
          ),
          IconButton(
            tooltip: 'Hapus',
            onPressed: () => act(() => s.digit(selected, 0, false)),
            icon: const Icon(Icons.backspace_outlined),
          ),
          IconButton(
            tooltip: 'Urungkan',
            onPressed: () => act(s.back),
            icon: const Icon(Icons.undo),
          ),
        ],
      ),
      Text(game.help, style: const TextStyle(color: soft)),
    ];
  }

  List<Widget> result() {
    final (xp, goldAmount) = s.reward;
    return [
      Icon(
        s.failed ? Icons.timer_off : Icons.emoji_events,
        color: gold,
        size: 70,
      ),
      Center(
        child: Text(
          s.failed ? 'Waktu habis' : 'Sesi selesai!',
          style: heading.copyWith(fontSize: 28),
        ),
      ),
      const SizedBox(height: 16),
      Box(
        Column(
          children: [
            Text(
              s.isQuiz
                  ? '${s.score} / ${s.questions.length} benar'
                  : game == Game.chain
                  ? '${s.score} sambungan'
                  : '${s.elapsed} detik',
              style: heading,
            ),
            if (game == Game.color || game == Game.maze)
              Text('${d['moves']} langkah'),
            if (!s.failed)
              Text(
                '+$xp XP    +$goldAmount Gold',
                style: heading.copyWith(color: gold),
              ),
            for (final badge in p.earned.keys.where(
              (k) => !previous.contains(k),
            ))
              Text('★ $badge', style: const TextStyle(color: mint)),
          ],
        ),
      ),
      button('Main lagi', () => Navigator.pop(context, 'again')),
      TextButton(
        onPressed: () => Navigator.pop(context, 'shop'),
        child: const Text('Ke toko'),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Beranda'),
      ),
      if (s.isQuiz) ...[
        const Text('Pembahasan', style: heading),
        for (final q in s.questions)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              q['given'] == q['a'] ? Icons.check_circle : Icons.cancel,
              color: q['given'] == q['a'] ? mint : Colors.redAccent,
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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(game.title, style: heading),
      actions: [
        if (!s.done) ...[
          Text(
            '${s.elapsed ~/ 60}:${(s.elapsed % 60).toString().padLeft(2, '0')}',
          ),
          IconButton(
            tooltip: 'Jeda',
            onPressed: () {
              setState(() => paused = !paused);
              save();
            },
            icon: Icon(paused ? Icons.play_arrow : Icons.pause),
          ),
        ],
      ],
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: ListView(
          controller: scroll,
          padding: const EdgeInsets.all(18),
          children: [
            if (p.error != null)
              TextButton(
                onPressed: () async {
                  await p.save();
                  if (mounted) setState(() {});
                },
                child: Text(p.error!),
              ),
            Text(
              game.levels[s.level].toUpperCase(),
              style: label.copyWith(color: accents[game.index]),
            ),
            const SizedBox(height: 14),
            if (s.done)
              ...result()
            else if (paused) ...[
              const Text('Permainan dijeda', style: heading),
              Text(game.help),
              button('Lanjutkan', () => setState(() => paused = false)),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Simpan & keluar'),
              ),
            ] else
              ...switch (game) {
                Game.color => colors(),
                Game.sudoku => sudoku(),
                Game.maze => labyrinth(),
                Game.chain => chain(),
                _ => quiz(),
              },
          ],
        ),
      ),
    ),
  );
}
