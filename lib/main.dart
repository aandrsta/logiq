import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import 'art.dart';
import 'catalog.dart';
import 'games.dart';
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
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: const BorderSide(color: silver),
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

  Widget hero({bool profile = false, Data? preview}) {
    final (lv, xp, need) = p.progress;
    final wear = preview ?? p.wear;
    return Material(
      color: ink,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: page == 0 ? () => select(2) : null,
        child: CustomPaint(
          painter: Orbit(wear['Banner']),
          child: LayoutBuilder(
            builder: (context, box) {
              final compact =
                  box.maxWidth < 330 ||
                  MediaQuery.textScalerOf(context).scale(14) > 18;
              return Padding(
                padding: EdgeInsets.fromLTRB(
                  compact ? 10 : 16,
                  profile ? 24 : 17,
                  box.maxWidth * (compact ? .33 : .39),
                  profile ? 24 : 17,
                ),
                child: Row(
                  children: [
                    Portrait(
                      wear,
                      photo: profile ? p.state['photo'] : null,
                      still: p.state['still'],
                      size: compact
                          ? 58
                          : profile
                          ? 78
                          : 68,
                    ),
                    SizedBox(width: compact ? 7 : 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'LEVEL $lv',
                            style: label.copyWith(
                              color: silver,
                              fontSize: 11,
                              letterSpacing: 1.8,
                            ),
                          ),
                          Text(
                            p.state['name'],
                            style: heading.copyWith(color: panel, fontSize: 22),
                          ),
                          const SizedBox(height: 9),
                          LinearProgressIndicator(
                            minHeight: 4,
                            value: xp / need,
                            color: panel,
                            backgroundColor: Colors.white24,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '$xp / $need XP${profile ? '\nSisa ${need - xp} XP' : ''}',
                            style: const TextStyle(
                              color: silver,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget choices(
    Iterable<String> tags,
    String selected,
    ValueChanged<String> change,
  ) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final t in tags)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ChoiceChip(
              shape: const StadiumBorder(),
              side: BorderSide.none,
              padding: EdgeInsets.symmetric(
                horizontal: MediaQuery.sizeOf(context).width < 360 ? 1 : 4,
                vertical: 6,
              ),
              labelPadding: const EdgeInsets.symmetric(horizontal: 6),
              showCheckmark: false,
              backgroundColor: silver,
              selectedColor: ink,
              labelStyle: TextStyle(
                fontSize: MediaQuery.sizeOf(context).width < 360 ? 12 : 13,
                color: t == selected ? panel : graphite,
                fontWeight: FontWeight.w600,
              ),
              label: Text(t),
              selected: selected == t,
              onSelected: (_) => setState(() => change(t)),
            ),
          ),
      ],
    ),
  );
  List<Widget> home() {
    final games = Game.catalog
        .where((g) => filter == 'Semua' || g.category == filter)
        .toList();
    final last = p.active.isEmpty
        ? null
        : Game.values.byName(p.active.keys.last);
    return [
      hero(),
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
      if (last != null && last != Game.color) ...[
        const SizedBox(height: 16),
        Box(
          Row(
            children: [
              GameIcon(last, size: 44),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lanjutkan · ${last.title}',
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${last.levels[p.active[last.name]['level']]} · ${Round(p.active[last.name]).progress}',
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
          tap: () => launch(last, resume: true),
        ),
      ],
      const SizedBox(height: 23),
      Row(
        children: [
          const Expanded(child: Text('Pilih permainan', style: heading)),
          Text('${games.length} GAME', style: label.copyWith(fontSize: 11)),
        ],
      ),
      const SizedBox(height: 6),
      choices(
        ['Semua', ...Game.catalog.map((g) => g.category).toSet()],
        filter,
        (v) => filter = v,
      ),
      const SizedBox(height: 9),
      LayoutBuilder(
        builder: (context, box) {
          final target = MediaQuery.textScalerOf(context).scale(138);
          final columns = ((box.maxWidth + 12) / (target + 12)).floor().clamp(
            1,
            4,
          );
          final width = (box.maxWidth - 12 * (columns - 1)) / columns;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final g in games)
                SizedBox(
                  width: width,
                  child: GameTile(
                    g,
                    g.tagline,
                    p.active.containsKey(g.name),
                    () => launch(g),
                  ),
                ),
            ],
          );
        },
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

  List<Widget> store() {
    final wear = {...p.wear, if (trial != null) shop[trial]!.slot: trial};
    final ids = shop.keys.where(
      (k) =>
          (category == 'Semua' || shop[k]!.slot == category) &&
          (!closet || p.owned.contains(k)),
    );
    return [
      hero(
        preview: wear,
        profile: ['Bingkai', 'Efek', 'Banner'].contains(shop[trial]?.slot),
      ),
      if (trial != null)
        TextButton(
          onPressed: () => setState(() => trial = null),
          child: Text('Dicoba · $trial   ×  Tutup'),
        ),
      const SizedBox(height: 14),
      SegmentedButton<bool>(
        showSelectedIcon: false,
        style: SegmentedButton.styleFrom(
          backgroundColor: panel,
          foregroundColor: soft,
          selectedBackgroundColor: ink,
          selectedForegroundColor: panel,
          side: const BorderSide(color: silver),
        ),
        segments: const [
          ButtonSegment(value: false, label: Text('Katalog')),
          ButtonSegment(value: true, label: Text('Lemari')),
        ],
        selected: {closet},
        onSelectionChanged: (v) => setState(() {
          closet = v.first;
          trial = null;
          category = 'Semua';
        }),
      ),
      const SizedBox(height: 8),
      choices(
        ['Semua', ...shop.values.map((v) => v.slot).toSet()],
        category,
        (v) => category = v,
      ),
      const Text(
        'Ketuk item untuk melihat pratinjau.',
        style: TextStyle(color: soft),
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
            return Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Box(
                Row(
                  children: [
                    if (MediaQuery.sizeOf(context).width >= 350 &&
                        MediaQuery.textScalerOf(context).scale(14) < 19) ...[
                      if (item.slot == 'Banner')
                        ClipOval(
                          child: CustomPaint(
                            size: const Size.square(52),
                            painter: Orbit(id),
                          ),
                        )
                      else
                        Portrait(
                          {...p.wear, item.slot: id},
                          still: true,
                          size: 54,
                        ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${item.slot} · ${on
                                ? 'Terpasang'
                                : owned
                                ? 'Dimiliki'
                                : trial == id
                                ? 'Dicoba'
                                : 'Katalog'}',
                            style: label.copyWith(
                              color: on ? ink : soft,
                              letterSpacing: .2,
                            ),
                          ),
                          Text(
                            id,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          if (!owned)
                            Text(
                              '${item.cost} Gold · ${p.gold < item.cost ? 'Kurang ${item.cost - p.gold}' : 'Sisa ${p.gold - item.cost}'}',
                              style: const TextStyle(color: graphite),
                            ),
                        ],
                      ),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      onPressed: owned
                          ? () {
                              trial = null;
                              update(p.equip(id));
                            }
                          : p.gold >= item.cost
                          ? () => purchase(id)
                          : null,
                      child: Text(owned ? (on ? 'Lepas' : 'Pasang') : 'Beli'),
                    ),
                  ],
                ),
                color: trial == id ? silver : panel,
                padding: const EdgeInsets.all(13),
                tap: () {
                  setState(() => trial = id);
                  scroll.jumpTo(0);
                },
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
    hero(profile: true),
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
    Text('Pencapaian · ${p.earned.length}/${badges.length}', style: heading),
    const Text('Sematkan hingga tiga badge.', style: TextStyle(color: soft)),
    const SizedBox(height: 12),
    Box(
      Column(
        children: [
          for (final (i, key) in badges.keys.indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: p.earned.containsKey(key) ? ink : mist,
                child: Icon(
                  [
                    Icons.flag,
                    Icons.star,
                    Icons.translate,
                    Icons.explore,
                    Icons.diamond,
                    Icons.route,
                    Icons.bolt,
                    Icons.lightbulb,
                    Icons.search,
                    Icons.grid_view,
                    Icons.lightbulb_outline,
                    Icons.abc,
                    Icons.electrical_services,
                  ][i],
                  color: p.earned.containsKey(key) ? panel : soft,
                ),
              ),
              title: Text(key),
              subtitle: Text(
                [
                  badges[key],
                  if (p.earned.containsKey(key)) p.earned[key],
                ].join(' · '),
              ),
              trailing: p.earned.containsKey(key)
                  ? IconButton(
                      tooltip: 'Sematkan',
                      onPressed: () {
                        if (!p.pins.remove(key)) {
                          if (p.pins.length >= 3) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Lepas satu badge terlebih dahulu.',
                                ),
                              ),
                            );
                            return;
                          }
                          p.pins.add(key);
                        }
                        update();
                      },
                      icon: Icon(
                        p.pins.contains(key)
                            ? Icons.push_pin
                            : Icons.push_pin_outlined,
                      ),
                    )
                  : const Icon(Icons.lock_outline),
            ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
    ),
    TextButton.icon(
      onPressed: () {
        select(1);
        setState(() => closet = true);
      },
      icon: const Icon(Icons.checkroom),
      label: Text('Lemari · ${p.owned.length} dari ${shop.length} item'),
    ),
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
              title: Text(g == Game.color ? 'Color Puzzle · Riwayat' : g.title),
              subtitle: Text('${p.stats[g.name]?['count'] ?? 0} sesi selesai'),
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
    const SizedBox(height: 22),
    const Text('Pengaturan', style: heading),
    const SizedBox(height: 12),
    Box(
      Column(
        children: [
          for (final e in {
            'sound': 'Suara',
            'haptic': 'Getaran',
            'still': 'Kurangi animasi',
            if (p.active.containsKey('color') || p.legacy.containsKey('color'))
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
          child: ListView(
            controller: scroll,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
            children: [
              if (p.error != null)
                TextButton(onPressed: () => update(), child: Text(p.error!)),
              ...[home, store, profile][page](),
            ],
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
