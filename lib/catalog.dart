import 'games.dart';

extension Catalog on Game {
  String get tagline => switch (this) {
    Game.logic => 'Uji deduksi',
    Game.memory => 'Ulangi urutan',
    Game.differences => 'Cari detail',
    Game.math => 'Hitung cepat',
    Game.color => 'Susun gradasi',
    Game.maze => 'Capai bendera',
    Game.sudoku => 'Lengkapi 1–9',
    Game.guess => 'Tebak huruf',
    Game.vocab => 'Pilih arti kata',
    Game.chain => 'Rangkai kata',
  };
  String get example => switch (this) {
    Game.logic => 'Jika A sebelum B dan B sebelum C, A pasti sebelum C.',
    Game.memory => 'Petak 2, 5, 1 menyala. Saat Giliranmu, ketuk 2 → 5 → 1.',
    Game.differences => 'Jika dua bendera berubah jadi satu, ketuk benderanya.',
    Game.math => '7 + 8 → pilih 15',
    Game.color => 'Tukar A2 dengan B2 agar baris A lengkap.',
    Game.maze => 'Jika sisi kanan terbuka, geser ke kanan satu petak.',
    Game.sudoku => 'Baris 1 2 3 4 _ 6 7 8 9 masih perlu angka 5.',
    Game.guess => 'Hewan yang mengeong · K _ _ _ _ G → KUCING',
    Game.vocab => '猫 (ねこ) → kucing',
    Game.chain => 'Buku → ular → roti',
  };
  String levelInfo(int i) => switch (this) {
    Game.logic => [
      'Urutan sederhana',
      'Gabungkan petunjuk',
      'Deduksi beberapa tahap',
    ][i],
    Game.memory => '${3 + i} × ${3 + i} · ${3 + i}–${7 + i} petak',
    Game.differences => '${3 + 2 * i} per adegan · ${9 + 6 * i} total',
    Game.math => ['Tambah dan kurang', 'Kali dan bagi', 'Operasi campuran'][i],
    Game.color => '${3 + i} × ${3 + i} ubin',
    Game.maze => '${9 + i * 6} × ${9 + i * 6} petak',
    Game.sudoku => '${[45, 36, 28][i]} angka awal',
    Game.guess => ['Hingga 4 huruf', '5–6 huruf', '7 huruf atau lebih'][i],
    Game.vocab =>
      i < 3
          ? ['Kosakata dasar', 'Kata sehari-hari', 'Istilah lanjutan'][i]
          : 'Latihan Jepang · ${['dasar', 'pemula', 'menengah', 'lanjutan', 'mahir'][i - 3]}',
    Game.chain => i == 0 ? 'Tanpa batas waktu' : '20 detik per giliran',
  };
  bool get byScore =>
      this == Game.logic ||
      this == Game.math ||
      this == Game.vocab ||
      this == Game.guess;
}
