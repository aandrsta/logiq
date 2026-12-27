import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:logiq/games.dart';
import 'package:logiq/challenges.dart';
import 'package:logiq/player.dart';
import 'package:logiq/riddles.dart';
import 'package:logiq/scenes.dart';
import 'package:logiq/circuits.dart';
import 'package:logiq/crossword.dart';

bool solve(List tiles) {
  int at = -1;
  List<int>? best;
  for (int i = 0; i < 81; i++) {
    if (tiles[i] != 0) continue;
    final options = <int>[];
    for (int j = 1; j <= 9; j++) {
      tiles[i] = j;
      if (!clash(tiles, i)) options.add(j);
    }
    tiles[i] = 0;
    if (best == null || options.length < best.length) {
      at = i;
      best = options;
    }
  }
  if (best == null) return true;
  for (final j in best) {
    tiles[at] = j;
    if (solve(tiles)) return true;
  }
  tiles[at] = 0;
  return false;
}

void complete(Round s, Bank bank) {
  switch (s.game) {
    case Game.logic:
    case Game.math:
    case Game.vocab:
    case Game.guess:
      while (!s.done) {
        s.answer(s.current['a']);
        s.next();
      }
    case Game.differences:
      while (!s.done) {
        for (final (x, y, _) in s.scene.changes) {
          s.spot(x / 160, y / 90);
        }
        expect(s.sceneComplete, true);
        s.nextScene();
      }
    case Game.memory:
      while (!s.done) {
        s.data['showing'] = false;
        for (final cell in s.sequence.skip(s.partial.length)) {
          s.recall(cell);
        }
      }
    case Game.chain:
      while (!s.done) {
        final List used = s.data['used'];
        final String word = used.last;
        final next = bank.byLetter[word[word.length - 1]]!.firstWhere(
          (v) => !used.contains(v),
        );
        final prev = s.score;
        s.connect(next, bank);
        expect(s.score, prev + 1);
      }
    case Game.lights:
      for (final i in s.data['solution']) {
        s.press(i);
      }
    case Game.signal:
      for (int i = 0; i < s.tiles.length && !s.done; i++) {
        for (int k = 0; k < 3 && s.tiles[i] != s.data['solution'][i]; k++) {
          s.turn(i);
        }
      }
    case Game.crossword:
      while (!s.done) {
        final j = s.rack.indexOf(s.letters[s.blanks.first]);
        expect(j, isNonNegative);
        s.place(j);
      }
    case Game.color:
      for (int i = 0; i < s.tiles.length; i++) {
        s.swap(i, s.tiles.indexOf(i));
      }
    case Game.maze:
      final parents = {0: -1}, queue = [0];
      for (int i = 0; i < queue.length; i++) {
        final at = queue[i];
        for (final j in neighbors(at, s.size)) {
          if (!parents.containsKey(j) &&
              (s.tiles[at] & direction(j - at, s.size)) != 0) {
            parents[j] = at;
            queue.add(j);
          }
        }
      }
      final route = <int>[];
      for (int at = s.tiles.length - 1; at != 0; at = parents[at]!) {
        route.add(at);
      }
      for (final next in route.reversed) {
        s.move(next - s.index);
      }
    case Game.sudoku:
      final solved = [...s.tiles];
      expect(solve(solved), true);
      for (int i = 0; i < 81; i++) {
        if (s.tiles[i] == 0) s.digit(i, solved[i], false);
      }
  }
  expect(s.done, true);
  expect(s.failed, false);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Bank bank;
  setUpAll(() async {
    bank = await loadBank();
  });
  test('30 teka-teki unik, satu kunci, petunjuk dan pembahasan', () {
    final seen = <String>{};
    for (final level in riddles) {
      expect(level.length, 10);
      for (final line in level) {
        expect(line.split('|').length, 7);
        final q = parseRiddle(line, Random(2));
        expect(seen.add(q['q']), true);
        expect(q['options'].toSet().length, 4);
        expect(q['options'].where((o) => o == q['a']).length, 1);
        expect(q['hint'], isNotEmpty);
        expect(q['example'], isNotEmpty);
      }
    }
  });
  test('Semua adegan · sasaran terpisah, toleransi dan duplikasi', () {
    expect(scenes.map((v) => v.name).toSet().length, 9);
    expect(scenes.length, greaterThan(9));
    for (final (id, scene) in scenes.indexed) {
      expect(scene.changes.length, 3 + 2 * sceneLevel(id));
      for (final (i, (x, y, _)) in scene.changes.indexed) {
        expect(hitSpot(scene, (x + 6) / 160, (y - 3) / 90), i);
        expect(hitSpot(scene, x / 160, y / 90), i);
      }
    }
  });
  test(
    'Seluruh game dan level dapat disimpan, dimuat, diselesaikan satu kali',
    () async {
      String disk = '';
      final events = <String>{};
      Future<void> write(String json, Data? e) async {
        if (e != null) expect(events.add(e['id']), true);
        disk = json;
      }

      var p = Player(bank, write);
      int seed = 0;
      for (final game in Game.values) {
        for (int level = 0; level < game.levels.length; level++) {
          final live = Round.create(game, level, bank, ++seed);
          await p.begin(live);
          live.data['elapsed'] = 7;
          if (live.isQuiz) {
            if (game == Game.logic) live.current['revealed'] = true;
            live.answer(live.current['a']);
          }
          if (game == Game.memory) {
            live.recall(live.sequence.first);
            expect(live.partial, isEmpty);
            live.data['showing'] = false;
            live.recall(live.sequence.first);
          }
          if (game == Game.differences) {
            live.hint();
            final (x, y, _) = live.scene.changes.first;
            live.spot(x / 160, y / 90);
            live.spot(x / 160, y / 90);
            expect(live.score, 1);
            live.hint();
          }
          if (game == Game.sudoku) live.digit(live.tiles.indexOf(0), 3, true);
          expect(await p.storeRound(live), true, reason: game.name);
          p = Player(bank, write, jsonDecode(disk));
          final restored = Round(p.active[game.name]);
          expect(restored.data, live.data);
          expect(await p.begin(restored), true);
          expect(jsonDecode(disk)['active'], isEmpty);
          complete(restored, bank);
          expect(await Future.wait([p.record(restored), p.record(restored)]), [
            true,
            false,
          ]);
          expect(await p.storeRound(restored), false);
          expect(p.stats[game.name][game.levels[level]], restored.metric);
          expect(events.length, seed);
        }
      }
      expect(
        p.earned.keys,
        containsAll(['Penjelajah', 'Daya ingat', 'Mata jeli', 'Detektif']),
      );
    },
  );
  test('Migrasi, profil dan kegagalan saat konsumsi simpanan', () async {
    var fail = false;
    String disk = '';
    Future<void> write(String data, Data? event) async {
      if (fail) throw StateError('penuh');
      disk = data;
    }

    final state = Player(bank, write).state
      ..addAll({
        'version': 1,
        'gold': 43,
        'xp': 120,
        'name': 'Nara',
        'badges': {'Penjelajah': '2026-01-01'},
        'owned': ['Lavender'],
        'still': true,
        'active': {
          'sudoku': Round.create(Game.sudoku, 0, bank, 2).data,
          'maze': 42,
          'unknown': {},
          'chain': Round.create(Game.chain, 1, bank, 1).data,
        },
      });
    final p = Player(bank, write, jsonDecode(jsonEncode(state)));
    expect(p.active, isEmpty);
    expect(p.damaged, 2);
    await p.recover('sudoku', true);
    await p.recover('chain', false);
    expect(p.legacy, isEmpty);
    final before = disk;
    fail = true;
    final s = Round(p.active['sudoku']);
    expect(await p.begin(s), false);
    expect(await p.begin(Round.create(Game.sudoku, 1, bank, 20)), false);
    expect(p.active['sudoku'], s.data);
    expect(disk, before);
    fail = false;
    expect(await p.begin(s), true);
    final fresh = Player(bank, write, jsonDecode(disk));
    expect(fresh.active, isEmpty);
    expect(fresh.legacy, isEmpty);
    for (final key in ['name', 'xp', 'gold', 'owned', 'badges', 'still']) {
      expect(fresh.state[key], state[key]);
    }
  });
  test(
    'Tulis tertunda, buang saat antre, retry dan salinan game lain',
    () async {
      final gate = Completer<void>();
      String disk = '';
      bool fail = false;
      final p = Player(bank, (json, event) async {
        await gate.future;
        if (fail) throw StateError('disk full');
        disk = json;
      });
      final a = Round.create(Game.sudoku, 0, bank, 2),
          b = Round.create(Game.memory, 1, bank, 3);
      await p.begin(a);
      await p.begin(b);
      final first = p.storeRound(a);
      final delayed = p.storeRound(b);
      p.discard(b);
      expect(p.active, isEmpty);
      gate.complete();
      expect(await first, true);
      expect(await delayed, false);
      expect(await p.storeRound(b), false);
      final c = Round.create(Game.memory, 1, bank, 4);
      await p.begin(c);
      fail = true;
      expect(await p.storeRound(c), false);
      fail = false;
      await p.save();
      expect(jsonDecode(disk)['active'].keys, ['sudoku']);
      expect(await Future.wait([p.storeRound(c), p.storeRound(c)]), [
        true,
        false,
      ]);
      final playing = Round(p.active['memory']);
      await p.begin(playing);
      expect(Player(bank, p.write, jsonDecode(disk)).active.keys, ['sudoku']);
    },
  );
  test('Gagal pola tidak mencatat hadiah', () async {
    final p = Player(bank, (json, event) async {
      fail('Unexpected write');
    });
    final s = Round.create(Game.memory, 0, bank, 91);
    await p.begin(s);
    for (int i = 0; i < 3; i++) {
      s.data['showing'] = false;
      s.recall((s.sequence.first + 1) % 9);
    }
    expect(s.done, true);
    expect(s.failed, true);
    expect(s.reward, (0, 0));
    expect(await p.record(s), true);
    expect(p.stats, isEmpty);
  });
}
