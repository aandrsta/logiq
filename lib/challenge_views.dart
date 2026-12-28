import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'art.dart';
import 'challenges.dart';
import 'games.dart';
import 'scene_art.dart';

typedef Act = void Function(VoidCallback change);

class MemoryBoard extends StatefulWidget {
  final Round round;
  final Act act;
  final bool Function() running;
  const MemoryBoard(this.round, this.act, this.running, {super.key});
  @override
  State<MemoryBoard> createState() => _MemoryBoardState();
}

class _MemoryBoardState extends State<MemoryBoard> {
  Round get s => widget.round;
  Timer? playback;
  int position = -1;
  @override
  void initState() {
    super.initState();
    if (s.showing) play();
  }

  void play() {
    playback?.cancel();
    position = -1;
    void step() {
      if (!mounted || !widget.running()) return;
      setState(() {
        position++;
        if (position == s.sequence.length) {
          s.data['showing'] = false;
        } else {
          playback = Timer(const Duration(milliseconds: 850), step);
        }
      });
    }

    playback = Timer(const Duration(milliseconds: 700), step);
  }

  @override
  void dispose() {
    playback?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final turn = !s.showing;
    final active = !turn && position >= 0 ? s.sequence[position] : -1;
    final int tries = s.data['tries'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'RONDE ${s.index + 1}/5  ·  ${3 - tries} KESEMPATAN',
          style: label,
        ),
        const SizedBox(height: 10),
        Semantics(
          liveRegion: true,
          child: Text(
            turn ? 'Giliranmu' : 'Perhatikan',
            style: heading.copyWith(color: turn ? ink : graphite),
          ),
        ),
        Text(
          turn
              ? 'Ketuk sesuai urutan · ${s.partial.length}/${s.sequence.length}'
              : tries > 0
              ? 'Urutan keliru. Perhatikan lagi.'
              : 'Ingat urutan ${s.sequence.length} petak.',
        ),
        const SizedBox(height: 10),
        GridView.count(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          crossAxisCount: s.size,
          crossAxisSpacing: 6,
          mainAxisSpacing: 6,
          children: [
            for (int i = 0; i < s.size * s.size; i++)
              Builder(
                builder: (context) {
                  final selected = s.partial.indexOf(i), lit = i == active;
                  final number = lit ? position + 1 : selected + 1;
                  return Semantics(
                    button: true,
                    enabled: turn,
                    label:
                        'Petak ${i + 1}${number > 0 ? ', urutan $number' : ''}',
                    liveRegion: lit,
                    child: Material(
                      color: lit
                          ? honey
                          : selected >= 0
                          ? leaf
                          : ink,
                      shape: RoundedRectangleBorder(
                        borderRadius: controlRadius,
                        side: BorderSide(
                          width: lit ? 4 : 1,
                          color: lit ? brick : steel,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        enableFeedback: false,
                        onTap: !turn
                            ? null
                            : () => widget.act(() {
                                if (s.showing) return;
                                s.recall(i);
                                if (!s.done && s.showing) play();
                              }),
                        child: Center(
                          child: FittedBox(
                            child: Text(
                              number > 0 ? '$number' : '·',
                              style: heading.copyWith(
                                fontSize: 26,
                                color: lit
                                    ? ink
                                    : number > 0
                                    ? panel
                                    : line,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'Salah urutan mengulang contoh. Tiga kali salah dalam satu ronde mengakhiri sesi.',
          style: TextStyle(color: soft),
        ),
      ],
    );
  }
}

class ScenePair extends StatefulWidget {
  final Round round;
  final Act act;
  const ScenePair(this.round, this.act, {super.key});
  @override
  State<ScenePair> createState() => _ScenePairState();
}

class _ScenePairState extends State<ScenePair> {
  final transform = TransformationController();
  String message = '';
  @override
  void dispose() {
    transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.round;
    final wide =
        MediaQuery.orientationOf(context) == Orientation.landscape ||
        MediaQuery.sizeOf(context).width >= 700;
    Widget picture(bool second) => DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: ink, width: 3),
        boxShadow: lift,
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: InteractiveViewer(
              transformationController: transform,
              maxScale: 4,
              child: LayoutBuilder(
                builder: (context, box) => Semantics(
                  label:
                      'Gambar ${second ? 2 : 1} · ${s.scene.name}. Cubit untuk zoom.',
                  // GestureDetector receives local coordinates after the inverse transform.
                  child: GestureDetector(
                    key: ValueKey(second ? 'second' : 'first'),
                    onTapUp: (e) => widget.act(() {
                      message = s.spot(
                        e.localPosition.dx / box.maxWidth,
                        e.localPosition.dy / box.maxHeight,
                      );
                    }),
                    child: CustomPaint(
                      painter: SceneArt(
                        s.scene,
                        second,
                        s.found.cast<int>().toList(),
                        s.data['hint'],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('${s.index + 1}/3  ·  ${s.scene.name}', style: heading),
        Text(
          '${s.found.length}/${s.perScene} ditemukan  ·  ${s.progress}',
          style: const TextStyle(color: ink),
        ),
        const SizedBox(height: 10),
        if (wide)
          Row(
            children: [
              Expanded(child: picture(false)),
              const SizedBox(width: 8),
              Expanded(child: picture(true)),
            ],
          )
        else ...[
          picture(false),
          const SizedBox(height: 8),
          picture(true),
        ],
        const SizedBox(height: 6),
        if (s.sceneComplete)
          FilledButton(
            onPressed: () => widget.act(() {
              transform.value = Matrix4.identity();
              message = '';
              s.nextScene();
            }),
            child: const Text('Adegan berikutnya'),
          )
        else
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: s.data['hints'] == 0 || s.data['hint'] != -1
                      ? null
                      : () => widget.act(() {
                          s.hint();
                          transform.value = Matrix4.identity();
                          message =
                              'Bandingkan area berbingkai di kedua gambar.';
                        }),
                  icon: const Icon(Icons.lightbulb_outline),
                  label: Text('Petunjuk · ${s.data['hints']}'),
                ),
              ),
              IconButton(
                tooltip: 'Perbesar gambar',
                onPressed: () {
                  final scale = transform.value.getMaxScaleOnAxis() < 2
                      ? 2.0
                      : 4.0;
                  transform.value = Matrix4.diagonal3Values(scale, scale, 1);
                },
                icon: const Icon(Icons.zoom_in),
              ),
              IconButton(
                tooltip: 'Atur ulang zoom',
                onPressed: () => transform.value = Matrix4.identity(),
                icon: const Icon(Icons.zoom_out_map),
              ),
            ],
          ),
        Semantics(
          liveRegion: true,
          child: Text(
            message.isEmpty
                ? 'Ketuk salah satu gambar. Cubit untuk zoom.'
                : message,
            style: TextStyle(color: message.isEmpty ? soft : graphite),
          ),
        ),
      ],
    );
  }
}
