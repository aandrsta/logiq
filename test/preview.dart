// Run explicitly with flutter test --no-pub test/preview.dart.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logiq/main.dart';
import 'package:logiq/games.dart';
import 'package:logiq/player.dart';
import 'package:logiq/play.dart';
import 'package:logiq/art.dart';

void main() {
  testWidgets('Pratinjau LOGIQ ANALOG dari widget nyata', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    final bank = await loadBank();
    final p = Player(bank, (_, _) async {})
      ..state['still'] = true
      ..state['gold'] = 120
      ..state['xp'] = 410
      ..state['name'] = 'Rani';
    p.unlock('Langkah Pertama', true);
    p.unlock('Hemat energi', true);
    final key = GlobalKey();
    Future<void> show(Widget view) async {
      await t.pumpWidget(RepaintBoundary(key: key, child: view));
      await t.pumpAndSettle();
    }

    Future<void> shot(String name) async {
      await t.pumpAndSettle();
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await t.runAsync(() async {
        final img = await boundary.toImage(pixelRatio: 1.5);
        final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
        await File('docs/screens/analog-$name.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        img.dispose();
      });
    }

    await show(Logiq(p));
    await t.tap(find.byTooltip('Game berikutnya'));
    await shot('beranda');
    await t.tap(find.text('Main'));
    await shot('tingkat');
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.tap(find.text('Daftar'));
    await shot('daftar');
    await t.tap(find.bySemanticsLabel('Toko'));
    await t.pumpAndSettle();
    await t.tap(find.text('Baret stroberi'));
    await shot('toko');
    await t.tap(find.bySemanticsLabel('Profil'));
    await shot('profil');
    await t.tap(find.text('Pengaturan'));
    await shot('pengaturan');
    for (final game in Game.catalog) {
      final s = Round.create(game, game == Game.vocab ? 3 : 0, bank, 21);
      await p.begin(s);
      await show(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: logiqTheme(false),
          home: Play(p, s, key: ValueKey(game)),
        ),
      );
      if (game == Game.memory) await t.pump(const Duration(milliseconds: 800));
      await shot(game.name);
      if (game == Game.math) {
        for (int i = 0; i < 10; i++) {
          await t.tap(find.text(s.current['a']));
          await t.pumpAndSettle();
          if (!s.done) {
            await t.tap(find.text('Selanjutnya'));
            await t.pumpAndSettle();
          }
        }
        await shot('hasil');
      }
    }
    await t.pumpWidget(const SizedBox());
  });
}
