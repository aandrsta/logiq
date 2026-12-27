import 'dart:math';

import 'challenges.dart';
import 'circuits.dart';
import 'crossword.dart';
import 'riddles.dart';

typedef Data = Map<String, dynamic>;
const normal = ['Mudah', 'Sedang', 'Sulit'];

enum Game {
  math('Math Quiz', 'Angka', 'Pilih hasil yang tepat untuk 10 soal.'),
  color(
    'Color Puzzle',
    'Logika',
    'Ketuk dua ubin untuk menukarnya. Susun gradasi seperti contoh. Keempat sudut terkunci.',
  ),
  maze(
    'Labirin',
    'Logika',
    'Geser atau tekan panah untuk membawa karakter ke bendera.',
  ),
  sudoku(
    'Sudoku',
    'Angka',
    'Isi 1–9 tepat sekali di setiap baris, kolom, dan blok 3×3. Cubit untuk memperbesar.',
  ),
  guess(
    'Tebak Kata',
    'Bahasa',
    'Lengkapi kata dari petunjuk. Ada tiga kesempatan per soal.',
  ),
  vocab(
    'Vocab',
    'Bahasa',
    'Pilih arti dalam bahasa Indonesia. Level JLPT adalah perkiraan latihan.',
  ),
  chain(
    'Sambung Kata',
    'Bahasa',
    'Mulai dengan huruf terakhir kata sebelumnya. Buat 10 sambungan berbeda dari kamus lokal. Mode cepat memberi 20 detik per kata.',
  ),
  logic(
    'Teka-teki Logika',
    'Logika',
    'Pecahkan 5 soal. Pilih satu jawaban dan baca pembahasannya. Satu petunjuk tersedia per soal.',
  ),
  differences(
    'Cari Perbedaan',
    'Visual',
    'Temukan semua perbedaan di 3 pasang gambar. Ketuk salah satu gambar. Ada 3 petunjuk per sesi.',
  ),
  memory(
    'Ingat Pola',
    'Visual',
    'Ulangi 5 pola sesuai urutan. Tiga kesalahan dalam satu ronde mengakhiri sesi.',
  ),
  lights(
    'Lampu Logika',
    'Logika',
    'Padamkan semua lampu. Ketuk ubin untuk membalik lampu itu dan tetangga tepat di atas, bawah, kiri dan kanan. Minimalkan langkah. Jika seri, waktu tercepat menang.',
  ),
  crossword(
    'Susun Kata',
    'Bahasa',
    'Ketuk kata di papan lalu susun huruf sesuai petunjuk. Ketuk lagi di persimpangan untuk berganti arah. Jawaban benar terkunci. Berganti kata menghapus isian sementara.',
  ),
  signal(
    'Jalur Sinyal',
    'Logika',
    'Hubungkan sumber petir ke semua penerima berbentuk cincin. Ketuk ubin mana pun untuk memutarnya 90° searah jarum jam. Jalur berarus menyala.',
  );

  static const catalog = [
    math,
    lights,
    crossword,
    signal,
    maze,
    differences,
    guess,
    chain,
    sudoku,
    vocab,
    logic,
    memory,
  ];
  const Game(this.title, this.category, this.help);
  final String title, category, help;
  List<String> get levels => switch (this) {
    Game.vocab => [
      'Inggris · Dasar',
      'Inggris · Menengah',
      'Inggris · Lanjut',
      for (int i = 5; i >= 1; i--) 'Jepang · JLPT N$i',
    ],
    Game.chain => ['Santai', 'Cepat'],
    _ => normal,
  };
}

class Bank {
  final List<String> boards;
  final List<List<String>> words, clues;
  final Set<String> dictionary;
  final Map<String, List<String>> byLetter = {};
  final recent = <int, List<String>>{};
  Bank(List<String> files)
    : boards = lines(files[0]),
      words = lines(files[1]).map((e) => e.split('|')).toList(),
      clues = lines(files[2]).map((e) => e.split(':')).toList(),
      dictionary = lines(files[3])
          .map((w) => w.trim().toLowerCase())
          .where((w) => w.isNotEmpty)
          .toSet() {
    for (final word in dictionary) {
      (byLetter[word[0]] ??= []).add(word);
    }
  }
  static List<String> lines(String s) => s.trim().split(RegExp(r'\r?\n'));
  String start(Random r, List used) {
    final candidates = dictionary
        .where((w) => !used.contains(w) && canContinue(w, [...used, w]))
        .toList();
    return candidates[r.nextInt(candidates.length)];
  }

  bool canContinue(String word, List used) =>
      (byLetter[word[word.length - 1]] ?? []).any((s) => !used.contains(s));
  List<Data> quiz(Game game, int level, Random r) {
    if (game == Game.guess) {
      final history = recent.putIfAbsent(level, () => []);
      final pool =
          clues
              .where((p) => p[2] == '$level' && !history.contains(p[0]))
              .toList()
            ..shuffle(r);
      final selected = pool.take(5).toList();
      history.addAll(selected.map((p) => p.first));
      if (history.length > 25) history.removeRange(0, history.length - 25);
      return [
        for (final p in selected)
          {
            'q': p[1],
            'a': p.first,
            if (p.length > 3) 'alternatives': p.skip(3).toList(),
          },
      ];
    }
    if (game == Game.vocab) {
      final pool = words.where((p) => p.first == '$level').toList()..shuffle(r);
      return [
        for (final p in pool.take(10))
          {
            'q': p[1],
            'reading': p[2],
            'a': p[3],
            'example': p[4],
            'options': choices(p[3], pool.map((v) => v[3]), r),
          },
      ];
    }
    final questions = <String, Data>{};
    while (questions.length < 10) {
      int a = r.nextInt(level == 0 ? 20 : 12) + 1,
          b = r.nextInt(12) + 1,
          c = r.nextInt(15) + 1;
      final (q, n) = switch (level * 2 + r.nextInt(2)) {
        0 => ('$a + $b', a + b),
        1 => ('${a + b} − $b', a),
        2 => ('$a × $b', a * b),
        3 => ('${a * b} ÷ $b', a),
        4 => ('($a + $b) × $c', (a + b) * c),
        _ => ('$a × $b + $c', a * b + c),
      };
      questions[q] = {
        'q': q,
        'a': '$n',
        'options': choices('$n', [
          for (int i = max(0, n - 5); i <= n + 5; i++) '$i',
        ], r),
      };
    }
    return questions.values.toList();
  }

  List<String> choices(String a, Iterable<String> pool, Random r) {
    final wrong = (pool.toSet()..remove(a)).toList()..shuffle(r);
    return [a, ...wrong.take(3)]..shuffle(r);
  }
}

List<int> neighbors(int i, int n) => [
  if (i >= n) i - n,
  if (i % n > 0) i - 1,
  if (i % n < n - 1) i + 1,
  if (i + n < n * n) i + n,
];
List<int> maze(int n, Random r) {
  final cells = List.filled(n * n, 0), stack = [0];
  while (stack.isNotEmpty) {
    final i = stack.last,
        options = neighbors(i, n).where((v) => cells[v] == 0).toList();
    if (options.isEmpty) {
      stack.removeLast();
      continue;
    }
    final j = options[r.nextInt(options.length)];
    cells[i] |= direction(j - i, n);
    cells[j] |= direction(i - j, n);
    stack.add(j);
  }
  return cells;
}

int direction(int d, int n) => d == 1
    ? 1
    : d == n
    ? 2
    : d == -1
    ? 4
    : 8;
int shortest(List cells, int n) {
  final distance = List.filled(cells.length, -1), queue = [0];
  distance[0] = 0;
  for (int k = 0; k < queue.length; k++) {
    final i = queue[k];
    for (final j in neighbors(i, n)) {
      if (distance[j] < 0 && (cells[i] & direction(j - i, n)) != 0) {
        distance[j] = distance[i] + 1;
        queue.add(j);
      }
    }
  }
  return distance.last;
}

bool corner(int i, int n) =>
    (i % n == 0 || i % n == n - 1) && (i ~/ n == 0 || i ~/ n == n - 1);
bool ordered(List tiles) {
  for (int i = 0; i < tiles.length; i++) {
    if (tiles[i] != i) return false;
  }
  return true;
}

List<int> puzzle(int n, Random r) {
  final ids = [
    for (int i = 0; i < n * n; i++)
      if (!corner(i, n)) i,
  ];
  final tiles = List.generate(n * n, (i) => i);
  do {
    final shuffled = ids.toList()..shuffle(r);
    for (final i in ids) {
      tiles[i] = shuffled.removeLast();
    }
  } while (ordered(tiles));
  return tiles;
}

bool clash(List board, int i) {
  if (board[i] == 0) return false;
  for (int j = 0; j < 81; j++) {
    if (i != j &&
        board[i] == board[j] &&
        (i ~/ 9 == j ~/ 9 ||
            i % 9 == j % 9 ||
            (i ~/ 27 == j ~/ 27 && i % 9 ~/ 3 == j % 9 ~/ 3))) {
      return true;
    }
  }
  return false;
}

class Round {
  final Data data;
  Round(this.data);
  Game get game => Game.values.byName(data['game']);
  int get level => data['level'];
  int get size => data['size'];
  bool get isQuiz => data.containsKey('quiz');
  String get progress => switch (game) {
    Game.lights =>
      "${data['moves']} langkah · ${tiles.where((e) => e == 1).length} nyala",
    Game.signal =>
      '${receivers.where(lit.contains).length}/${receivers.length} penerima',
    Game.crossword => '$score/${entries.length} kata',
    Game.differences => '$score dari ${3 * perScene} perbedaan',
    Game.memory =>
      'Ronde ${index + 1} dari 5 · ${partial.length}/${sequence.length} petak',
    Game.chain => '$score dari 10 sambungan',
    Game.sudoku =>
      '${81 - tiles.where((v) => v == 0).length} dari 81 sel terisi',
    Game.maze => '${data['moves']} langkah',
    Game.color =>
      '${tiles.indexed.where((e) => e.$1 == e.$2).length} dari ${tiles.length} ubin tepat',
    _ => 'Soal ${index + 1} dari ${questions.length} · $score benar',
  };
  int get metric => game == Game.lights
      ? data['moves']
      : isQuiz
      ? score
      : elapsed;
  int get score => data['score'];
  int get index => data['index'];
  List get tiles => data['tiles'];
  List get questions => data['quiz'];
  Data get current => questions[index];
  bool get done => data['done'];
  int get elapsed => data['elapsed'];
  bool get timed => game == Game.chain && level == 1;
  int get part => data['part'] ?? 0;
  int get turnPart => data['turnPart'] ?? 0;
  int get remaining =>
      20 - ((elapsed - (data['turn'] as int)) * 10 + part - turnPart) ~/ 10;
  int get displaySeconds => timed ? remaining : elapsed;
  bool get failed =>
      (timed && remaining <= 0) || (game == Game.memory && data['tries'] >= 3);
  static bool canResume(Game expected, dynamic snapshot) {
    if (snapshot is! Data) return false;
    try {
      final s = Round(snapshot);
      if (s.game != expected ||
          s.done ||
          s.level < 0 ||
          s.level >= expected.levels.length ||
          s.elapsed < 0 ||
          s.index < 0 ||
          s.score < 0 ||
          snapshot['tries'] is! int ||
          snapshot['moves'] is! int ||
          snapshot['tries'] < 0 ||
          snapshot['moves'] < 0 ||
          (snapshot['part'] ?? 0) is! int ||
          (snapshot['part'] ?? 0) < 0 ||
          (snapshot['part'] ?? 0) >= 10 ||
          (snapshot['selected'] ?? -1) is! int ||
          (snapshot['selected'] ?? -1) < -1 ||
          (snapshot['selected'] ?? -1) >= (snapshot['tiles']?.length ?? 0) ||
          (snapshot['draft'] ?? '') is! String ||
          (snapshot['message'] ?? '') is! String ||
          snapshot['id'] is! int ||
          snapshot['format'] != 1) {
        return false;
      }
      switch (expected) {
        case Game.lights:
        case Game.signal:
          return s.validCircuit;
        case Game.crossword:
          return s.validCrossword;
        case Game.memory:
          return s.validPattern;
        case Game.differences:
          return s.validScenes;
        case Game.logic:
        case Game.math:
        case Game.vocab:
        case Game.guess:
          return s.questions.length ==
                  (expected == Game.guess || expected == Game.logic ? 5 : 10) &&
              s.index < s.questions.length &&
              s.score <= s.index + (snapshot['feedback'] == true ? 1 : 0) &&
              !(s.index == s.questions.length - 1 &&
                  snapshot['feedback'] != null) &&
              (snapshot['feedback'] ?? false) is bool &&
              s.questions.every(
                (q) =>
                    q is Data &&
                    (expected != Game.logic ||
                        q['hint'] is String && q['example'] is String) &&
                    q['q'] is String &&
                    q['q'].isNotEmpty &&
                    q['a'] is String &&
                    q['a'].isNotEmpty &&
                    (q['reading'] ?? '') is String &&
                    (q['example'] ?? '') is String &&
                    (expected == Game.guess
                        ? q['a'].length >= 2 &&
                              (q['letter'] == null ||
                                  q['letter'] is int &&
                                      q['letter'] >= 0 &&
                                      q['letter'] < q['a'].length) &&
                              (q['alternatives'] == null ||
                                  q['alternatives'] is List &&
                                      q['alternatives'].every(
                                        (a) => a is String,
                                      ))
                        : q['options'] is List &&
                              q['options'].length == 4 &&
                              q['options'].toSet().length == 4 &&
                              q['options'].contains(q['a']) &&
                              q['options'].every((o) => o is String)),
              );
        case Game.chain:
          return snapshot['used'] is List &&
              snapshot['used'].isNotEmpty &&
              snapshot['used'].every((w) => w is String && w.isNotEmpty) &&
              (snapshot['starts'] == null ||
                  snapshot['starts'] is List &&
                      snapshot['starts'].isNotEmpty &&
                      snapshot['starts'].first == 0 &&
                      snapshot['starts'].every(
                        (i) =>
                            i is int && i >= 0 && i < snapshot['used'].length,
                      )) &&
              s.score < 10 &&
              snapshot['turn'] is int &&
              snapshot['turn'] >= 0 &&
              s.turnPart >= 0 &&
              s.turnPart < 10 &&
              snapshot['turn'] * 10 + s.turnPart <= s.elapsed * 10 + s.part &&
              !s.failed;
        case Game.color:
          return snapshot['palette'] is int &&
              snapshot['palette'] >= 0 &&
              snapshot['palette'] < 4 &&
              !ordered(s.tiles) &&
              s.tiles.indexed.every(
                (e) => !corner(e.$1, s.size) || e.$1 == e.$2,
              ) &&
              s.size == 3 + s.level &&
              s.tiles.length == s.size * s.size &&
              s.tiles.toSet().length == s.tiles.length &&
              s.tiles.every((v) => v is int && v >= 0 && v < s.tiles.length);
        case Game.maze:
          return s.size == 9 + 6 * s.level &&
              s.tiles.length == s.size * s.size &&
              s.tiles.every((m) => m is int && m > 0 && m < 16) &&
              s.tiles.indexed.every(
                (e) => neighbors(e.$1, s.size).every(
                  (j) =>
                      ((e.$2 & direction(j - e.$1, s.size)) != 0) ==
                      ((s.tiles[j] & direction(e.$1 - j, s.size)) != 0),
                ),
              ) &&
              s.index < s.tiles.length - 1 &&
              shortest(s.tiles, s.size) > 0;
        case Game.sudoku:
          return s.size == 9 &&
              s.tiles.length == 81 &&
              snapshot['base'] is String &&
              RegExp(r'^[0-9]{81}$').hasMatch(snapshot['base']) &&
              s.tiles.indexed.every(
                (e) =>
                    e.$2 is int &&
                    e.$2 >= 0 &&
                    e.$2 <= 9 &&
                    (snapshot['base'][e.$1] == '0' ||
                        snapshot['base'][e.$1] == '${e.$2}'),
              ) &&
              snapshot['notes'] is List &&
              snapshot['notes'].every((v) => v is int && v >= 0 && v < 1024) &&
              snapshot['notes'].length == 81 &&
              snapshot['undo'] is List &&
              snapshot['undo'].every(
                (u) =>
                    u is List &&
                    u.length == 3 &&
                    u.every((v) => v is int && v >= 0) &&
                    u[0] < 81 &&
                    u[1] < 10 &&
                    u[2] < 1024,
              );
      }
    } catch (_) {
      return false;
    }
  }

  static Round create(Game game, int level, Bank bank, int seed) {
    final r = Random(seed);
    final s = Round({
      'id': seed,
      'format': 1,
      'game': game.name,
      'level': level,
      'score': 0,
      'index': 0,
      'elapsed': 0,
      'turn': 0,
      'done': false,
      'moves': 0,
      'tries': 0,
    });
    final d = s.data;
    switch (game) {
      case Game.lights:
        setupLights(s, r);
      case Game.signal:
        setupSignal(s, r);
      case Game.crossword:
        setupCrossword(s, r);
      case Game.logic:
        d['quiz'] = logicQuiz(level, r);
      case Game.memory:
        setupPatterns(s, r);
      case Game.differences:
        setupScenes(s, r);
      case Game.math:
      case Game.guess:
      case Game.vocab:
        d['quiz'] = bank.quiz(game, level, r);
      case Game.color:
        d['size'] = 3 + level;
        d['tiles'] = puzzle(s.size, r);
        d['palette'] = r.nextInt(4);
      case Game.maze:
        d['size'] = 9 + level * 6;
        d['tiles'] = maze(s.size, r);
        d['best'] = shortest(s.tiles, s.size);
      case Game.sudoku:
        final board = bank.boards[30 * level + r.nextInt(30)];
        d['size'] = 9;
        d['base'] = board;
        d['tiles'] = board.split('').map(int.parse).toList();
        d['notes'] = List.filled(81, 0);
        d['undo'] = [];
      case Game.chain:
        d['used'] = [bank.start(r, [])];
        d['starts'] = <int>[0];
    }
    return s;
  }

  String get mask {
    final String word = current['a'];
    return [
      for (int i = 0; i < word.length; i++)
        if (data['feedback'] != null ||
            (level == 0 && i == 0) ||
            current['letter'] == i)
          word[i].toUpperCase()
        else
          '_',
    ].join(' ');
  }

  void revealLetter() {
    if (done || data['feedback'] != null || current['letter'] != null) return;
    final String word = current['a'];
    current['letter'] = word.length - 1;
  }

  void answer(String value) {
    if (done || data['feedback'] != null) return;
    final right =
        value.trim().toLowerCase() == current['a'].toString().toLowerCase() ||
        current['alternatives']?.contains(value.trim().toLowerCase()) == true;
    data['tries']++;
    if (game == Game.guess && !right && data['tries'] < 3) return;
    if (right) data['score']++;
    current['correct'] = right;
    current['given'] = value;
    data['feedback'] = right;
    if (index == questions.length - 1) data['done'] = true;
  }

  void next() {
    if (done || data['feedback'] == null) return;
    data['index']++;
    data['tries'] = 0;
    data.remove('feedback');
  }

  void swap(int i, int j) {
    if (done || i == j || corner(i, size) || corner(j, size)) return;
    final v = tiles[i];
    tiles[i] = tiles[j];
    tiles[j] = v;
    data['moves']++;
    data['done'] = ordered(tiles);
  }

  void move(int delta) {
    final j = index + delta;
    if (done ||
        !neighbors(index, size).contains(j) ||
        (tiles[index] & direction(delta, size)) == 0) {
      return;
    }
    data['index'] = j;
    data['moves']++;
    data['done'] = j == tiles.length - 1;
  }

  void digit(int i, int value, bool note) {
    if (done || i < 0 || data['base'][i] != '0') return;
    final List notes = data['notes'], undo = data['undo'];
    undo.add([i, tiles[i], notes[i]]);
    if (undo.length > 150) undo.removeAt(0);
    if (note && value > 0 && tiles[i] == 0) {
      notes[i] ^= 1 << value;
    } else {
      tiles[i] = value;
      notes[i] = 0;
    }
    data['done'] =
        !tiles.contains(0) &&
        !List.generate(81, (j) => j).any((j) => clash(tiles, j));
  }

  void back() {
    final List undo = data['undo'];
    if (done || undo.isEmpty) return;
    final prev = undo.removeLast();
    tiles[prev[0]] = prev[1];
    data['notes'][prev[0]] = prev[2];
  }

  String connect(String word, Bank bank) {
    word = word.trim().toLowerCase();
    final List used = data['used'];
    final String prev = used.last;
    if (done || failed) return 'Waktu habis';
    if (!word.startsWith(prev[prev.length - 1])) {
      return 'Awali dengan ${prev[prev.length - 1].toUpperCase()}';
    }
    if (used.contains(word)) return 'Kata sudah dipakai';
    if (!bank.dictionary.contains(word)) {
      return 'Kata ini belum ada di kamus Logiq';
    }
    used.add(word);
    data['turn'] = elapsed;
    data['turnPart'] = part;
    data['score']++;
    data['done'] = score == 10;
    if (!done && !bank.canContinue(word, used)) {
      (data['starts'] ??= <int>[0]).add(used.length);
      used.add(bank.start(Random(data['id'] + score), used));
      return 'Tidak ada sambungan tersisa. Kata awal baru diberikan, skor tetap.';
    }
    return '';
  }

  (int, int) get reward {
    if (!done || failed) return (0, 0);
    final gold = switch (game) {
      Game.math || Game.vocab => 5 + score,
      Game.logic => 5 + score * 2 + level * 2,
      Game.differences => 15 + level * 5,
      Game.guess =>
        5 +
            score * 2 -
            questions
                .where((q) => q['correct'] == true && q['letter'] != null)
                .length,
      Game.chain => 15,
      Game.sudoku => 20 + level * 10,
      _ => 10 + level * 5,
    };
    return (gold * 2, gold);
  }
}
