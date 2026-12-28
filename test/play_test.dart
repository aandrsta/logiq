import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logiq/games.dart';
import 'package:logiq/main.dart';
import 'package:logiq/player.dart';
import 'package:logiq/play.dart';
import 'package:logiq/challenges.dart';
import 'package:logiq/art.dart';
import 'package:logiq/crossword.dart';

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
    await t.pumpWidget(MaterialApp(theme: logiqTheme(false), home: Play(p, s)));
    return s;
  }

  testWidgets('Geser rel satu takik, lalu kembali tanpa membuka ronde', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    await t.pumpWidget(Logiq(player()..state['still'] = false));
    final rail = find.byKey(const ValueKey('rel'));
    expect(find.bySemanticsLabel('Pilih permainan'), findsOneWidget);
    final center = t.getCenter(rail);
    await t.drag(rail, const Offset(28, 0));
    await t.pumpAndSettle();
    expect(find.text('Lampu Logika'), findsOneWidget);
    expect(t.getCenter(rail), center);
    await t.drag(rail, const Offset(-28, 0));
    await t.pumpAndSettle();
    expect(find.text('Math Quiz'), findsOneWidget);
    expect(find.byType(Play), findsNothing);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Daftar petunjuk mengubah arah tanpa menghalangi jeda', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    final s = await display(t, Game.crossword, 0);
    final other = s.entries.firstWhere((e) => e != s.entry);
    await t.tap(find.text('Pilih kata'));
    await t.pumpAndSettle();
    await t.tap(find.text(other.clue));
    await t.pumpAndSettle();
    expect(s.entry, other);
    await t.tap(find.text('Pilih kata'));
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('Jeda'));
    await t.pumpAndSettle();
    expect(find.text('Permainan dijeda'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('Rel, kategori dan daftar berbagi pilihan game', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    await t.pumpWidget(Logiq(player()));
    expect(find.text('Pemain'), findsNothing);
    for (final page in ['Beranda', 'Toko', 'Profil']) {
      expect(find.text(page), findsOneWidget);
      expect(
        t.getSize(find.bySemanticsLabel(page)).height,
        greaterThanOrEqualTo(48),
      );
    }
    expect(find.text('Math Quiz'), findsOneWidget);
    await t.tap(find.byTooltip('Game berikutnya'));
    await t.pumpAndSettle();
    expect(find.text('Lampu Logika'), findsOneWidget);
    await t.tap(find.byTooltip('Game sebelumnya'));
    await t.pumpAndSettle();
    expect(find.text('Math Quiz'), findsOneWidget);
    await t.tap(find.text('Semua'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(ListTile, 'Angka'));
    await t.pumpAndSettle();
    expect(find.text('2 game'), findsOneWidget);
    await t.tap(find.byTooltip('Pilih game acak'));
    await t.pumpAndSettle();
    expect(find.text('Sudoku'), findsOneWidget);
    for (final label in ['Daftar', 'Rel']) {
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
    await t.tap(find.bySemanticsLabel('Jeda'));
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

  testWidgets(
    'Pembelian gagal dapat dicoba lagi dan dipasang setelah tersimpan',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 844);
      addTearDown(t.view.reset);
      int attempts = 0;
      final p =
          Player(bank, (_, event) async {
              if (event != null && ++attempts == 1) throw StateError('disk');
            })
            ..state['gold'] = 50
            ..state['still'] = true;
      await t.pumpWidget(Logiq(p));
      Future<void> tap(String label) async {
        await t.tap(
          find.byType(AlertDialog).evaluate().isEmpty
              ? find.text(label).first
              : find.widgetWithText(FilledButton, label).last,
        );
        await t.pumpAndSettle();
      }

      await tap('Toko');
      await tap('Baret stroberi');
      await tap('Beli');
      await tap('Beli');
      expect(p.owned, isEmpty);
      expect(p.gold, 50);
      await tap('Coba lagi');
      await tap('Beli');
      expect(p.gold, 25);
      expect(p.owned, contains('Baret stroberi'));
      expect(p.wear, isEmpty);
      await tap('Pasang');
      expect(p.wear['Topi'], 'Baret stroberi');
      expect(attempts, 2);
      await t.pumpWidget(const SizedBox());
    },
  );

  testWidgets('Profil, pengaturan dan lemari pada layar pendek', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 540);
    t.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(t.view.reset);
    final p = player()..state['name'] = 'ABCDEFGHIJKLMNOPQR';
    await t.pumpWidget(Logiq(p));
    Future<void> tap(String title) async {
      final label = find.text(title);
      if (label.evaluate().isEmpty) {
        await t.scrollUntilVisible(
          label,
          165,
          scrollable: find.byType(Scrollable).first,
        );
      }
      await t.ensureVisible(label);
      await t.pumpAndSettle();
      await t.tap(label);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull, reason: title);
    }

    await tap('Profil');
    await tap('Rekor');
    await tap('Pengaturan');
    final sound = p.state['sound'];
    final haptic = p.state['haptic'];
    await tap('Suara');
    expect(p.state['sound'], !sound);
    expect(p.state['haptic'], haptic);
    await tap('Getaran');
    expect(p.state['haptic'], !haptic);
    await tap('Toko');
    await tap('Lemari');
    await tap('Buka katalog');
    await t.pumpWidget(const SizedBox());
  });

  for (final size in const [
    Size(320, 540),
    Size(360, 640),
    Size(390, 844),
    Size(412, 880),
    Size(640, 320),
  ]) {
    testWidgets('Semua permainan, teks normal · $size', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      addTearDown(t.view.reset);
      await t.pumpWidget(Logiq(player()));
      await t.pumpAndSettle();
      expect(
        t.getSize(find.byKey(const ValueKey('rel'))).height,
        greaterThanOrEqualTo(48),
      );
      for (final g in Game.catalog) {
        await t.pumpWidget(const SizedBox());
        await display(t, g, g.levels.length - 1);
        await t.pump(const Duration(milliseconds: 100));
        expect(t.takeException(), isNull, reason: g.name);
        expect(find.bySemanticsLabel('Jeda'), findsOneWidget);
      }
      await t.pumpWidget(const SizedBox());
    });
  }
  for (final w in [320.0, 360.0, 390.0, 412.0]) {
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
        await t.tap(find.bySemanticsLabel('Jeda'));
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
