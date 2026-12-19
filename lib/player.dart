import 'dart:convert';

import 'package:flutter/services.dart';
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
  'Penjelajah': 'Selesaikan ketujuh game',
  'Kolektor': 'Miliki 3 kosmetik',
  'Navigator': 'Selesaikan labirin lewat rute terpendek',
  'Tekun': 'Selesaikan 25 sesi',
};
Future<Bank> loadBank() async => Bank(
  await Future.wait([
    for (final file in ['sudoku', 'vocab', 'guess', 'words'])
      rootBundle.loadString('assets/content/$file.txt'),
  ]),
);
typedef Writer = Future<void> Function(String json, Data? event);

class Player {
  final Bank bank;
  final Data state;
  final Writer write;
  Player(this.bank, this.write, [Data? restored])
    : state =
          restored ??
          {
            'version': 1,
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
          };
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
    if (saved != null && saved['version'] != 1) {
      throw StateError('Format profil belum didukung');
    }
    return Player(
      bank,
      (json, event) => db.transaction((txn) async {
        if (event != null) await txn.insert('ledger', event);
        await txn.insert('player', {
          'id': 1,
          'snapshot': json,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }),
      saved,
    );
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
  final _pending = <(String, Data?)>[];
  // Serialize immutable snapshots. Retry failed writes before any later snapshot.
  Future<void> save([Data? event]) {
    final snapshot = jsonEncode(state);
    _queue = _queue.then((_) async {
      if (_pending.isNotEmpty && _pending.last.$2 == null) {
        _pending.removeLast();
      }
      _pending.add((snapshot, event));
      try {
        while (_pending.isNotEmpty) {
          final (json, change) = _pending.first;
          await write(json, change);
          _pending.removeAt(0);
        }
        error = null;
      } catch (e) {
        error = 'Penyimpanan gagal. Coba lagi sebelum keluar.';
      }
    });
    return _queue;
  }

  Future<void> record(Round round) {
    final d = round.data, key = round.game.name;
    if (active[key]?['id'] != d['id']) return _queue;
    active.remove(key);
    if (!round.done) {
      active[key] = d;
      return save();
    }
    if (round.failed) return save();
    final (xp, gold) = round.reward;
    state['gold'] += gold;
    state['xp'] += xp;
    final Data stat = stats[key] ??= <String, dynamic>{'count': 0};
    stat['count']++;
    if (round.game == Game.vocab) state[round.level < 3 ? 'en' : 'jp'] = true;
    final metric = round.isQuiz ? round.score : round.elapsed;
    final String mode = round.game.levels[round.level];
    final int? best = stat[mode];
    if (best == null || (round.isQuiz ? metric > best : metric < best)) {
      stat[mode] = metric;
    }
    unlock('Langkah Pertama', true);
    unlock('Poliglot', state['en'] == true && state['jp'] == true);
    unlock('Penjelajah', stats.length == Game.values.length);
    unlock('Sempurna', round.isQuiz && round.score == round.questions.length);
    unlock('Navigator', round.game == Game.maze && d['moves'] == d['best']);
    unlock(
      'Tekun',
      stats.values.fold<int>(0, (n, s) => n + (s['count'] as int)) >= 25,
    );
    return save({
      'id': 'reward/${d['id']}',
      'gold': gold,
      'xp': xp,
      'info': '$key/$mode',
    });
  }

  void unlock(String name, bool yes) {
    if (yes && !earned.containsKey(name)) {
      earned[name] = DateTime.now().toIso8601String().split('T').first;
      if (pins.length < 3) pins.add(name);
    }
  }

  Future<void> begin(Round s) {
    active[s.game.name] = s.data;
    return record(s);
  }

  Future<void> buy(String id) {
    final item = shop[id];
    if (item == null || owned.contains(id) || gold < item.cost) return _queue;
    owned.add(id);
    state['gold'] -= item.cost;
    unlock('Kolektor', owned.length >= 3);
    return save({
      'id': 'buy/$id',
      'gold': -item.cost,
      'xp': 0,
      'info': item.slot,
    });
  }

  Future<void> equip(String id) {
    if (!owned.contains(id)) return _queue;
    final slot = shop[id]!.slot;
    if (wear[slot] == id) {
      wear.remove(slot);
    } else {
      wear[slot] = id;
    }
    return save();
  }
}

extension QuizType on Round {
  bool get isQuiz => data.containsKey('quiz');
}
