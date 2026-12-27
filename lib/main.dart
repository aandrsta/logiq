import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import 'art.dart';
import 'catalog.dart';
import 'games.dart';
import 'game_selector.dart';
import 'player.dart';
import 'play.dart';
import 'puzzle_views.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: ink,
        body: Center(
          child: CircularProgressIndicator(
            color: panel,
            semanticsLabel: 'Membuka profil',
          ),
        ),
      ),
    ),
  );
  try {
    runApp(Logiq(await Player.open()));
  } catch (_) {
    runApp(
      MaterialApp(
        theme: logiqTheme(false),
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: main,
              child: const Text('Profil gagal dibuka · Coba lagi'),
            ),
          ),
        ),
      ),
    );
  }
}

class Logiq extends StatelessWidget {
  final Player player;
  const Logiq(this.player, {super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: player,
    builder: (_, child) => MaterialApp(
      title: 'Logiq',
      debugShowCheckedModeBanner: false,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations:
              player.state['still'] || MediaQuery.disableAnimationsOf(context),
        ),
        child: child!,
      ),
      theme: logiqTheme(player.state['sound']),
      home: Home(player),
    ),
  );
}

class Home extends StatefulWidget {
  final Player player;
  const Home(this.player, {super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  Player get p => widget.player;
  int page = 0;
  String filter = 'Semua', category = 'Semua';
  bool listMode = false;
  late Game selected = Game.catalog.firstWhere(
    (g) => g.name == p.active.keys.where((k) => k != 'color').lastOrNull,
    orElse: () => Game.catalog.first,
  );
  String profileTab = 'Pencapaian';
  String badge = badges.keys.first;
  String? trial;
  bool closet = false;
  final scroll = ScrollController();
  double position = 0;
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void select(int i) {
    if (page == 0 && scroll.hasClients) position = scroll.offset;
    setState(() {
      page = i;
      trial = null;
      closet = false;
      category = 'Semua';
    });
    if (scroll.hasClients) scroll.jumpTo(0);
    if (i == 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && scroll.hasClients) {
          scroll.jumpTo(position.clamp(0.0, scroll.position.maxScrollExtent));
        }
      });
    }
  }

  Future<void> update([Future<void>? action]) async {
    await (action ?? p.save());
    if (mounted) setState(() {});
  }

  Future<void> launch(Game game, {bool resume = false}) async {
    if (launching) return;
    launching = true;
    try {
      await choose(game, resume);
    } finally {
      launching = false;
    }
  }

  bool launching = false;
  Future<void> choose(Game game, bool resume) async {
    final saved = p.active[game.name];
    int? level;
    if (!resume) {
      level = await showModalBottomSheet<int>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        sheetAnimationStyle: p.state['still']
            ? AnimationStyle.noAnimation
            : null,
        builder: (context) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            18,
            0,
            18,
            24 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  GameIcon(game),
                  const SizedBox(width: 14),
                  Expanded(child: Text(game.title, style: heading)),
                ],
              ),
              const SizedBox(height: 10),
              Text(game.help),
              const SizedBox(height: 10),
              if (game == Game.lights)
                const LightDemo()
              else if (game == Game.chain)
                chainExample()
              else
                Box(
                  Text(
                    'Contoh  ·  ${game.example}',
                    style: const TextStyle(
                      color: graphite,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  color: silver,
                  padding: const EdgeInsets.all(12),
                ),
              const SizedBox(height: 10),
              if (game != Game.chain)
                Text(
                  '${game.byScore
                      ? (game == Game.guess || game == Game.logic)
                            ? '5 soal · '
                            : '10 soal · '
                      : ''}Tanpa batas waktu',
                  style: const TextStyle(color: soft),
                ),
              const SizedBox(height: 16),
              if (saved != null) ...[
                FilledButton(
                  onPressed: () => Navigator.pop(context, -1),
                  child: Text('Lanjutkan · ${game.levels[saved['level']]}'),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Mulai baru akan menggantikan sesi ini.',
                  style: TextStyle(color: graphite),
                ),
              ],
              const Text('PILIH TINGKAT', style: label),
              for (final (i, l) in game.levels.indexed)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Material(
                    color: panel,
                    shape: const RoundedRectangleBorder(
                      borderRadius: controlRadius,
                      side: BorderSide(color: silver),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                      title: Text(
                        l,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        game.levelInfo(i),
                        style: const TextStyle(color: soft),
                      ),
                      trailing: FilledButton(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        onPressed: () => Navigator.pop(context, i),
                        child: const Text('Mulai'),
                      ),
                      onTap: () => Navigator.pop(context, i),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
      if (level == null || !mounted) return;
      if (level >= 0 &&
          saved != null &&
          !await confirm(
            context,
            'Ganti sesi?',
            'Progres sesi ${game.title} yang lama akan hilang.',
            'Ganti',
          )) {
        return;
      }
    }
    final s = resume || level == -1
        ? Round(saved)
        : Round.create(
            game,
            level!,
            p.bank,
            DateTime.now().microsecondsSinceEpoch,
          );
    if (!await p.begin(s)) {
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Ronde belum dibuka. Simpanan tetap utuh. Pilih game untuk mencoba lagi.',
            ),
          ),
        );
      }
      return;
    }
    if (!mounted) return;
    final result = await Navigator.push<String>(
      context,
      p.state['still']
          ? PageRouteBuilder<String>(
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
              pageBuilder: (_, _, _) => Play(p, s),
            )
          : MaterialPageRoute(builder: (_) => Play(p, s)),
    );
    if (!mounted) return;
    setState(() {});
    if (result == 'shop') select(1);
    if (result == 'again') await choose(game, false);
  }

  void changeGame(Game game) => setState(() => selected = game);

  List<Widget> home(double height) {
    final games = Game.catalog
        .where((g) => filter == 'Semua' || g.category == filter)
        .toList();
    return [
      if (p.damaged > 0)
        Text(
          'Sesi rusak dilewati (${p.damaged}). Kamu bisa mulai lagi dari katalog.',
          style: const TextStyle(color: graphite),
        ),
      for (final entry in p.legacy.entries)
        Builder(
          builder: (context) {
            final old = Round(entry.value);
            return Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Box(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('PEMULIHAN VERSI LAMA', style: label),
                    Text(
                      '${old.game.title} · ${old.game.levels[old.level]}',
                      style: heading,
                    ),
                    Text(old.progress),
                    const Text('Pilih sekali untuk ronde lama ini.'),
                    Wrap(
                      children: [
                        FilledButton(
                          onPressed: () async {
                            final replace = p.active.containsKey(entry.key);
                            if (replace &&
                                !await confirm(
                                  context,
                                  'Ganti simpanan?',
                                  'Ronde lama akan menggantikan simpanan ${old.game.title} saat ini.',
                                  'Ganti',
                                )) {
                              return;
                            }
                            if (mounted) {
                              await update(
                                p.recover(entry.key, true, replace: replace),
                              );
                            }
                          },
                          child: const Text('Simpan'),
                        ),
                        TextButton(
                          onPressed: () async {
                            if (await confirm(
                              context,
                              'Buang ronde?',
                              'Progres ronde lama ini akan hilang.',
                              'Buang',
                            )) {
                              await update(p.recover(entry.key, false));
                            }
                          },
                          child: const Text('Buang'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      if (p.active.containsKey('color')) ...[
        const SizedBox(height: 12),
        Box(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('SIMPANAN LAMA', style: label),
              const Text('Color Puzzle', style: heading),
              Text(Round(p.active['color']).progress),
              Wrap(
                spacing: 8,
                children: [
                  FilledButton(
                    onPressed: () => launch(Game.color, resume: true),
                    child: const Text('Lanjutkan'),
                  ),
                  TextButton(
                    onPressed: () async {
                      if (await confirm(
                        context,
                        'Buang simpanan?',
                        'Ronde Color Puzzle akan hilang. Rekor tetap tersimpan.',
                        'Buang',
                      )) {
                        await update(p.removeColorSave());
                      }
                    },
                    child: const Text('Buang'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
      SectionTabs(
        ['Semua', ...Game.catalog.map((g) => g.category).toSet()],
        filter,
        (v) => setState(() {
          filter = v;
          if (v != 'Semua' && selected.category != v) {
            selected = Game.catalog.firstWhere((g) => g.category == v);
          }
        }),
      ),
      if (listMode)
        for (final g in games)
          DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: silver)),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 5,
              ),
              leading: GameIcon(g, size: 48),
              title: Text(g.title, style: heading.copyWith(fontSize: 18)),
              subtitle: Text(g.tagline),
              trailing: p.active.containsKey(g.name)
                  ? IconButton(
                      tooltip: 'Lanjutkan · ${g.title}',
                      icon: const Icon(Icons.play_circle_filled_rounded),
                      onPressed: () {
                        changeGame(g);
                        launch(g, resume: true);
                      },
                    )
                  : const Icon(Icons.north_east_rounded, size: 19),
              onTap: () {
                changeGame(g);
                launch(g);
              },
            ),
          )
      else
        GameSelector(
          height: height - 48,
          games: games,
          value: selected,
          saved: p.active.keys.toSet(),
          select: changeGame,
          open: () => launch(selected),
          resume: p.active.containsKey(selected.name)
              ? () => launch(selected, resume: true)
              : null,
        ),
    ];
  }

  Future<void> purchase(String id) async {
    final cost = shop[id]!.cost;
    if (!await confirm(
      context,
      'Beli $id?',
      '$cost Gold · Sisa ${p.gold - cost} Gold',
      'Beli',
    )) {
      return;
    }
    await update(p.buy(id));
    if (mounted && p.error == null) {
      setState(() => trial = null);
      if (scroll.hasClients) scroll.jumpTo(0);
    }
  }

  Widget itemAction(String id) {
    final owned = p.owned.contains(id), item = shop[id]!;
    return FilledButton(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16),
      ),
      onPressed: owned
          ? () {
              trial = null;
              update(p.equip(id));
            }
          : p.gold >= item.cost
          ? () => purchase(id)
          : null,
      child: Text(
        owned ? (p.wear[item.slot] == id ? 'Lepas' : 'Pasang') : 'Beli',
      ),
    );
  }

  Widget displayAvatar(Data wear, {bool profile = false}) {
    final (lv, xp, need) = p.progress;
    return LayoutBuilder(
      builder: (context, box) {
        final size = (box.maxWidth * .4).clamp(105.0, 176.0);
        return Row(
          children: [
            SizedBox.square(
              dimension: size,
              child: Stack(
                alignment: Alignment.center,
                fit: StackFit.expand,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(7),
                    child: ClipOval(
                      child: CustomPaint(
                        painter: Orbit(wear['Banner']),
                        child: Align(
                          alignment: const Alignment(-.64, 0),
                          child: Portrait(
                            wear,
                            size: size * .72,
                            still: p.state['still'],
                            photo:
                                profile ||
                                    [
                                      'Bingkai',
                                      'Efek',
                                      'Banner',
                                    ].contains(shop[trial]?.slot)
                                ? p.state['photo']
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (profile)
                    CircularProgressIndicator(
                      value: xp / need,
                      backgroundColor: line,
                      color: ink,
                      strokeWidth: 4,
                      strokeCap: StrokeCap.round,
                      semanticsLabel: 'Progres level $lv',
                    )
                  else
                    DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: line),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (profile) ...[
                    Text('LEVEL $lv', style: label),
                    Text(
                      p.state['name'],
                      style: heading.copyWith(fontSize: 28, height: 1.15),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$xp / $need XP',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Sisa ${need - xp} XP',
                      style: const TextStyle(color: soft),
                    ),
                  ] else if (trial == null) ...[
                    const Text('Ruang coba', style: heading),
                    const SizedBox(height: 5),
                    const Text(
                      'Ketuk item untuk mencobanya di avatar.',
                      style: TextStyle(color: soft),
                    ),
                  ] else ...[
                    Text(shop[trial]!.slot.toUpperCase(), style: label),
                    Text(trial!, style: heading),
                    if (!p.owned.contains(trial))
                      Text('${shop[trial]!.cost} Gold'),
                    const SizedBox(height: 6),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        itemAction(trial!),
                        IconButton(
                          tooltip: 'Tutup pratinjau',
                          onPressed: () => setState(() => trial = null),
                          icon: const Icon(Icons.close_rounded, size: 18),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  List<Widget> store() {
    final wear = {...p.wear, if (trial != null) shop[trial]!.slot: trial};
    final ids = shop.keys.where(
      (k) =>
          (category == 'Semua' || shop[k]!.slot == category) &&
          (!closet || p.owned.contains(k)),
    );
    return [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: displayAvatar(wear),
      ),
      Row(
        children: [
          for (final name in ['Katalog', 'Lemari'])
            Expanded(
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: (name == 'Lemari') == closet ? ink : silver,
                  foregroundColor: (name == 'Lemari') == closet
                      ? panel
                      : graphite,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.horizontal(
                      left: name == 'Katalog' ? controlCorner : Radius.zero,
                      right: name == 'Lemari' ? controlCorner : Radius.zero,
                    ),
                  ),
                ),
                onPressed: () => setState(() {
                  closet = name == 'Lemari';
                  trial = null;
                  category = 'Semua';
                }),
                child: Text(name),
              ),
            ),
        ],
      ),
      SectionTabs(
        ['Semua', ...shop.values.map((v) => v.slot).toSet()],
        category,
        (v) => setState(() {
          category = v;
          trial = null;
        }),
      ),
      if (ids.isEmpty)
        const Padding(
          padding: EdgeInsets.all(20),
          child: Text('Belum ada koleksi di sini.'),
        ),
      for (final id in ids)
        Builder(
          builder: (context) {
            final item = shop[id]!,
                owned = p.owned.contains(id),
                on = p.wear[item.slot] == id;
            return Ink(
              decoration: BoxDecoration(
                color: id == trial ? panel : Colors.transparent,
                border: const Border(bottom: BorderSide(color: line)),
              ),
              child: InkWell(
                onTap: () {
                  setState(() => trial = id);
                  scroll.jumpTo(0);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 13,
                    horizontal: 4,
                  ),
                  child: Row(
                    children: [
                      if (MediaQuery.textScalerOf(context).scale(14) < 19) ...[
                        if (item.slot == 'Banner')
                          ClipOval(
                            child: CustomPaint(
                              size: const Size.square(50),
                              painter: Orbit(id),
                            ),
                          )
                        else
                          Portrait(
                            {...p.wear, item.slot: id},
                            still: true,
                            size: 50,
                          ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(id, style: heading.copyWith(fontSize: 17)),
                            Text(
                              on
                                  ? 'Terpasang'
                                  : owned
                                  ? 'Dimiliki'
                                  : '${item.cost} Gold${p.gold < item.cost ? ' · Kurang ${item.cost - p.gold}' : ''}',
                              style: const TextStyle(color: soft, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      itemAction(id),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
    ];
  }

  Future<void> rename() async {
    String name = p.state['name'];
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Nama pemain'),
        content: TextFormField(
          initialValue: name,
          maxLength: 18,
          autofocus: true,
          onChanged: (v) => name = v,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, name.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      p.state['name'] = result;
      await update();
    }
  }

  Future<void> photo() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 320,
        maxHeight: 320,
        imageQuality: 80,
      );
      if (image == null) return;
      final bytes = await image.readAsBytes();
      if (bytes.length > 300000) throw FormatException();
      p.state['photo'] = base64Encode(bytes);
      await update();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Foto tidak dapat dibuka. Pilih foto lain.'),
          ),
        );
      }
    }
  }

  List<Widget> profile() => [
    Padding(
      padding: const EdgeInsets.only(top: 14),
      child: displayAvatar(p.wear, profile: true),
    ),
    Wrap(
      alignment: WrapAlignment.center,
      children: [
        TextButton.icon(
          onPressed: rename,
          icon: const Icon(Icons.edit_outlined, size: 17),
          label: const Text('Edit nama'),
        ),
        TextButton.icon(
          onPressed: photo,
          icon: const Icon(Icons.add_a_photo_outlined, size: 17),
          label: const Text('Pilih foto'),
        ),
        if (p.state['photo'] != null)
          TextButton(
            onPressed: () {
              p.state.remove('photo');
              update();
            },
            child: const Text('Pakai avatar'),
          ),
      ],
    ),
    Wrap(
      spacing: 6,
      children: [
        for (final name in p.pins)
          Chip(
            avatar: const Icon(Icons.stars, color: graphite),
            label: Text(name),
          ),
      ],
    ),
    const SizedBox(height: 16),
    SectionTabs(
      const ['Pencapaian', 'Rekor', 'Pengaturan'],
      profileTab,
      (v) => setState(() => profileTab = v),
    ),
    const SizedBox(height: 18),
    if (profileTab == 'Pencapaian') ...[
      Row(
        children: [
          Expanded(
            child: Text(
              '${p.earned.length} dari ${badges.length} badge',
              style: heading,
            ),
          ),
          Text(
            '${p.pins.length} / 3 DISEMATKAN',
            style: label.copyWith(fontSize: 10, letterSpacing: .6),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Box(
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(badge, style: heading.copyWith(fontSize: 18)),
                  Text(
                    [
                      badges[badge],
                      if (p.earned.containsKey(badge)) p.earned[badge],
                    ].join(' · '),
                    style: const TextStyle(color: soft),
                  ),
                ],
              ),
            ),
            if (p.earned.containsKey(badge))
              IconButton(
                tooltip: p.pins.contains(badge) ? 'Lepas sematan' : 'Sematkan',
                icon: Icon(
                  p.pins.contains(badge)
                      ? Icons.push_pin
                      : Icons.push_pin_outlined,
                ),
                onPressed: () {
                  if (!p.pins.remove(badge)) {
                    if (p.pins.length >= 3) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Lepas satu badge terlebih dahulu.'),
                        ),
                      );
                      return;
                    }
                    p.pins.add(badge);
                  }
                  update();
                },
              )
            else
              const Icon(Icons.lock_outline, color: soft, size: 20),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Medals(
        names: badges.keys.toList(),
        selected: badge,
        earned: p.earned.keys.toSet(),
        pinned: p.pins.cast<String>().toSet(),
        onSelect: (value) => setState(() => badge = value),
      ),
    ] else if (profileTab == 'Rekor') ...[
      const Text('Statistik dan rekor', style: heading),
      const SizedBox(height: 12),
      Box(
        Column(
          children: [
            for (final g in [
              ...Game.catalog,
              if (p.stats.containsKey('color')) Game.color,
            ])
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                leading: GameIcon(g, size: 39),
                title: Text(
                  g == Game.color ? 'Color Puzzle · Riwayat' : g.title,
                ),
                subtitle: Text(
                  '${p.stats[g.name]?['count'] ?? 0} sesi selesai',
                ),
                children: [
                  if (p.stats[g.name] == null) const Text('Belum ada rekor.'),
                  for (final level in g.levels)
                    if (p.stats[g.name]?[level] != null)
                      ListTile(
                        title: Text(level),
                        subtitle: Text(p.recordText(g, level)),
                      ),
                ],
              ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      ),
    ] else ...[
      TextButton.icon(
        onPressed: () {
          select(1);
          setState(() => closet = true);
        },
        icon: const Icon(Icons.checkroom),
        label: Text('Lemari · ${p.owned.length} dari ${shop.length} item'),
      ),

      const SizedBox(height: 12),
      Box(
        Column(
          children: [
            for (final e in {
              'sound': 'Suara',
              'haptic': 'Getaran',
              'still': 'Kurangi animasi',
              if (p.active.containsKey('color') ||
                  p.legacy.containsKey('color'))
                'assist': 'Pola dan koordinat Color Puzzle',
            }.entries)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(e.value),
                value: p.state[e.key],
                onChanged: (v) {
                  update(p.setting(e.key, v));
                },
              ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      ),
      const SizedBox(height: 14),
      const Text(
        'Data hanya tersimpan di perangkat ini. Menghapus data aplikasi akan menghapus progres dan koleksi.',
        style: TextStyle(color: soft),
      ),
    ],
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      toolbarHeight: 66,
      title: page == 0
          ? Semantics(
              label: 'Logiq',
              header: true,
              child: const CustomPaint(
                size: Size(116, 23),
                painter: LogiqMark(),
              ),
            )
          : Text(
              page == 1 ? 'Toko' : 'Profil',
              style: heading.copyWith(fontSize: 26),
            ),
      actions: [
        if (page == 0)
          TextButton.icon(
            onPressed: () {
              setState(() => listMode = !listMode);
              if (scroll.hasClients) scroll.jumpTo(0);
            },
            icon: Icon(
              listMode
                  ? Icons.album_outlined
                  : Icons.format_list_bulleted_rounded,
            ),
            label: Text(listMode ? 'Roda' : 'Daftar'),
          )
        else
          TextButton.icon(
            style: TextButton.styleFrom(
              backgroundColor: panel,
              minimumSize: const Size(48, 38),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              side: const BorderSide(color: silver),
            ),
            onPressed: () => select(1),
            icon: const Icon(Icons.toll_rounded, size: 21),
            label: Text(
              '${p.gold} Gold',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        const SizedBox(width: 16),
      ],
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: LayoutBuilder(
            builder: (context, box) => ListView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
              children: [
                if (p.error != null)
                  TextButton(onPressed: () => update(), child: Text(p.error!)),
                if (page == 0)
                  ...home(box.maxHeight)
                else if (page == 1)
                  ...store()
                else
                  ...profile(),
              ],
            ),
          ),
        ),
      ),
    ),
    bottomNavigationBar: Dock(page, select),
  );
}

Future<bool> confirm(
  BuildContext context,
  String title,
  String message,
  String action,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
