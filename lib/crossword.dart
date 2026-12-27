import 'dart:math';

import 'games.dart';

class Entry {
  final String word, clue;
  final int start;
  final bool down;
  const Entry(this.word, this.clue, this.start, this.down);
  List<int> cells(int n) =>
      List.generate(word.length, (i) => start + i * (down ? n : 1));
}

// IDs are persisted. Append new layouts without reordering existing boards.
const layouts = <List<Entry>>[
  [
    Entry('BUKU', 'Kumpulan halaman berjilid', 0, false),
    Entry('BOLA', 'Benda bulat yang ditendang ke gawang', 0, true),
  ],
  [
    Entry('KOPI', 'Minuman dari biji sangrai', 0, false),
    Entry('KUDA', 'Tunggangan yang meringkik', 0, true),
  ],
  [
    Entry('SAPI', 'Penghasil susu yang melenguh', 0, false),
    Entry('SAPU', 'Alat untuk membersihkan debu di lantai', 0, true),
  ],
  [
    Entry('SENDOK', 'Alat makan untuk menyendok kuah', 0, false),
    Entry('KALUNG', 'Perhiasan melingkar di leher', 5, true),
    Entry('ANJING', 'Hewan yang menggonggong', 30, false),
    Entry('BANTAL', 'Penyangga kepala saat tidur', 12, false),
  ],
  [
    Entry('LANTAI', 'Permukaan ruangan yang dipijak', 30, false),
    Entry('WORTEL', 'Sayuran jingga kaya beta karoten', 0, true),
    Entry('POLISI', 'Petugas penegak hukum', 5, true),
    Entry('DOMPET', 'Tempat menyimpan uang di saku', 3, true),
  ],
  [
    Entry('KERTAS', 'Lembaran untuk menulis atau menggambar', 18, false),
    Entry('KERETA', 'Kendaraan yang berjalan di rel', 1, true),
    Entry('HANDUK', 'Kain pengering tubuh', 30, false),
    Entry('PENSIL', 'Alat tulis berisi grafit', 6, false),
  ],
  [
    Entry('DANAU', 'Genangan air luas dikelilingi daratan', 16, false),
    Entry('AKAR', 'Bagian tumbuhan yang menyerap air', 17, true),
    Entry('KIPAS', 'Alat penghasil angin', 28, false),
    Entry('ULAT', 'Tahap sebelum menjadi kepompong', 5, true),
    Entry('ANGGUR', 'Buah kecil bergerombol', 1, false),
    Entry('HAKIM', 'Pengambil putusan di pengadilan', 14, true),
  ],
  [
    Entry('SALJU', 'Kristal es yang turun dari langit', 30, false),
    Entry('NANAS', 'Buah bermata banyak dan bermahkota', 2, true),
    Entry('MANGGA', 'Buah dengan varietas arumanis', 14, false),
    Entry('GULA', 'Pemanis dari tebu', 27, true),
    Entry('PANTAI', 'Tepi laut berpasir', 0, false),
    Entry('PEPAYA', 'Buah lonjong dengan banyak biji hitam', 43, false),
  ],
  [
    Entry('KOKI', 'Ahli memasak', 0, false),
    Entry('KABUT', 'Awan di dekat permukaan tanah', 0, true),
    Entry('KAMERA', 'Alat untuk memotret', 2, true),
    Entry('PAYUNG', 'Pelindung hujan bertangkai', 36, false),
    Entry('TANGGA', 'Susunan pijakan untuk naik', 13, true),
    Entry('GURUN', 'Wilayah kering seperti Sahara', 18, true),
  ],
];

void setupCrossword(Round s, Random r, {int? board}) {
  final id = board ?? 3 * s.level + r.nextInt(3);
  s.data.addAll({
    'layout': id,
    'size': [4, 6, 7][s.level],
    'locked': <int>[],
    'fill': <String, dynamic>{},
    'hints': 2,
  });
  s._buildRack(r);
}

extension Crossword on Round {
  List<Entry> get entries => layouts[data['layout']];
  Entry get entry => entries[index];
  List get locked => data['locked'];
  Data get fill => data['fill'];
  List get rack => data['rack'];
  List<int> get starts => entries.map((e) => e.start).toSet().toList()..sort();
  int number(int cell) => starts.indexOf(cell) + 1;
  String get clueTitle =>
      '${number(entry.start)} ${entry.down ? 'Menurun' : 'Mendatar'}';
  Map<int, String> get letters => {
    for (final e in entries)
      for (final (j, cell) in e.cells(size).indexed) cell: e.word[j],
  };
  List<int> get missing =>
      entry.cells(size).where((c) => !locked.contains(c)).toList();
  List<int> get blanks =>
      missing.where((c) => !fill.containsKey('$c')).toList();

  void selectWord(int cell) {
    if (done) return;
    final candidates = [
      for (final (i, e) in entries.indexed)
        if (e.cells(size).contains(cell)) i,
    ];
    if (candidates.isEmpty) return;
    final next =
        candidates[(candidates.indexOf(index) + 1) % candidates.length];
    if (index != next) {
      data['index'] = next;
      fill.clear();
      _buildRack();
    }
  }

  void _buildRack([Random? random]) {
    if (done) return;
    final r = random ?? Random();
    final answer = letters;
    final next = [
      for (final i in blanks) answer[i]!,
      for (int i = 0; i < level * 2; i++)
        'ABCDEFGHIJKLMNOPQRSTUVWXYZ'[r.nextInt(26)],
    ];
    data['rack'] = next;
    shuffleRack(r);
  }

  void shuffleRack([Random? random]) {
    if (done) return;
    final before = rack.join();
    rack.shuffle(random);
    if (rack.join() == before && rack.toSet().length > 1) {
      rack.add(rack.removeAt(0));
    }
  }

  void eraseLetter() {
    if (done || fill.isEmpty) return;
    final key = fill.keys.last;
    rack.add(fill.remove(key));
  }

  void helpLetter() {
    if (done || data['hints'] == 0 || missing.isEmpty) return;
    data['hints']--;
    final cell = blanks.firstOrNull ?? missing.first;
    locked.add(cell);
    fill.clear();
    _advance();
  }

  void place(int slot) {
    if (done || slot < 0 || slot >= rack.length || blanks.isEmpty) return;
    fill['${blanks.first}'] = rack.removeAt(slot);
    if (blanks.isEmpty && missing.every((c) => fill['$c'] == letters[c])) {
      locked.addAll(missing);
      fill.clear();
      _advance();
    }
  }

  void _advance() {
    bool solved(Entry e) => e.cells(size).every(locked.contains);
    data['score'] = entries.where(solved).length;
    data['done'] = score == entries.length;
    if (done) return;
    while (solved(entry)) {
      data['index'] = (index + 1) % entries.length;
    }
    _buildRack();
  }

  bool get validCrossword {
    if (data['layout'] is! int ||
        data['layout'] < 0 ||
        data['layout'] ~/ 3 != level ||
        index >= entries.length ||
        size != [4, 6, 7][level] ||
        data['hints'] is! int ||
        data['hints'] < 0 ||
        data['hints'] > 2) {
      return false;
    }
    final answer = letters;
    final available = [...rack, ...fill.values];
    return locked.toSet().length == locked.length &&
        locked.every(answer.containsKey) &&
        score ==
            entries.where((e) => e.cells(size).every(locked.contains)).length &&
        score < entries.length &&
        fill.keys.indexed.every((e) => e.$2 == '${missing[e.$1]}') &&
        available.length == missing.length + level * 2 &&
        available.every((c) => c is String && RegExp('^[A-Z]\$').hasMatch(c)) &&
        missing.every((c) => available.remove(answer[c]));
  }
}
