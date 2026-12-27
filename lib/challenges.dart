import 'dart:math';

import 'games.dart';
import 'scenes.dart';

void setupPatterns(Round s, Random random) {
  s.data.addAll({
    'size': 3 + s.level,
    'showing': true,
    'partial': <int>[],
    'sequences': [
      for (int i = 0; i < 5; i++)
        (List.generate(
          (3 + s.level) * (3 + s.level),
          (i) => i,
        )..shuffle(random)).take(3 + s.level + i).toList(),
    ],
  });
}

extension Memory on Round {
  List get sequence => data['sequences'][index];
  List get partial => data['partial'];
  bool get showing => data['showing'];
  bool get validPattern {
    final List sequences = data['sequences'];
    return size == level + 3 &&
        score == index &&
        index < 5 &&
        data['tries'] < 3 &&
        sequences.length == 5 &&
        sequences.indexed.every(
          (e) =>
              e.$2 is List &&
              e.$2.length == size + e.$1 &&
              e.$2.toSet().length == e.$2.length &&
              e.$2.every((v) => v is int && v >= 0 && v < size * size),
        ) &&
        partial.length < sequence.length &&
        (!showing || partial.isEmpty) &&
        partial.indexed.every((e) => sequence[e.$1] == e.$2);
  }

  void recall(int cell) {
    if (done || showing || cell < 0 || cell >= size * size) return;
    if (sequence[partial.length] != cell) {
      data['tries']++;
      partial.clear();
      data['done'] = data['tries'] == 3;
      data['showing'] = !done;
      return;
    }
    partial.add(cell);
    if (partial.length == sequence.length) {
      data['score']++;
      data['done'] = score == 5;
      if (!done) {
        data['index']++;
        data['tries'] = 0;
        partial.clear();
        data['showing'] = true;
      }
    }
  }
}

void setupScenes(Round s, Random random) {
  s.data.addAll({
    'scenes': (List.generate(
      9,
      (i) => 9 + 9 * s.level + i,
    )..shuffle(random)).take(3).toList(),
    'variants': List.generate(3, (_) => random.nextInt(1 << 30)),
    'found': <int>[],
    'hints': 3,
    'hint': -1,
  });
}

extension Differences on Round {
  int get perScene => 3 + 2 * level;
  Scene get scene =>
      variant(data['scenes'][index], data['variants']?[index] ?? 0);
  List get found => data['found'];
  bool get sceneComplete => found.length == perScene;
  bool get validScenes {
    final List ids = data['scenes'];
    return ids.length == 3 &&
        ids.toSet().length == 3 &&
        ids.every(
          (i) =>
              i is int && i >= 0 && i < scenes.length && sceneLevel(i) == level,
        ) &&
        ids.map((i) => scenes[i].sky).toSet().length == 3 &&
        (data['variants'] == null
            ? ids.every((i) => i < 9)
            : data['variants'] is List &&
                  data['variants'].length == 3 &&
                  data['variants'].every((v) => v is int && v >= 0)) &&
        index < 3 &&
        score == index * perScene + found.length &&
        score < 3 * perScene &&
        found.toSet().length == found.length &&
        found.every((v) => v is int && v >= 0 && v < perScene) &&
        data['hints'] is int &&
        data['hints'] >= 0 &&
        data['hints'] <= 3 &&
        data['hint'] is int &&
        data['hint'] >= -1 &&
        data['hint'] < perScene;
  }

  void hint() {
    if (done || sceneComplete || data['hints'] == 0 || data['hint'] != -1) {
      return;
    }
    data['hint'] = scene.changes.indexed
        .firstWhere((e) => !found.contains(e.$1))
        .$1;
    data['hints']--;
  }

  String spot(double x, double y) {
    if (done || sceneComplete) return '';
    final i = hitSpot(scene, x, y);
    if (i < 0) return 'Belum tepat. Bandingkan bentuk dan jumlah.';
    if (found.contains(i)) return 'Sudah ditemukan.';
    found.add(i);
    if (i == data['hint']) data['hint'] = -1;
    data['score']++;
    data['done'] = index == 2 && sceneComplete;
    return sceneComplete ? '✓ Adegan lengkap!' : '✓ Perbedaan ditemukan!';
  }

  void nextScene() {
    if (done || !sceneComplete) return;
    data['index']++;
    found.clear();
    data['hint'] = -1;
  }
}
