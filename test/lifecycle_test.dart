import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logiq/games.dart';
import 'package:logiq/player.dart';
import 'package:logiq/play.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Bank bank;
  setUpAll(() async {
    bank = await loadBank();
  });
  for (final game in [Game.sudoku, Game.chain]) {
    testWidgets('Tanpa simpan ${game.title}', (t) async {
      String disk = '';
      final p = Player(bank, (json, _) async {
        disk = json;
      });
      final s = Round.create(game, 1, bank, 345);
      await p.save();
      await p.begin(s);
      await t.pumpWidget(MaterialApp(home: Play(p, s)));
      await t.pump(const Duration(seconds: 7));
      expect(s.elapsed, 7);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await t.pump(const Duration(seconds: 60));
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pump();
      expect(s.elapsed, 7);
      if (s.timed) expect(s.remaining, 13);
      for (int i = 0; i < 3; i++) {
        await t.tap(find.text('Lanjutkan'));
        await t.pump();
        await t.pump(const Duration(seconds: 1));
        expect(s.elapsed, 8 + i);
        if (s.timed) expect(s.remaining, 12 - i);
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        await t.pump(const Duration(seconds: 60));
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await t.pump();
        expect(s.elapsed, 8 + i);
      }
      await t.pumpWidget(const SizedBox());
      await t.pump();
      final restored = Player(bank, p.write, jsonDecode(disk));
      expect(restored.active, isEmpty);
    });
  }

  testWidgets(
    'Setiap kata mendapat 20 detik penuh meski dikirim di tengah detik',
    (t) async {
      final p = Player(bank, (_, _) async {});
      final s = Round.create(Game.chain, 1, bank, 18);
      s.data['used'] = ['buku'];
      await p.begin(s);
      await t.pumpWidget(MaterialApp(home: Play(p, s)));
      await t.pump(const Duration(milliseconds: 7800));
      await t.enterText(find.byType(TextField), 'ular');
      await t.tap(find.text('Jawab'));
      await t.pump(const Duration(milliseconds: 990));
      expect(s.remaining, 20);
      expect(find.text('20 detik'), findsOneWidget);
      await t.pump(const Duration(milliseconds: 10));
      expect(s.remaining, 19);
      expect(find.text('19 detik'), findsOneWidget);
      await t.pump(const Duration(seconds: 19));
      await t.pumpAndSettle();
      expect(s.done, true);
      expect(s.failed, true);
      expect(p.stats, isEmpty);
      expect(p.gold, 0);
      await t.pumpWidget(const SizedBox());
    },
  );
}
