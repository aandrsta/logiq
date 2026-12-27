import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logiq/games.dart';
import 'package:logiq/main.dart';
import 'package:logiq/player.dart';
import 'package:logiq/play.dart';
import 'package:logiq/challenges.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Bank bank;
  setUpAll(() async {
    bank = await loadBank();
  });
  Player player() => Player(bank, (_, _) async {})..state['still'] = true;
  Future<Round> display(WidgetTester t, Game game, int level) async {
    final p = player();
    final s = Round.create(game, level, bank, 87);
    await p.begin(s);
    await t.pumpWidget(MaterialApp(home: Play(p, s)));
    return s;
  }

  testWidgets('Putar cincin satu langkah lalu geser pusat untuk kembali', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    final p = player()..state['still'] = false;
    await t.pumpWidget(Logiq(p));
    Offset icon(String id) => t.getCenter(find.byKey(ValueKey('dial-$id')));
    final top = icon('math');
    final center = (top + icon('guess')) / 2;
    await t.dragFrom(top, icon('memory') - top);
    await t.pumpAndSettle();
    expect(find.text('Lampu Logika'), findsOneWidget);
    expect((icon('lights') - top).distance, lessThan(1));
    await t.dragFrom(center, const Offset(120, 0));
    await t.pumpAndSettle();
    expect(find.text('Math Quiz'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Roda, kategori dan daftar berbagi pilihan game', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    await t.pumpWidget(Logiq(player()));
    expect(find.text('Pemain'), findsNothing);
    for (final page in ['Beranda', 'Toko', 'Profil']) {
      expect(find.text(page), findsNothing);
      expect(
        t.getSize(find.bySemanticsLabel(page)).height,
        greaterThanOrEqualTo(48),
      );
    }
    expect(find.text('Math Quiz'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('dial-lights')));
    await t.pumpAndSettle();
    expect(find.text('Lampu Logika'), findsOneWidget);
    await t.tap(find.byTooltip('Game sebelumnya'));
    await t.pumpAndSettle();
    expect(find.text('Math Quiz'), findsOneWidget);
    await t.tap(find.text('Angka'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('dial-lights')), findsNothing);
    await t.tap(find.byTooltip('Pilih game acak'));
    await t.pumpAndSettle();
    expect(find.text('Sudoku'), findsOneWidget);
    for (final label in ['Daftar', 'Roda']) {
      await t.tap(find.text(label));
      await t.pumpAndSettle();
    }
    for (final page in ['Profil', 'Beranda']) {
      await t.tap(find.bySemanticsLabel(page));
      await t.pumpAndSettle();
    }
    expect(find.text('Sudoku'), findsOneWidget);
    await t.tap(find.text('Main'));
    await t.pumpAndSettle();
    expect(find.text(Game.sudoku.help), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Putar ulang dari awal, blokir input dan jaga jawaban parsial', (
    t,
  ) async {
    final s = await display(t, Game.memory, 0);
    final cells = find.descendant(
      of: find.byType(GridView),
      matching: find.byType(InkWell),
    );
    await t.tap(cells.at(s.sequence[0]), warnIfMissed: false);
    expect(s.partial, isEmpty);
    await t.pump(const Duration(milliseconds: 1650));
    expect(find.text('2'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 5));
    expect(s.showing, true);
    await t.tap(find.text('Lanjutkan'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 710));
    expect(find.text('1'), findsOneWidget);
    await t.pump(const Duration(seconds: 4));
    expect(s.showing, false);
    await t.tap(cells.at(s.sequence[0]));
    await t.pump();
    await t.tap(find.byTooltip('Jeda'));
    await t.pumpAndSettle();
    await t.tap(find.text('Lanjutkan'));
    await t.pumpAndSettle();
    expect(s.partial, [s.sequence[0]]);
    expect(find.text('Giliranmu'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Geser bukan tap, zoom dan koordinat kedua gambar selaras', (
    t,
  ) async {
    final s = await display(t, Game.differences, 2);
    final viewers = t
        .widgetList<InteractiveViewer>(find.byType(InteractiveViewer))
        .toList();
    final controller = viewers.first.transformationController!;
    expect(controller, same(viewers.last.transformationController));
    final (x, y, _) = s.scene.changes.first;
    final first = find.byKey(const ValueKey('first')),
        second = find.byKey(const ValueKey('second'));
    final size = t.getSize(first);
    final target = Offset(size.width * x / 160, size.height * y / 90);
    final a = t.getTopLeft(first), b = t.getTopLeft(second);
    controller.value = Matrix4.identity()
      ..translateByDouble(-target.dx, -target.dy, 0, 1)
      ..scaleByDouble(2, 2, 1, 1);
    await t.pump();
    await t.dragFrom(a + target, const Offset(40, 0));
    await t.pumpAndSettle();
    expect(s.score, 0);
    controller.value = Matrix4.identity()
      ..translateByDouble(-target.dx + 12, -target.dy + 6, 0, 1)
      ..scaleByDouble(2, 2, 1, 1);
    await t.pump();
    for (final origin in [b, a]) {
      await t.tapAt(origin + target + const Offset(12, 6));
      await t.pump();
      expect(s.found, [0]);
    }
    await t.pumpWidget(const SizedBox());
  });

  testWidgets(
    'Back, batal akhiri, simpan gagal lalu coba lagi sambil menunggu disk',
    (t) async {
      final gate = Completer<void>();
      int calls = 0;
      final p = Player(bank, (json, event) async {
        if (++calls == 1) throw StateError('full');
        await gate.future;
      })..state['still'] = true;
      await t.pumpWidget(Logiq(p));
      for (final label in ['Math Quiz', 'Mudah']) {
        await t.tap(find.text(label));
        await t.pumpAndSettle();
      }
      await t.tap(find.byTooltip('Kembali'));
      await t.pumpAndSettle();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await t.tap(find.text('Akhiri sesi'));
      await t.pumpAndSettle();
      await t.tap(find.text('Batal'));
      await t.pumpAndSettle();
      expect(find.text('Permainan dijeda'), findsOneWidget);
      await t.tap(find.text('Simpan & keluar'));
      await t.pumpAndSettle();
      expect(p.active, isEmpty);
      await t.tap(find.text('Coba lagi'));
      await t.tap(find.text('Coba lagi'));
      await t.pumpAndSettle();
      expect(calls, 2);
      expect(find.byType(Play), findsOneWidget);
      gate.complete();
      await t.pumpAndSettle();
      expect(p.active.keys, ['math']);
      expect(find.byType(Play), findsNothing);
    },
  );
  testWidgets('Labirin membedakan geser satu langkah dan mode zoom', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(420, 940);
    addTearDown(t.view.reset);
    final s = await display(t, Game.maze, 0);
    final board = find.byType(InteractiveViewer);
    final right = (s.tiles.first & 1) != 0;
    final delta = right ? const Offset(80, 0) : const Offset(0, 80);
    await t.dragFrom(t.getCenter(board), delta);
    await t.pumpAndSettle();
    expect(s.index, right ? 1 : s.size);
    final zoom = find.text('Mode zoom');
    await t.ensureVisible(zoom);
    await t.tap(zoom);
    await t.pumpAndSettle();
    await t.drag(board, -delta);
    await t.pumpAndSettle();
    expect(s.data['moves'], 1);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Pilihan game dengan simpanan meminta izin sebelum diganti', (
    t,
  ) async {
    final p = player();
    final s = Round.create(Game.math, 0, bank, 2);
    await p.begin(s);
    await p.storeRound(s);
    await t.pumpWidget(Logiq(p));
    for (final label in ['Math Quiz', 'Sedang', 'Batal']) {
      await t.tap(find.text(label));
      await t.pumpAndSettle();
    }
    expect(p.active['math']['id'], 2);
    for (final label in ['Math Quiz', 'Sedang', 'Ganti']) {
      await t.tap(find.text(label));
      await t.pumpAndSettle();
    }
    expect(p.active, isEmpty);
    expect(t.widget<Play>(find.byType(Play)).round.level, 1);
    await t.pumpWidget(const SizedBox());
  });

  for (final w in [320.0, 360.0, 412.0]) {
    testWidgets('Lebar $w dp · teks besar · keyboard · jeda dan hasil', (
      t,
    ) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = Size(w, 640);
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(t.view.reset);
      await t.pumpWidget(Logiq(player()));
      await t.pumpAndSettle();
      for (final page in ['Toko', 'Profil', 'Beranda']) {
        await t.tap(find.bySemanticsLabel(page));
        await t.pumpAndSettle();
        await t.fling(
          find.byType(ListView).first,
          const Offset(0, -1800),
          2400,
        );
        await t.pumpAndSettle();
      }
      expect(t.takeException(), isNull, reason: 'beranda dan toko');
      for (final g in Game.values) {
        await t.pumpWidget(const SizedBox());
        final s = await display(t, g, g.levels.length - 1);
        expect(t.takeException(), isNull, reason: g.name);
        if (g == Game.guess || g == Game.chain) {
          await t.ensureVisible(find.byType(TextField));
          await t.showKeyboard(find.byType(TextField));
          t.view.viewInsets = const FakeViewPadding(bottom: 265);
          await t.pumpAndSettle();
          await t.enterText(find.byType(TextField), 'zz');
          await t.pumpAndSettle();
          expect(t.getBottomRight(find.text('Jawab')).dy, lessThan(375));
          await t.tap(find.text('Jawab'));
          await t.pump();
          t.view.resetViewInsets();
        }
        await t.tap(find.byTooltip('Jeda'));
        await t.pumpAndSettle();
        expect(find.text('Permainan dijeda'), findsOneWidget);
        if (g == Game.chain) {
          await t.tap(find.text('Lanjutkan'));
          await t.pump(const Duration(seconds: 21));
          await t.pumpAndSettle();
          expect(s.failed, true);
          expect(find.text('Waktu habis'), findsOneWidget);
        }
      }
      await t.pumpWidget(const SizedBox());
    });
  }
}
