import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import 'art.dart';
import 'games.dart';
import 'player.dart';
import 'play.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    runApp(Logiq(await Player.open()));
  } catch (_) {
    runApp(
      MaterialApp(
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
  Widget build(BuildContext context) => MaterialApp(
    title: 'Logiq',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: ink,
      colorScheme: ColorScheme.fromSeed(
        seedColor: mint,
        brightness: Brightness.dark,
        surface: panel,
        primary: mint,
        onPrimary: ink,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: ink,
        scrolledUnderElevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        filled: true,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: panel,
        indicatorColor: Color(0xff37516a),
        height: 72,
      ),
    ),
    home: Home(player),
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
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void select(int i) {
    setState(() {
      page = i;
      trial = null;
      closet = false;
      category = 'Semua';
    });
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  Future<void> update([Future<void>? action]) async {
    await (action ?? p.save());
    if (mounted) setState(() {});
  }

  Future<void> launch(Game game, {bool resume = false}) async {
    var saved = p.active[game.name];
    if (saved != null && !Round.canResume(game, saved)) {
      if (!await confirm(
        context,
        'Sesi tidak dapat dibuka',
        'Hapus sesi ${game.title} ini dan mulai ulang? Saldo dan koleksi tetap tersimpan.',
        'Mulai ulang',
      )) {
        return;
      }
      p.active.remove(game.name);
      await update();
      if (!mounted) return;
      saved = null;
      resume = false;
    }
    int? level;
    if (!resume) {
      level = await showModalBottomSheet<int>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (context) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(game.title, style: heading),
              const SizedBox(height: 10),
              Text(game.help),
              const SizedBox(height: 16),
              if (saved != null) ...[
                FilledButton(
                  onPressed: () => Navigator.pop(context, -1),
                  child: Text('Lanjutkan · ${game.levels[saved['level']]}'),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Mulai baru akan menggantikan sesi ini.',
                  style: TextStyle(color: gold),
                ),
              ],
              for (final (i, l) in game.levels.indexed)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l),
                  trailing: const Icon(Icons.play_arrow_rounded, color: mint),
                  onTap: () => Navigator.pop(context, i),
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
    await p.begin(s);
    if (!mounted) return;
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => Play(p, s)),
    );
    if (!mounted) return;
    setState(() {});
    if (result == 'shop') select(1);
    if (result == 'again') await launch(game);
  }

  Widget hero({bool profile = false, Data? preview}) {
    final (lv, xp, need) = p.progress;
    final wear = preview ?? p.wear;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: CustomPaint(
        painter: Pixel('sky', wear),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 22, 12, 16),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0x110e0a2a), Color(0xa010102a)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Row(
            children: [
              Portrait(
                wear,
                photo: profile ? p.state['photo'] : null,
                still: p.state['still'],
                size: 86,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('LEVEL $lv', style: label.copyWith(color: gold)),
                    Text(
                      p.state['name'],
                      style: heading,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 9),
                    LinearProgressIndicator(
                      minHeight: 9,
                      value: xp / need,
                      color: mint,
                      backgroundColor: ink,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    const SizedBox(height: 5),
                    Text('$xp / $need XP', style: label.copyWith(color: paper)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
            ],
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
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              showCheckmark: false,
              selectedColor: mint,
              labelStyle: TextStyle(
                color: t == selected ? ink : soft,
                fontWeight: FontWeight.bold,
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
    final games = Game.values
        .where((g) => filter == 'Semua' || g.category == filter)
        .toList();
    final last = p.active.isEmpty
        ? null
        : Game.values.byName(p.active.keys.last);
    Widget card(Game g) {
      final c = accents[g.index];
      return Box(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CustomPaint(
                  size: const Size.square(46),
                  painter: Pixel(g.name),
                ),
                const Spacer(),
                Icon(
                  p.active.containsKey(g.name)
                      ? Icons.pause_circle_filled
                      : Icons.play_circle_fill_rounded,
                  color: c,
                  size: 24,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(g.title, style: heading.copyWith(fontSize: 16)),
            Text(
              g.category,
              style: TextStyle(
                color: c,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        padding: const EdgeInsets.all(13),
        color: Color.lerp(panel, c, .09)!,
        tap: () => launch(g),
      );
    }

    return [
      hero(),
      if (last != null) ...[
        const SizedBox(height: 16),
        Box(
          Row(
            children: [
              const Icon(Icons.replay, color: mint),
              const SizedBox(width: 10),
              Expanded(child: Text('Lanjutkan · ${last.title}')),
              const Icon(Icons.chevron_right),
            ],
          ),
          tap: () => launch(last, resume: true),
        ),
      ],
      const SizedBox(height: 24),
      const Text('Pilih permainan', style: heading),
      const SizedBox(height: 6),
      choices(
        ['Semua', 'Logika', 'Angka', 'Bahasa'],
        filter,
        (v) => filter = v,
      ),
      for (int i = 0; i < games.length; i += 2)
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: card(games[i])),
              const SizedBox(width: 12),
              Expanded(
                child: i + 1 < games.length
                    ? card(games[i + 1])
                    : const SizedBox(),
              ),
            ],
          ),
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
          child: Text('Tutup pratinjau · $trial'),
        ),
      const SizedBox(height: 14),
      SegmentedButton<bool>(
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.slot, style: label),
                          Text(
                            id,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          if (!owned)
                            Text(
                              '${item.cost} Gold',
                              style: const TextStyle(color: gold),
                            ),
                        ],
                      ),
                    ),
                    FilledButton(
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
                color: trial == id ? const Color(0xff385277) : panel,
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
        TextButton(onPressed: rename, child: const Text('Edit nama')),
        TextButton(onPressed: photo, child: const Text('Pilih foto')),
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
            avatar: const Icon(Icons.stars, color: gold),
            label: Text(name),
          ),
      ],
    ),
    const SizedBox(height: 16),
    Text('Pencapaian · ${p.earned.length}/${badges.length}', style: heading),
    const Text('Sematkan hingga tiga badge.', style: TextStyle(color: soft)),
    for (final (i, key) in badges.keys.indexed)
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(
          [
            Icons.flag,
            Icons.star,
            Icons.translate,
            Icons.explore,
            Icons.diamond,
            Icons.route,
            Icons.bolt,
          ][i],
          color: p.earned.containsKey(key) ? gold : soft,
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
                          content: Text('Lepas satu badge terlebih dahulu.'),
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
    const Divider(),
    const Text('Statistik', style: heading),
    for (final g in Game.values)
      ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text(g.title),
        trailing: Text('${p.stats[g.name]?['count'] ?? 0} sesi'),
        children: [
          for (final level in g.levels)
            if (p.stats[g.name]?[level] != null)
              ListTile(
                title: Text(level),
                trailing: Text(
                  '${p.stats[g.name][level]} ${[Game.math, Game.guess, Game.vocab].contains(g) ? 'benar' : 'detik'}',
                ),
              ),
        ],
      ),
    const SizedBox(height: 14),
    const Text('Pengaturan', style: heading),
    for (final e in {
      'sound': 'Suara',
      'haptic': 'Getaran',
      'still': 'Kurangi animasi',
      'assist': 'Koordinat Color Puzzle',
    }.entries)
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(e.value),
        value: p.state[e.key],
        onChanged: (v) {
          p.state[e.key] = v;
          update();
        },
      ),
    const Text(
      'Data hanya tersimpan di perangkat ini. Menghapus data aplikasi akan menghapus progres dan koleksi.',
      style: TextStyle(color: soft),
    ),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: page == 0
          ? Semantics(
              label: 'Logiq',
              header: true,
              child: CustomPaint(
                size: const Size(102, 24),
                painter: LogiqMark(),
              ),
            )
          : Text(page == 1 ? 'Toko' : 'Profil', style: heading),
      actions: [
        TextButton.icon(
          onPressed: () => select(1),
          icon: const Icon(Icons.monetization_on, color: gold),
          label: Text(
            '${p.gold} Gold',
            style: const TextStyle(color: gold, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580),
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
    bottomNavigationBar: NavigationBar(
      selectedIndex: page,
      onDestinationSelected: select,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.sports_esports_rounded),
          label: 'Beranda',
        ),
        NavigationDestination(
          icon: Icon(Icons.storefront_rounded),
          label: 'Toko',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_rounded),
          label: 'Profil',
        ),
      ],
    ),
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
