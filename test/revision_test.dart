import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:logiq/challenges.dart';
import 'package:logiq/circuits.dart';
import 'package:logiq/crossword.dart';
import 'package:logiq/games.dart';
import 'package:logiq/main.dart';
import 'package:logiq/play.dart';
import 'package:logiq/puzzle_views.dart';
import 'package:logiq/player.dart';
import 'package:logiq/scenes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Bank bank;
  setUpAll(() async {
    bank = await loadBank();
  });
  Player fresh() => Player(bank, (_, _) async {})..state['still'] = true;
  test(
    'Lampu dan jalur selalu punya solusi legal, sambungan harus dua arah',
    () {
      expect(powered([1, 1, 8, 4], 2, 0), {0});
      expect(powered([1, 6, 1, 8], 2, 0), {0, 1, 3});
      for (int seed = 0; seed < 300; seed++) {
        final s = Round.create(Game.lights, seed % 3, bank, seed);
        expect(trivial(s.tiles, s.size), false);
        final initial = [...s.tiles];
        s.press(0);
        expect(
          s.tiles.indexed.where((p) => initial[p.$1] != p.$2).map((e) => e.$1),
          [0, 1, s.size],
        );
        expect(s.validCircuit, true);
        s.undoLight();
        expect(s.tiles, initial);
        s.press(1);
        s.restartLights();
        expect(s.tiles, initial);
        for (final i in s.data['solution']) {
          s.press(i);
        }
        expect(s.done, true);
        final t = Round.create(Game.signal, seed % 3, bank, seed);
        expect(t.validCircuit, true);
        for (int i = 0; i < t.tiles.length; i++) {
          for (int j = 0; j < 3 && t.tiles[i] != t.data['solution'][i]; j++) {
            t.turn(i);
          }
        }
        expect(t.done, true);
        expect(t.lit.containsAll(t.receivers), true);
      }
    },
  );
  test('Rekor lampu mengutamakan langkah kemudian waktu', () async {
    final p = fresh();
    for (final (extra, seconds) in [(0, 12), (2, 3), (0, 9), (0, 11)]) {
      final s = Round.create(Game.lights, 0, bank, 2);
      await p.begin(s);
      s.data['elapsed'] = seconds;
      for (int i = 0; i < extra; i++) {
        s.press(0);
      }
      for (final i in s.data['solution']) {
        s.press(i);
      }
      await p.record(s);
      expect(p.stats['lights']['Mudah'], s.data['solution'].length);
    }
    expect(p.stats['lights']['timeMudah'], 9);
  });
  test(
    'TTS terhubung, petunjuk berisi, perpotongan konsisten, rak lengkap',
    () {
      for (final (id, entries) in layouts.indexed) {
        final s = Round.create(Game.crossword, id ~/ 3, bank, id);
        setupCrossword(s, Random(id), board: id);
        final used = <int, String>{};
        final reachable = {entries.first};
        for (int i = 0; i < entries.length; i++) {
          for (final e in entries) {
            if (reachable.any(
              (a) => a.cells(s.size).any(e.cells(s.size).contains),
            )) {
              reachable.add(e);
            }
          }
        }
        expect(reachable.length, entries.length);
        for (final e in entries) {
          expect(e.clue.length, greaterThan(8));
          expect(bank.dictionary, contains(e.word.toLowerCase()));
          for (final (j, c) in e.cells(s.size).indexed) {
            expect(c, lessThan(s.size * s.size));
            expect(used.putIfAbsent(c, () => e.word[j]), e.word[j]);
          }
        }
        expect(
          entries.fold<int>(0, (n, e) => n + e.word.length) - used.length,
          greaterThanOrEqualTo(entries.length - 1),
        );
        while (!s.done) {
          expect(s.validCrossword, true);
          final c = s.blanks.first;
          final j = s.rack.indexOf(used[c]);
          expect(j, isNonNegative);
          s.place(j);
          if (s.fill.isNotEmpty) {
            s.eraseLetter();
            s.shuffleRack(Random(c));
            s.place(s.rack.indexOf(used[c]));
          }
        }
        expect(s.score, entries.length);
      }
    },
  );
  test('BUKU berbagi B dengan BOLA, hapus dan bantuan menjaga kunci', () {
    final s = Round.create(Game.crossword, 0, bank, 22);
    setupCrossword(s, Random(1), board: 0);
    s.selectWord(0);
    expect(s.entry.word, 'BOLA');
    s.selectWord(0);
    for (final c in 'BUKU'.split('')) {
      s.place(s.rack.indexOf(c));
    }
    expect(s.entry.word, 'BOLA');
    expect(s.rack, unorderedEquals(['O', 'L', 'A']));
    s.place(0);
    s.eraseLetter();
    s.eraseLetter();
    expect(s.locked, contains(0));
    s.helpLetter();
    expect(s.locked, containsAll([0, 4]));
    expect(s.validCrossword, true);
  });
  test('Kamus, spasi, kapital, kata habis, dan waktu tetap', () {
    expect(bank.dictionary.length, greaterThan(2500));
    final s = Round.create(Game.chain, 1, bank, 3);
    s.data['used'] = ['buku'];
    s.data['elapsed'] = 9;
    expect(s.connect('makan', bank), startsWith('Awali'));
    expect(s.connect('uzzzzzz', bank), 'Kata ini belum ada di kamus Logiq');
    expect(s.remaining, 11);
    expect(s.connect('  UlAr ', bank), '');
    expect(s.remaining, 20);
    expect(s.connect('ROTI', bank), '');
    s.data['used'] = ['buku', 'ular', 'ragu'];
    expect(s.connect('ular', bank), 'Kata sudah dipakai');
    final tiny = Bank(['0', 'a', 'b', 'buku\nuz\napi\nikan']);
    expect(s.connect('uz', tiny), contains('skor tetap'));
    expect(s.score, 3);
    expect(s.data['used'].last, 'api');
  });
  test('Soal berjenjang dan tidak berulang selama enam ronde, bantuan mengurangi bonus benar', () {
    expect(bank.clues.map((q) => q[0]).toSet().length, bank.clues.length);
    expect(bank.clues.map((q) => q[1]).toSet().length, bank.clues.length);
    for (final row in bank.clues) {
      expect(row[1].length, greaterThan(9));
      expect(normal.asMap().containsKey(int.parse(row[2])), true);
      if (row[2] == '2') expect(row[1].length, greaterThan(35));
    }
    for (int level = 0; level < 3; level++) {
      final seen = <String>{};
      for (int k = 0; k < 6; k++) {
        final s = Round.create(Game.guess, level, bank, 1);
        while (!s.done) {
          expect(seen.add(s.current['a']), true);
          int count() => s.mask.replaceAll(RegExp('[ _]'), '').length;
          expect(count(), level == 0 ? 1 : 0);
          s.revealLetter();
          s.revealLetter();
          expect(count(), level == 0 ? 2 : 1);
          s.answer(s.current['alternatives']?.first ?? s.current['a']);
          s.next();
        }
        expect(s.reward, (20, 10));
      }
    }
  });
  test('Adegan dan variasi stabil termasuk versi lama', () {
    for (int l = 0; l < 3; l++) {
      final ids = <int>{};
      for (int seed = 0; seed < 50; seed++) {
        final s = Round.create(Game.differences, l, bank, seed);
        expect((s.data['scenes'] as List).toSet().length, 3);
        ids.addAll(s.data['scenes']);
        expect(hitSpot(s.scene, 0, 0), -1);
        final copy = Round(jsonDecode(jsonEncode(s.data)));
        expect(copy.scene.changes, s.scene.changes);
        expect(copy.validScenes, true);
        copy.data.remove('variants');
        copy.data['scenes'] = [3 * l, 3 * l + 1, 3 * l + 2];
        expect(copy.validScenes, true);
      }
      expect(ids.length, 9);
    }
  });
  for (final size in [
    const Size(320, 460),
    const Size(360, 540),
    const Size(412, 700),
    const Size(640, 320),
  ]) {
    testWidgets('Labirin $size, panah berbentuk T terbalik', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(t.view.reset);
      final s = Round.create(Game.maze, 2, bank, 4);
      await t.pumpWidget(MaterialApp(home: Play(fresh(), s)));
      Rect rect(String name) => t.getRect(find.byTooltip(name));
      final up = rect('Atas'),
          down = rect('Bawah'),
          left = rect('Kiri'),
          right = rect('Kanan');
      expect(up.width, inInclusiveRange(48, 56));
      expect(up.height, up.width);
      expect(up.center.dx, down.center.dx);
      expect(left.center.dy, down.center.dy);
      expect(right.center.dy, down.center.dy);
      expect(down.left - left.right, inInclusiveRange(12, 16));
      expect(right.left - down.right, inInclusiveRange(12, 16));
      expect(down.top - up.bottom, inInclusiveRange(12, 16));
      expect(down.bottom, lessThanOrEqualTo(size.height));
      expect(t.getRect(find.byType(InteractiveViewer)).top, greaterThan(0));
      for (final p in [
        Offset(left.center.dx, up.center.dy),
        Offset(right.center.dx, up.center.dy),
        Offset(down.center.dx, down.top - 5),
        Offset(down.left - 5, down.center.dy),
        Offset(right.left - 5, down.center.dy),
      ]) {
        await t.tapAt(p);
        await t.pump();
        expect(s.index, 0);
      }
      await t.tapAt(s.tiles[0] & 1 != 0 ? right.center : down.center);
      await t.pump();
      expect(s.data['moves'], 1);
      await t.tapAt(s.index == 1 ? left.center : up.center);
      await t.pump();
      expect(s.index, 0);
      expect(s.data['moves'], 2);
      await t.pumpWidget(const SizedBox());
    });
  }
  testWidgets(
    'Color lama terpisah, Buang perlu konfirmasi dan rekor tetap ada',
    (t) async {
      final p = fresh();
      final s = Round.create(Game.color, 1, bank, 42);
      p.stats['color'] = {'Sedang': 12, 'count': 1};
      await p.begin(s);
      await p.storeRound(s);
      await t.pumpWidget(Logiq(p));
      await t.pumpAndSettle();
      expect(Game.catalog, isNot(contains(Game.color)));
      for (final action in ['Batal', 'Buang']) {
        await t.tap(find.text('Buang'));
        await t.pumpAndSettle();
        expect(p.active.keys, ['color']);
        await t.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text(action),
          ),
        );
        await t.pumpAndSettle();
      }
      expect(p.active, isEmpty);
      expect(p.stats['color']['Sedang'], 12);
    },
  );

 testWidgets('Empat arah jalur sesuai sisi sambungan', (t)async{
   for(final bit in [1,2,4,8]){
     await t.pumpWidget(MaterialApp(home:Center(child:SizedBox.square(dimension:100,child:SignalTile(bit,true,false,false,(){})))));
     final line=find.descendant(of:find.byType(SignalTile),matching:find.byType(ColoredBox));
     final rect=t.getRect(line);
     final center=t.getCenter(find.byType(SignalTile));
     expect(rect.contains(center),true);
     for(final (side,delta) in [(1,const Offset(48,0)),(2,const Offset(0,48)),(4,const Offset(-48,0)),(8,const Offset(0,-48))]){
       expect(rect.contains(center+delta),side==bit);
     }
   }
 });
 testWidgets('Contoh interaktif memadamkan lima lampu dan bisa diulang',(t)async{
   await t.pumpWidget(const MaterialApp(home:Scaffold(body:LightDemo())));
   expect(find.byIcon(Icons.lightbulb),findsNWidgets(5));
   await t.tap(find.byIcon(Icons.lightbulb).at(2));await t.pump();
   expect(find.byIcon(Icons.lightbulb),findsNothing);
   await t.tap(find.byIcon(Icons.lightbulb_outline).at(4));await t.pump();
   expect(find.byIcon(Icons.lightbulb),findsNWidgets(5));
 });
 testWidgets('Sambung Kata sesudah ROTI, kata pertama terpisah',(t)async{
   final s=Round.create(Game.chain,0,bank,21);
   s.data['used']=['buku'];
   await t.pumpWidget(MaterialApp(home:Play(fresh(),s)));
   for(final word in ['Ular','roti']){
     await t.enterText(find.byType(TextField),word);
     await t.tap(find.text('Jawab'));await t.pump();
   }
   expect(find.text('Sekarang ketik kata berawalan I'),findsOneWidget);
   expect(find.text('Kata awal · BUKU'),findsOneWidget);
   expect(find.text('Jawabanmu · ULAR → ROTI'),findsOneWidget);
   await t.pumpWidget(const SizedBox());
 });
 test('Ronde baru yang dimainkan sebagian tetap persis setelah pemulihan manual',()async{
   for(final g in [Game.lights,Game.signal,Game.crossword,Game.guess]){
     String disk='';
     final p=Player(bank,(value,_)async{disk=value;});
     final s=Round.create(g,2,bank,99);
     await p.begin(s);
     switch(g){
       case Game.lights:s.press(2);
       case Game.signal:s.turn(7);
       case Game.crossword:s.helpLetter();s.place(1);
       case Game.guess:s.revealLetter();s.answer('zz');
       default:fail('Game salah');
     }
     await p.save();
     expect(jsonDecode(disk)['active'],isEmpty);
     expect(await p.storeRound(s),true);
     final restored=Player(bank,p.write,jsonDecode(disk));
     expect(restored.active[g.name],s.data);
     final copy=Round(restored.active[g.name]);
     expect(await restored.begin(copy),true);
     expect(jsonDecode(disk)['active'],isEmpty);
     if(g==Game.guess){
       final other=Round.create(g,2,bank,99);
       expect(other.questions.map((q)=>q['a']).toSet().intersection(copy.questions.map((q)=>q['a']).toSet()),isEmpty);
     }
   }
 });
}
