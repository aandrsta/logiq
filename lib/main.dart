import 'dart:convert';

import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart' show rootBundle;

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
  LicenseRegistry.addLicense(() async* {
    for (final font in [
      'ibmplexsans',
      'ibmplexmono',
      'spacegrotesk',
      'notosansjp',
    ]) {
      yield LicenseEntryWithLineBreaks([
        font,
      ], await rootBundle.loadString('assets/fonts/$font-OFL.txt'));
    }
  });
  await openProfile();
}

Future<void> openProfile() async {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: mist,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Brand(),
              SizedBox(height: 22),
              Display(child: Text('Membuka profil…', style: counter)),
            ],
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
              onPressed: openProfile,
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
        showDragHandle: false,
        constraints: const BoxConstraints(maxWidth: 540),
        sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
            ? AnimationStyle.noAnimation
            : null,
        builder: (context) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            18,
            16,
            18,
            24 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Kembali',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  GameIcon(game, size: 36),
                  const SizedBox(width: 14),
                  Expanded(child: Text(game.title, style: heading)),
                ],
              ),
              const SizedBox(height: 10),
              Display(
                child: Text(
                  game.help,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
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
              const Text('Pilih tingkat', style: heading),
              for (final (i, l) in game.levels.indexed) ...[
                if (game == Game.vocab && (i == 0 || i == 3))
                  Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Text(i == 0 ? 'INGGRIS' : 'JEPANG', style: label),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, i),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                game.levelInfo(i),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  color: soft,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.play_arrow, semanticLabel: 'Mulai'),
                      ],
                    ),
                  ),
                ),
              ],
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
      MediaQuery.disableAnimationsOf(context)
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

  bool showRecovery = false;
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
      if (p.legacy.isNotEmpty)
        TextButton.icon(
          onPressed: () => setState(() => showRecovery = !showRecovery),
          icon: Icon(showRecovery ? Icons.expand_less : Icons.expand_more),
          label: Text('Pemulihan · ${p.legacy.length} ronde lama'),
        ),
      if (showRecovery)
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
      Row(
        children: [
          Expanded(
            child: SelectorKey(
              options: [
                'Semua',
                ...Game.catalog.map((g) => g.category).toSet(),
              ],
              value: filter,
              title: 'Kategori',
              counts: [
                Game.catalog.length,
                for (final c in Game.catalog.map((g) => g.category).toSet())
                  Game.catalog.where((g) => g.category == c).length,
              ],
              onChanged: (v) => setState(() {
                filter = v;
                if (v != 'Semua' && selected.category != v) {
                  selected = Game.catalog.firstWhere((g) => g.category == v);
                }
              }),
            ),
          ),
          const SizedBox(width: 16),
          Text('${games.length} game', style: label),
        ],
      ),
      if (listMode) ...[
        const SizedBox(height: 16),
        const Text('Pilih permainan', style: heading),
        for (final (i, g) in games.indexed)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  selected: selected == g,
                  child: OutlinedButton(
                    style: keyStyle(
                      face: selected == g ? const Color(0xfff9e2ae) : panel,
                    ),
                    onPressed: () {
                      changeGame(g);
                      launch(g);
                    },
                    child: Row(
                      children: [
                        Text(
                          (i + 1).toString().padLeft(2, '0'),
                          style: counter,
                        ),
                        const SizedBox(width: 12),
                        GameIcon(g, size: 34),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                g.title,
                                style: heading.copyWith(fontSize: 18),
                              ),
                              Text(
                                g.tagline,
                                style: const TextStyle(
                                  color: soft,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
                if (p.active.containsKey(g.name))
                  TextButton.icon(
                    onPressed: () {
                      changeGame(g);
                      launch(g, resume: true);
                    },
                    icon: const Icon(Icons.bookmark),
                    label: Text('Lanjutkan · ${g.title}'),
                  ),
              ],
            ),
          ),
      ] else
        GameSelector(
          height: height - 66,
          games: games,
          value: selected,
          haptic: p.state['haptic'],
          saved: p.active.containsKey(selected.name)
              ? Round(p.active[selected.name])
              : null,
          select: changeGame,
          open: () => launch(selected),
          resume: p.active.containsKey(selected.name)
              ? () => launch(selected, resume: true)
              : null,
        ),
    ];
  }

  bool savingItem = false;
  String? failedItem;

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
    if (mounted) await saveItem(id, buying: true);
  }

  Future<void> saveItem(String id, {required bool buying}) async {
    if (savingItem) return;
    setState(() {
      savingItem = true;
      failedItem = null;
    });
    final ok = await (buying ? p.buy(id) : p.equip(id));
    if (!mounted) return;
    setState(() {
      savingItem = false;
      if (!ok) failedItem = id;
      if (page == 1) trial = ok ? null : id;
    });
    if (page == 1 && scroll.hasClients) scroll.jumpTo(0);
  }

  Widget itemAction(String id) {
    final owned = p.owned.contains(id), item = shop[id]!;
    return FilledButton(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16),
      ),
      onPressed: savingItem
          ? null
          : owned
          ? () => saveItem(id, buying: false)
          : p.gold >= item.cost
          ? () => purchase(id)
          : null,
      child: Text(
        failedItem == id && p.error != null
            ? 'Coba lagi'
            : owned
            ? (p.wear[item.slot] == id ? 'Lepas' : 'Pasang')
            : 'Beli',
      ),
    );
  }

  double trialOffset = 0;
  void closeTrial() {
    setState(() => trial = null);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && page == 1 && scroll.hasClients) {
        scroll.jumpTo(trialOffset.clamp(0.0, scroll.position.maxScrollExtent));
      }
    });
  }

  Widget displayAvatar(Data wear, {bool profile = false}) {
    final (lv, xp, need) = p.progress;
    final id = trial;
    final photo =
        profile || ['Bingkai', 'Efek', 'Banner'].contains(shop[id]?.slot)
        ? p.state['photo']
        : null;
    return LayoutBuilder(
      builder: (context, box) {
        final stacked = MediaQuery.textScalerOf(context).scale(16) > 20;
        final size = (box.maxWidth * .35).clamp(88.0, 134.0);
        final portrait = ClipRRect(
          borderRadius: controlRadius,
          child: CustomPaint(
            painter: Orbit(wear['Banner']),
            child: Portrait(
              wear,
              size: size,
              still: p.state['still'],
              photo: photo,
            ),
          ),
        );
        final details = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (profile) ...[
              Text(p.state['name'], style: heading.copyWith(fontSize: 26)),
              Text('Level $lv', style: label),
              const SizedBox(height: 10),
              Text('$xp / $need XP', style: counter.copyWith(fontSize: 15)),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: xp / need,
                color: leaf,
                minHeight: 9,
                backgroundColor: line,
                semanticsLabel: 'Progres level $lv',
              ),
              const SizedBox(height: 6),
              Text('Sisa ${need - xp} XP', style: label),
            ] else if (id == null) ...[
              const Text('Ruang coba', style: heading),
              const SizedBox(height: 6),
              const Text('Ketuk item untuk mencobanya di avatar.'),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: Text(shop[id]!.slot.toUpperCase(), style: label),
                  ),
                  IconButton(
                    tooltip: 'Tutup pratinjau',
                    onPressed: closeTrial,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Text(id, style: heading.copyWith(fontSize: 19)),
              Text(itemStatus(id)),
              const SizedBox(height: 6),
              itemAction(id),
            ],
          ],
        );
        final content = stacked
            ? Column(children: [portrait, const SizedBox(height: 10), details])
            : Row(
                children: [
                  portrait,
                  const SizedBox(width: 16),
                  Expanded(child: details),
                ],
              );
        return profile ? Box(content) : Display(child: content);
      },
    );
  }

  String itemStatus(String id) {
    final item = shop[id]!;
    if (p.wear[item.slot] == id) return 'Terpasang';
    if (p.owned.contains(id)) return 'Dimiliki';
    return '${item.cost} Gold${p.gold < item.cost ? ' · Kurang ${item.cost - p.gold} Gold' : ''}';
  }

  List<Widget> store() {
    final wear = {...p.wear, if (trial != null) shop[trial]!.slot: trial};
    final ids = shop.keys.where(
      (k) =>
          (category == 'Semua' || shop[k]!.slot == category) &&
          (!closet || p.owned.contains(k)),
    );
    return [
      SectionTabs(
        const ['Katalog', 'Lemari'],
        closet ? 'Lemari' : 'Katalog',
        (name) => setState(() {
          closet = name == 'Lemari';
          trial = null;
          category = 'Semua';
        }),
      ),
      const SizedBox(height: 12),
      displayAvatar(wear),
      const SizedBox(height: 12),
      SelectorKey(
        options: ['Semua', ...shop.values.map((v) => v.slot).toSet()],
        value: category,
        title: 'Jenis item',
        onChanged: (v) => setState(() {
          category = v;
          trial = null;
        }),
      ),
      const SizedBox(height: 12),
      if (ids.isEmpty) ...[
        const Padding(
          padding: EdgeInsets.all(18),
          child: Text('Belum ada koleksi di sini.'),
        ),
        OutlinedButton(
          onPressed: () => setState(() {
            closet = false;
            category = 'Semua';
          }),
          child: const Text('Buka katalog'),
        ),
      ],
      for (final id in ids)
        Container(
          decoration: BoxDecoration(
            color: trial == id ? const Color(0xfff9e2ae) : panel,
            border: const Border(bottom: BorderSide(color: line)),
          ),
          padding: const EdgeInsets.fromLTRB(6, 8, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  button: true,
                  selected: trial == id,
                  child: InkWell(
                    enableFeedback: p.state['sound'],
                    onTap: () {
                      trialOffset = scroll.offset;
                      setState(() => trial = id);
                      scroll.jumpTo(0);
                    },
                    child: Row(
                      children: [
                        if (MediaQuery.textScalerOf(context).scale(14) <
                            19) ...[
                          if (shop[id]!.slot == 'Banner')
                            ClipRRect(
                              borderRadius: controlRadius,
                              child: CustomPaint(
                                size: const Size.square(50),
                                painter: Orbit(id),
                              ),
                            )
                          else
                            Portrait(
                              {...p.wear, shop[id]!.slot: id},
                              still: true,
                              size: 50,
                            ),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 48),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(id, style: heading.copyWith(fontSize: 17)),
                                Text(
                                  itemStatus(id),
                                  style: const TextStyle(
                                    color: soft,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              itemAction(id),
            ],
          ),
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
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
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
          ? const Brand()
          : Row(
              children: [
                const Stripes(width: 27),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(page == 1 ? 'Toko' : 'Profil', style: heading),
                ),
              ],
            ),
      actions: [
        if (page == 0)
          OutlinedButton.icon(
            onPressed: () {
              setState(() => listMode = !listMode);
              scroll.jumpTo(0);
            },
            icon: Icon(listMode ? Icons.tune : Icons.list),
            label: Text(listMode ? 'Rel' : 'Daftar'),
          )
        else
          TextButton(
            onPressed: () => select(1),
            child: Display(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Text(
                '${p.gold} Gold',
                style: counter.copyWith(fontSize: 14),
              ),
            ),
          ),
        const SizedBox(width: 12),
      ],
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: LayoutBuilder(
            builder: (context, box) => ListView(
              controller: scroll,
              padding: EdgeInsets.fromLTRB(
                box.maxWidth < 360 ? 12 : 16,
                10,
                box.maxWidth < 360 ? 12 : 16,
                18,
              ),
              children: [
                if (p.error != null && failedItem != null && page == 1)
                  Text(
                    'Perubahan $failedItem belum tersimpan.',
                    style: const TextStyle(color: warning),
                  )
                else if (p.error != null)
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
