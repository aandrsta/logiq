import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logiq/games.dart';
import 'package:logiq/player.dart';
import 'package:logiq/main.dart';
import 'package:logiq/play.dart';

int solutions(List<int> board) {
  int index = -1, mask = 0, best = 10;
  for (int i = 0; i < 81; i++) {
    if (board[i] != 0) continue;
    int allowed = 0, n = 0;
    for (int v = 1; v <= 9; v++) {
      board[i] = v;
      if (!clash(board, i)) {
        allowed |= 1 << v;
        n++;
      }
    }
    board[i] = 0;
    if (n == 0) return 0;
    if (n < best) {
      best = n;
      mask = allowed;
      index = i;
      if (best == 1) break;
    }
  }
  if (index < 0) return 1;
  int total = 0;
  for (int v = 1; v <= 9 && total < 2; v++) {
    if ((mask & (1 << v)) != 0) {
      board[index] = v;
      total += solutions(board);
    }
  }
  board[index] = 0;
  return total;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Bank bank;
  late Player p;
  late String snapshot;
  late List<Data> events;
  setUpAll(() async {
    bank = await loadBank();
  });
  setUp(() {
    events = [];
    p = Player(bank, (s, e) async {
      snapshot = s;
      if (e != null) events.add(e);
    });
  });
  test('Semua paket lokal dan pilihan kuis', () {
    expect(bank.dictionary.length, greaterThanOrEqualTo(2000));
    expect(bank.clues.length, greaterThan(150));
    for (int i = 0; i < 8; i++) {
      final pack = bank.words.where((w) => w[0] == '$i');
      expect(pack.map((w) => w[1]).toSet().length, 100);
      expect(
        pack.every(
          (w) =>
              w.length == 5 && w[4].toLowerCase().contains(w[1].toLowerCase()),
        ),
        true,
      );
      if (i >= 3) expect(pack.every((w) => w[2].isNotEmpty), true);
    }
    for (final g in [Game.guess, Game.vocab, Game.math]) {
      for (int i = 0; i < g.levels.length; i++) {
        for (int seed = 0; seed < 30; seed++) {
          final s = Round.create(g, i, bank, seed);
          expect(
            s.questions.map((q) => q['q']).toSet().length,
            g == Game.guess ? 5 : 10,
          );
          for (final q in s.questions) {
            if (g != Game.guess) {
              expect(q['options'].toSet().length, 4);
              expect(q['options'], contains(q['a']));
            }
            s.answer(q['a']);
            s.next();
          }
          expect(s.reward, (30, 15));
        }
      }
    }
  });
  test('Pulihkan semua jenis sesi dan deteksi data rusak', () {
    for (final g in Game.values) {
      final s = Round.create(g, 0, bank, 19);
      final copy = jsonDecode(jsonEncode(s.data));
      expect(Round.canResume(g, copy), true);
      copy['level'] = 99;
      expect(Round.canResume(g, copy), false);
    }
  });
  test('Tiga kesempatan dan snapshot', () {
    var s = Round.create(Game.guess, 1, bank, 1);
    s.answer('xyz');
    s.answer('xyz');
    s = Round(jsonDecode(jsonEncode(s.data)));
    expect(s.data['feedback'], null);
    s.answer('xyz');
    expect(s.data['feedback'], false);
    s.next();
    expect(s.index, 1);
  });
  test('1000 labirin dan gradasi', () {
    for (int seed = 0; seed < 1000; seed++) {
      final s = Round.create(Game.maze, seed % 3, bank, seed);
      expect(s.data['best'], greaterThan(0));
      s.move(-1);
      expect(s.index, 0);
      final t = Round.create(Game.color, seed % 3, bank, seed);
      expect(ordered(t.tiles), false);
      for (int i = 0; i < t.tiles.length; i++) {
        if (corner(i, t.size)) expect(t.tiles[i], i);
        t.swap(i, t.tiles.indexOf(i));
      }
      expect(t.done, true);
    }
  });
  test('90 Sudoku unik, sel terkunci dan undo', () {
    expect(bank.boards.toSet().length, 90);
    for (final board in bank.boards) {
      final a = board.split('').map(int.parse).toList();
      expect(List.generate(81, (i) => clash(a, i)).any((v) => v), false);
      expect(solutions(a), 1);
    }
    final s = Round.create(Game.sudoku, 2, bank, 5);
    final i = s.tiles.indexOf(0), locked = s.tiles.indexWhere((v) => v > 0);
    s.digit(locked, 0, false);
    expect(s.tiles[locked], isNonZero);
    s.digit(i, 2, true);
    s.digit(i, 3, false);
    s.back();
    expect(s.tiles[i], 0);
    expect(s.data['notes'][i], 4);
  });
  test('Sambung kata dan batas waktu', () {
    final s = Round.create(Game.chain, 1, bank, 6);
    s.data['used'] = ['buku'];
    expect(s.connect('ular', bank), '');
    expect(s.connect('roti', bank), '');
    expect(s.connect('ular', bank), isNotEmpty);
    s.data['elapsed'] = 20;
    expect(s.failed, true);
  });
  test('Hadiah dan pembelian tidak ganda, muat ulang', () async {
    for (int i = 1; i <= 2; i++) {
      final s = Round.create(Game.math, 0, bank, i);
      await p.begin(s);
      while (!s.done) {
        s.answer(s.current['a']);
        s.next();
      }
      await Future.wait([p.record(s), p.record(s)]);
    }
    expect(p.gold, 30);
    await p.buy('Bintang');
    expect(p.owned, isEmpty);
    await Future.wait([p.buy('Baret stroberi'), p.buy('Baret stroberi')]);
    await p.equip('Baret stroberi');
    final restored = Player(bank, p.write, jsonDecode(snapshot));
    expect(restored.gold, 5);
    expect(restored.wear['Topi'], 'Baret stroberi');
    expect(events.length, 3);
    expect(restored.progress, (1, 60, 100));
  });
  testWidgets('Beranda, mulai, jeda, keluar, lanjutkan dan profil', (
    tester,
  ) async {
    p.state['still'] = true;
    await tester.pumpWidget(Logiq(p));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Math Quiz'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mudah'));
    await tester.pumpAndSettle();
    expect(find.byType(Play), findsOneWidget);
    await tester.tap(find.byIcon(Icons.pause));
    await tester.pump();
    await tester.tap(find.text('Simpan & keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjutkan · Math Quiz'));
    await tester.pumpAndSettle();
    expect(find.byType(Play), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Akhiri sesi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Akhiri'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Edit nama'), findsOneWidget);
  });
  test('Gagal tulis dapat dicoba lagi tanpa hadiah ganda', () async {
    bool offline = true;
    final player = Player(bank, (json, event) async {
      if (offline) throw StateError('disk full');
      snapshot = json;
      if (event != null) events.add(event);
    });
    final s = Round.create(Game.math, 0, bank, 26);
    await player.begin(s);
    while (!s.done) {
      s.answer(s.current['a']);
      s.next();
    }
    await player.record(s);
    expect(player.error, isNotNull);
    offline = false;
    await player.save();
    await player.record(s);
    expect(player.error, isNull);
    expect(events.length, 1);
    expect(jsonDecode(snapshot)['gold'], 15);
  });
  testWidgets('Beli dan pasang topi melalui toko', (tester) async {
    p.state['gold'] = 25;
    p.state['still'] = true;
    await tester.pumpWidget(Logiq(p));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Toko'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Baret stroberi'));
    await tester.pumpAndSettle();
    expect(p.gold, 25);
    await tester.ensureVisible(find.text('Beli').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beli').first);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Beli'),
      ),
    );
    await tester.pumpAndSettle();
    expect(p.gold, 0);
    expect(p.owned, contains('Baret stroberi'));
    await tester.ensureVisible(find.text('Pasang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pasang'));
    await tester.pumpAndSettle();
    expect(p.wear['Topi'], 'Baret stroberi');
  });
  testWidgets('Hasil kuis lengkap dan reward', (tester) async {
    final s = Round.create(Game.math, 1, bank, 6);
    await p.begin(s);
    await tester.pumpWidget(MaterialApp(home: Play(p, s)));
    await tester.pump();
    for (int i = 0; i < 10; i++) {
      await tester.tap(find.text(s.current['a']));
      await tester.pumpAndSettle();
      if (!s.done) {
        await tester.tap(find.text('Selanjutnya'));
        await tester.pumpAndSettle();
      }
    }
    expect(find.text('Sesi selesai!'), findsOneWidget);
    expect(p.gold, 15);
    expect(p.earned, contains('Sempurna'));
    await tester.pumpWidget(const SizedBox());
  });
  for (final game in Game.values) {
    testWidgets('Layar sempit ${game.name}', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final s = Round.create(game, game.levels.length - 1, bank, 8);
      await p.begin(s);
      await tester.pumpWidget(MaterialApp(home: Play(p, s)));
      await tester.pump();
      expect(tester.takeException(), null);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
