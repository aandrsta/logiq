import 'package:material_ui/material_ui.dart';

import 'art.dart';
import 'games.dart';
import 'crossword.dart';
import 'circuits.dart';
import 'challenge_views.dart' show Act;

class LightDemo extends StatefulWidget {
  const LightDemo({super.key});
  @override
  State<LightDemo> createState() => _LightDemoState();
}

class _LightDemoState extends State<LightDemo> {
  final board = [0, 1, 0, 1, 1, 1, 0, 1, 0];
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        board[4] == 1
            ? 'Coba ketuk lampu tengah'
            : 'Lima lampu padam! Ketuk lagi untuk mengulang.',
        style: const TextStyle(color: ink),
      ),
      const SizedBox(height: 8),
      SizedBox.square(
        dimension: 150,
        child: GridView.count(
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          children: [
            for (int i = 0; i < 9; i++)
              Padding(
                padding: const EdgeInsets.all(1),
                child: lightTile(
                  i,
                  board[i] == 1,
                  i == 4 ? () => setState(() => flip(board, 3, i)) : null,
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

Widget lightTile(int i, bool on, VoidCallback? tap) => Semantics(
  label: 'Lampu ${i + 1} ${on ? 'nyala' : 'padam'}',
  button: tap != null,
  child: Material(
    color: on ? panel : graphite,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: BorderSide(
        color: tap == null
            ? silver
            : on
            ? line
            : ink,
        width: 2,
      ),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: tap,
      child: Icon(
        on ? Icons.lightbulb : Icons.lightbulb_outline,
        color: on ? ink : line,
        size: 28,
      ),
    ),
  ),
);

class SignalTile extends StatelessWidget {
  final int mask;
  final bool active, source, target;
  final VoidCallback tap;
  const SignalTile(
    this.mask,
    this.active,
    this.source,
    this.target,
    this.tap, {
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    final c = active ? panel : soft;
    return Material(
      color: active ? graphite : silver,
      borderRadius: BorderRadius.circular(9),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: tap,
        child: Stack(
          alignment: Alignment.center,
          children: [
            for (final (bit, axis) in [
              (1, Alignment.centerRight),
              (2, Alignment.bottomCenter),
              (4, Alignment.centerLeft),
              (8, Alignment.topCenter),
            ])
              if (mask & bit != 0)
                Align(
                  alignment: axis,
                  child: FractionallySizedBox(
                    widthFactor: (bit == 1 || bit == 4) ? 0.57 : .14,
                    heightFactor: (bit == 1 || bit == 4) ? 0.14 : .57,
                    child: ColoredBox(color: c),
                  ),
                ),
            if (source || target)
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: source ? panel : ink,
                  border: Border.all(
                    color: source
                        ? panel
                        : active
                        ? panel
                        : steel,
                    width: 3,
                  ),
                ),
                child: Icon(
                  source
                      ? Icons.bolt
                      : active
                      ? Icons.check
                      : Icons.circle_outlined,
                  color: source
                      ? ink
                      : active
                      ? panel
                      : steel,
                  size: 22,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class CrosswordView extends StatelessWidget {
  final Round s;
  final Act act;
  const CrosswordView(this.s, this.act, {super.key});
  @override
  Widget build(BuildContext context) {
    final letters = s.letters, word = s.entry.cells(s.size);
    final wrong = s.blanks.isEmpty && s.missing.isNotEmpty;
    final solved = s.missing.isEmpty;
    Widget square(int i) {
      if (!letters.containsKey(i)) return const SizedBox.shrink();
      final active = word.contains(i), locked = s.locked.contains(i);
      final value = locked ? letters[i]! : s.fill['$i'] ?? '';
      final number = s.number(i);
      return Semantics(
        button: true,
        selected: active,
        label: 'Kotak ${i + 1}${locked ? ', terkunci' : ''}',
        child: Material(
          color: locked
              ? ink
              : active
              ? wrong
                    ? const Color(0xffffd9da)
                    : panel
              : silver,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
            side: BorderSide(color: active ? ink : line, width: active ? 2 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('cell$i'),
            onTap: () => act(() => s.selectWord(i)),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (number > 0)
                  Positioned(
                    left: 4,
                    top: 2,
                    child: Text(
                      '$number',
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: locked ? panel : ink,
                      ),
                    ),
                  ),
                if (value != '')
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(6, 7, 5, 1),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          value,
                          style: heading.copyWith(color: locked ? panel : ink),
                        ),
                      ),
                    ),
                  ),
                if (i == s.blanks.firstOrNull)
                  Positioned(
                    bottom: 5,
                    child: Container(color: ink, width: 14, height: 2),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${s.clueTitle}   ·   ${s.progress}',
          style: heading.copyWith(color: ink, fontSize: 17),
        ),
        Text(s.entry.clue, style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 10),
        Center(
          child: SizedBox.square(
            dimension: (MediaQuery.sizeOf(context).height * .42).clamp(
              240,
              360,
            ),
            child: GridView.count(
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: s.size,
              crossAxisSpacing: 2,
              mainAxisSpacing: 2,
              children: [for (int i = 0; i < s.size * s.size; i++) square(i)],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (wrong || solved)
          Text(
            solved
                ? 'Sudah benar. Pilih kata lain.'
                : 'Belum cocok. Hapus huruf terakhir.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: graphite),
          ),
        if (!solved)
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (i, c) in s.rack.indexed)
                SizedBox.square(
                  dimension: 48,
                  child: FilledButton(
                    key: ValueKey('rack$i'),
                    style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: wrong ? null : () => act(() => s.place(i)),
                    child: Text(c, style: heading),
                  ),
                ),
            ],
          ),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            IconButton(
              tooltip: 'Hapus',
              onPressed: s.fill.isEmpty ? null : () => act(s.eraseLetter),
              icon: const Icon(Icons.backspace_outlined),
            ),
            IconButton(
              tooltip: 'Acak ulang',
              onPressed: solved || s.rack.toSet().length < 2
                  ? null
                  : () => act(() => s.shuffleRack()),
              icon: const Icon(Icons.shuffle),
            ),
            TextButton.icon(
              onPressed: solved || s.data['hints'] == 0
                  ? null
                  : () => act(s.helpLetter),
              icon: const Icon(Icons.lightbulb_outline),
              label: Text("Bantuan · ${s.data['hints']}"),
            ),
          ],
        ),
        const Text(
          'Ketuk persimpangan untuk berganti arah. Kotak hitam terkunci. Bantuan mengunci satu huruf dan mengulang isian sementara.',
          style: TextStyle(color: soft),
        ),
      ],
    );
  }
}

Widget chainExample() => Box(
  Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text.rich(
        TextSpan(
          style: heading.copyWith(fontSize: 17, color: soft),
          children: const [
            TextSpan(text: 'BUK'),
            TextSpan(
              text: 'U',
              style: TextStyle(
                color: ink,
                decoration: TextDecoration.underline,
              ),
            ),
            TextSpan(text: ' → '),
            TextSpan(
              text: 'U',
              style: TextStyle(
                color: ink,
                decoration: TextDecoration.underline,
              ),
            ),
            TextSpan(text: 'LA'),
            TextSpan(
              text: 'R',
              style: TextStyle(
                color: ink,
                decoration: TextDecoration.underline,
              ),
            ),
            TextSpan(text: ' → '),
            TextSpan(
              text: 'R',
              style: TextStyle(
                color: ink,
                decoration: TextDecoration.underline,
              ),
            ),
            TextSpan(text: 'OT'),
            TextSpan(
              text: 'I',
              style: TextStyle(
                color: ink,
                decoration: TextDecoration.underline,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 6),
      const Text('Sekarang ketik kata berawalan I'),
      const Text('Misalnya IKAN', style: TextStyle(color: ink)),
    ],
  ),
  color: silver,
);
