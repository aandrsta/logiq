import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import 'games.dart';

typedef Item = ({String slot, int cost});
const shop = <String, Item>{
  'Baret stroberi': (slot: 'Topi', cost: 25),
  'Mahkota surya': (slot: 'Topi', cost: 75),
  'Hoodie laut': (slot: 'Baju', cost: 60),
  'Jaket sakura': (slot: 'Baju', cost: 60),
  'Lavender': (slot: 'Rambut', cost: 45),
  'Jeruk': (slot: 'Rambut', cost: 45),
  'Kacamata': (slot: 'Aksesori', cost: 35),
  'Syal': (slot: 'Aksesori', cost: 35),
  'Aurora': (slot: 'Bingkai', cost: 80),
  'Emas': (slot: 'Bingkai', cost: 80),
  'Samudra': (slot: 'Banner', cost: 120),
  'Senja': (slot: 'Banner', cost: 120),
  'Bintang': (slot: 'Efek', cost: 180),
  'Sakura': (slot: 'Efek', cost: 180),
};
const badges = {
  'Langkah Pertama': 'Selesaikan satu sesi',
  'Sempurna': 'Jawab semua soal kuis dengan benar',
  'Poliglot': 'Selesaikan Vocab Inggris dan Jepang',
  'Penjelajah': 'Selesaikan 12 game di katalog',
  'Kolektor': 'Miliki 3 kosmetik',
  'Navigator': 'Selesaikan labirin lewat rute terpendek',
  'Tekun': 'Selesaikan 25 sesi',
  'Detektif': 'Jawab 5 teka-teki logika dengan benar',
  'Mata jeli': 'Temukan seluruh perbedaan',
  'Hemat energi': 'Padamkan semua lampu',
  'Ahli silang': 'Tuntaskan Susun Kata',
  'Terhubung': 'Sambungkan semua penerima',
  'Daya ingat': 'Tuntaskan 5 ronde Ingat Pola',
};
Future<Bank> loadBank() async => Bank(
  await Future.wait([
    for (final file in ['sudoku', 'vocab', 'guess', 'words'])
      rootBundle.loadString('assets/content/$file.txt'),
  ]),
);
typedef Writer = Future<void> Function(String json, Data? event);

class Player extends ChangeNotifier {
  final Bank bank;
  final Data state;
  final Writer write;
  Player(this.bank, this.write, [Data? restored])
    : state =
          restored ??
          {
            'version': 2,
            'name': 'Pemain',
            'xp': 0,
            'gold': 0,
            'active': <String, dynamic>{},
            'stats': <String, dynamic>{},
            'owned': [],
            'wear': <String, dynamic>{},
            'badges': <String, dynamic>{},
            'pins': [],
            'sound': true,
            'haptic': true,
            'still': false,
            'assist': false,
          } {
    final old = state['version'] == 1;
    if (!old && state['version'] != 2) {
      throw StateError('Format profil belum didukung');
    }
    Data valid(dynamic entries) {
      final result = <String, dynamic>{};
      if (entries is Map) {
        for (final key in entries.keys) {
          final game = Game.values.where((g) => g.name == key).firstOrNull;
          if (game != null && Round.canResume(game, entries[key])) {
            result[game.name] = entries[key];
          } else {
            damaged++;
          }
        }
      }
      return result;
    }

    final history = state['recent'];
    if (history is Map) {
      for (int i = 0; i < 3; i++) {
        final values = history['$i'];
        if (values is List) {
          bank.recent[i] = values.whereType<String>().take(25).toList();
        }
      }
    }
    state['legacy'] = valid(old ? state['active'] : state['legacy']);
    state['active'] = old ? <String, dynamic>{} : valid(state['active']);
    state['version'] = 2;
  }
  int damaged = 0;
  Data get legacy => state['legacy'];

  static Future<Player> open() async {
    final bank = await loadBank();
    final db = await openDatabase(
      'logiq.db',
      version: 1,
      onCreate: (db, v) async {
        await db.execute(
          'CREATE TABLE player(id INTEGER PRIMARY KEY, snapshot TEXT NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE ledger(id TEXT PRIMARY KEY, gold INTEGER, xp INTEGER, info TEXT)',
        );
      },
    );
    final records = await db.query('player');
    final Data? saved = records.isEmpty
        ? null
        : jsonDecode(records.first['snapshot'] as String);
    var previous = records.firstOrNull?['snapshot'];
    return Player(bank, (json, event) async {
      await db.transaction((txn) async {
        // Reject a stale engine after the Android task has been recreated.
        if ((await txn.query('player')).firstOrNull?['snapshot'] != previous) {
          throw StateError('Profil sudah berubah');
        }
        if (event != null) await txn.insert('ledger', event);
        await txn.insert('player', {
          'id': 1,
          'snapshot': json,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      });
      previous = json;
    }, saved);
  }

  Data get active => state['active'];
  Data get stats => state['stats'];
  Data get wear => state['wear'];
  Data get earned => state['badges'];
  List get pins => state['pins'];
  List get owned => state['owned'];
  int get gold => state['gold'];
  (int, int, int) get progress {
    int remaining = state['xp'], level = 1;
    while (remaining >= 90 + level * 10) {
      remaining -= 90 + level * 10;
      level++;
    }
    return (level, remaining, 90 + level * 10);
  }

  late Future<void> _queue = Future.value();
  String? error;
  final _live = <Game, Round>{};
  final _started = Expando<bool>();
  // Compute changes in commit order. A rejected operation is never replayed
  // by a later settings write or a callback for an older round.
  Future<bool> _serial(Future<bool> Function() operation) {
    final result = _queue.then((_) async {
      try {
        return await operation();
      } catch (_) {
        error = 'Penyimpanan gagal. Coba lagi.';
        return false;
      }
    });
    _queue = result.then((_) {});
    return result;
  }

  Future<bool> _commit(Data changes, [Data? event]) async {
    await write(jsonEncode({...state, ...changes}), event);
    state.addAll(changes);
    error = null;
    return true;
  }

  Future<bool> setting(String key, bool value) {
    state[key] = value;
    notifyListeners();
    return save();
  }

  Future<bool> save() => _serial(() => _commit({}));

  Future<bool> recover(String key, bool keep, {bool replace = false}) =>
      _serial(() async {
        if (!legacy.containsKey(key) ||
            (keep && active.containsKey(key) && !replace)) {
          return false;
        }
        return _commit({
          'legacy': {...legacy}..remove(key),
          if (keep)
            'active': ({...active}
              ..remove(key)
              ..[key] = legacy[key]),
        });
      });

  Future<bool> begin(Round s) => _serial(() async {
    if (_started[s] == true || s.done || _live.containsKey(s.game)) {
      return false;
    }
    final key = s.game.name;
    if (active.containsKey(key) || s.game == Game.guess) {
      await _commit({
        'active': {...active}..remove(key),
        if (s.game == Game.guess)
          'recent': {
            for (final e in bank.recent.entries) '${e.key}': [...e.value],
          },
      });
    }
    _started[s] = true;
    _live[s.game] = s;
    return true;
  });

  Future<bool> removeColorSave() => _serial(() async {
    if (!active.containsKey('color')) return false;
    return _commit({
      'active': {...active}..remove('color'),
    });
  });

  void discard(Round s) {
    if (_live[s.game] == s) _live.remove(s.game);
  }

  Future<bool> storeRound(Round s) {
    final Data frozen = jsonDecode(jsonEncode(s.data));
    return _serial(() async {
      if (_live[s.game] != s || s.done || !Round.canResume(s.game, frozen)) {
        return false;
      }
      await _commit({
        'active': {...active, s.game.name: frozen},
      });
      discard(s);
      return true;
    });
  }

  Future<bool> record(Round round) => _serial(() async {
    if (!round.done || _live[round.game] != round) return false;
    if (!round.failed) {
      final draft = _draft();
      final event = draft._award(round);
      await _commit(draft._economy, event);
    }
    discard(round);
    return true;
  });
  // Keep profile edits made during I/O independent of ledger commits.
  Data get _economy => {
    for (final k in [
      'stats',
      'gold',
      'xp',
      'badges',
      'pins',
      'owned',
      'en',
      'jp',
    ])
      k: state[k],
  };
  Player _draft() => Player(bank, write, {
    'version': 2,
    ...jsonDecode(jsonEncode(_economy)) as Data,
  });
  Data _award(Round round) {
    final d = round.data, key = round.game.name;
    final (xp, gold) = round.reward;
    state['gold'] += gold;
    state['xp'] += xp;
    final Data stat = stats[key] ??= <String, dynamic>{'count': 0};
    stat['count']++;
    if (round.game == Game.vocab) state[round.level < 3 ? 'en' : 'jp'] = true;
    final mode = round.game.levels[round.level];
    if (isBest(round)) {
      stat[mode] = round.metric;
      if (round.game == Game.lights) stat['time$mode'] = round.elapsed;
    }
    unlock('Langkah Pertama', true);
    unlock('Poliglot', state['en'] == true && state['jp'] == true);
    unlock('Penjelajah', Game.catalog.every((g) => stats.containsKey(g.name)));
    unlock('Hemat energi', round.game == Game.lights);
    unlock('Ahli silang', round.game == Game.crossword);
    unlock('Terhubung', round.game == Game.signal);
    unlock('Sempurna', round.isQuiz && round.score == round.questions.length);
    unlock('Detektif', round.game == Game.logic && round.score == 5);
    unlock('Mata jeli', round.game == Game.differences);
    unlock('Daya ingat', round.game == Game.memory);
    unlock('Navigator', round.game == Game.maze && d['moves'] == d['best']);
    unlock(
      'Tekun',
      stats.values.fold<int>(0, (n, s) => n + (s['count'] as int)) >= 25,
    );
    return {
      'id': 'reward/${d['id']}',
      'gold': gold,
      'xp': xp,
      'info': '$key/$mode',
    };
  }

  bool isBest(Round s) {
    final mode = s.game.levels[s.level], stat = stats[s.game.name];
    final int? best = stat?[mode];
    if (best == null) return true;
    if (s.game == Game.lights && s.metric == best) {
      return s.elapsed < stat['time$mode'];
    }
    return s.isQuiz ? s.metric > best : s.metric < best;
  }

  String recordText(Game g, String mode) {
    final stat = stats[g.name];
    if (g == Game.lights) {
      return '${stat[mode]} langkah · ${stat['time$mode']} detik';
    }
    return '${stat[mode]} ${g == Game.guess || g == Game.logic || g == Game.math || g == Game.vocab ? 'benar' : 'detik'}';
  }

  void unlock(String name, bool yes) {
    if (yes && !earned.containsKey(name)) {
      earned[name] = DateTime.now().toIso8601String().split('T').first;
      if (pins.length < 3) pins.add(name);
    }
  }

  Future<bool> buy(String id) => _serial(() async {
    final item = shop[id];
    if (item == null || owned.contains(id) || gold < item.cost) return false;
    final draft = _draft();
    draft.owned.add(id);
    draft.state['gold'] -= item.cost;
    draft.unlock('Kolektor', draft.owned.length >= 3);
    return _commit(draft._economy, {
      'id': 'buy/$id',
      'gold': -item.cost,
      'xp': 0,
      'info': item.slot,
    });
  });

  Future<bool> equip(String id) => _serial(() async {
    if (!owned.contains(id)) return false;
    final slot = shop[id]!.slot;
    final next = {...wear};
    if (next[slot] == id) {
      next.remove(slot);
    } else {
      next[slot] = id;
    }
    return _commit({'wear': next});
  });
}
