import 'games.dart';

extension Catalog on Game {
  String get tagline => switch (this) {
    Game.lights => 'Padamkan lampu',
    Game.crossword => 'Isi TTS mini',
    Game.signal => 'Putar jalur',
    Game.logic => 'Uji deduksi',
    Game.memory => 'Ulangi urutan',
    Game.differences => 'Cari detail',
    Game.math => 'Hitung cepat',
    Game.color => 'Susun gradasi',
    Game.maze => 'Capai bendera',
    Game.sudoku => 'Lengkapi 1–9',
    Game.guess => 'Tebak dari ciri',
    Game.vocab => 'Pilih arti kata',
    Game.chain => 'Rangkai kata',
  };
  String get example => switch (this) {
    Game.lights => 'Ketuk lampu tengah untuk mencoba.',
    Game.signal => 'Dari petir di kiri, putar jalur tegak sekali agar arus mengalir ke kanan.',
    Game.crossword => 'BUKU mendatar dan BOLA menurun berbagi B. Setelah BUKU benar, susun O, L, A.',
    Game.logic => 'Jika A sebelum B dan B sebelum C, A pasti sebelum C.',
    Game.memory => 'Petak 2, 5, 1 menyala. Saat Giliranmu, ketuk 2 → 5 → 1.',
    Game.differences =>
      'Jika arah bendera berubah, ketuk bendera di salah satu gambar.',
    Game.math => 'Untuk 7 + 8, pilih 15.',
    Game.color => 'Tukar A2 dengan B2 agar baris A lengkap.',
    Game.maze => 'Jika sisi kanan terbuka, geser ke kanan satu petak.',
    Game.sudoku => 'Baris 1 2 3 4 _ 6 7 8 9 masih perlu angka 5.',
    Game.guess => 'Hewan yang mengeong · K _ _ _ _ _ → KUCING',
    Game.vocab => '猫 (ねこ) → kucing',
    Game.chain => 'Buku → ular → roti',
  };
  String levelInfo(int i) => switch (this) {
    Game.lights => '${3 + i} × ${3 + i} lampu',
    Game.signal => '${3 + i} × ${3 + i} · ${[1, 3, 4][i]} penerima',
    Game.crossword =>
      '${2 + 2 * i} kata · ${i == 0 ? 'tanpa pengecoh' : '${2 * i} pengecoh'}',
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
    Game.guess => [
      'Langsung · satu huruf terbuka',
      'Kontekstual · tanpa huruf awal',
      'Teka-teki · tanpa huruf awal',
    ][i],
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
