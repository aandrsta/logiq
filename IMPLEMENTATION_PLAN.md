# Logiq · Rencana implementasi

**Target v1** — Koleksi tujuh game asah otak berbahasa Indonesia untuk Android. Sejak pertama dibuka dalam mode pesawat, pemain bisa langsung bermain, melanjutkan sesi, mengumpulkan XP dan Gold, lalu mendandani avatar pixel miliknya. Satu profil lokal per instalasi.

**Titik awal** — Proyek Flutter sudah memiliki target Android. `lib/main.dart` dan `test/widget_test.dart` masih berisi demo counter. `pubspec.yaml` sudah memuat `material_ui`. Belum ada penyimpanan progres atau aset game. Semua keputusan dan angka di bawah merupakan usulan untuk diuji saat implementasi.

## 1. Pengalaman pemain

Saat pertama masuk, buat profil “Pemain” dengan avatar dasar gratis. Nama dan tampilan bisa diubah kapan saja. Beranda langsung menampilkan pilihan game. Tampilkan petunjuk singkat saat game pertama kali dimainkan.

1. Pilih game dan tingkat kesulitan, atau ketuk **Lanjutkan** untuk membuka sesi terakhir.
2. Main tanpa batas energi. Jeda otomatis ketika aplikasi masuk latar belakang. Simpan satu sesi aktif per game. Minta konfirmasi sebelum menggantinya.
3. Lihat hasil, perubahan XP dan Gold, progres achievement, serta pembahasan untuk kuis. Sediakan **Main lagi**, **Beranda**, dan akses ke **Toko**.
4. Coba item pada avatar, lihat sisa saldo setelah pembelian, konfirmasi pembelian, lalu pilih **Pasang**. Perubahan langsung terlihat di profil dan beranda.

### Arah visual — arcade pixel di atas awan

Gunakan langit senja nila, pulau terapung kecil dan avatar pixel yang berkedip di beranda. Setiap game punya ikon pixel sendiri. Saat bermain, sederhanakan latar agar angka, huruf, dan warna papan mudah dibedakan.

~~~text
 LOGIQ                         ◈ 125 Gold
 ┌──────────────────────────────────────┐
 │  [avatar]  Raka             Level 4  │
 │            ████████░░░░  80/130 XP   │
 └──────────────────────────────────────┘
 Lanjutkan · Sudoku · Mudah           ▶

 Semua      Logika      Angka      Bahasa
 ┌────────────────┐  ┌────────────────┐
 │  ▦  Sudoku     │  │  ▧  Labirin    │
 └────────────────┘  └────────────────┘
 ┌────────────────┐  ┌────────────────┐
 │  ±  Kuis Math  │  │  ▩  Warna      │
 └────────────────┘  └────────────────┘
               … gulir …
    Beranda          Toko         Profil
~~~

- **Beranda** memuat tujuh kartu dalam dua kolom. Sembunyikan bagian Lanjutkan jika belum ada sesi. Tampilkan penanda pada setiap kartu yang punya sesi tersimpan.
- **Toko** memiliki kategori Outfit, Bingkai, Efek dan Banner. **Profil** menampilkan banner, foto atau avatar, tiga badge pilihan, statistik per game, lemari koleksi, daftar achievement dan pengaturan.
- **Palet** memakai latar `#15162E`, panel `#282B50`, teks `#FAF7EE`, aksi utama mint `#68F2C1` dan Gold `#FFD166`. Gunakan teks gelap pada tombol mint. Pisahkan palet papan Color Puzzle dari tema aplikasi.
- Gunakan font pixel lokal untuk judul pendek, sans-serif untuk soal dan font pendukung kana/kanji yang diuji offline. Render sprite 32×32 pada kelipatan bulat tanpa smoothing. Sediakan target sentuh minimal 48 dp untuk tombol, opsi kurangi animasi, suara dan getaran. Papan rapat seperti Sudoku perlu pilihan perbesaran.

## 2. Aturan tujuh game

| Game | Cara bermain dan akhir sesi | Tingkat kesulitan dan pemeriksaan |
|---|---|---|
| Kuis Matematika | Jawab 10 soal dengan empat pilihan. Setelah menjawab, tampilkan persamaan yang benar. | Mulai dari tambah dan kurang, lanjut kali, bagi bulat, lalu operasi campuran dengan tanda kurung. Pastikan empat nilai berbeda dan pembagi selalu bukan nol. |
| Color Puzzle | Susun ubin acak menjadi gradasi dua dimensi. Ketuk dua ubin untuk menukar posisi. Sudut bertanda gembok tetap di tempat. Menang saat semua ubin cocok dengan target. | 3×3, 4×4, 5×5. Susun target dari palet terkurasi, acak hanya ubin bebas, tolak papan yang sudah selesai atau punya warna duplikat. Sediakan pratinjau target dan mode bantu dengan pola baris serta titik kolom. |
| Labirin | Gerakkan avatar dari pintu masuk ke bendera lewat gestur geser atau tombol arah. Catat langkah dan waktu aktif. | Buat jalur dengan randomized DFS. Gunakan BFS untuk memastikan pintu keluar terjangkau dan menghitung rute terpendek. Naikkan ukuran dari 9×9 ke 15×15 dan 21×21. Tolak langkah menembus dinding. |
| Sudoku | Isi papan 9×9 dengan angka 1–9. Sediakan catatan kandidat, hapus, urungkan dan sorotan konflik. Menang jika semua baris, kolom dan kotak 3×3 valid. | Mulai dari bank papan lokal dengan satu solusi yang diverifikasi saat build. Kelompokkan berdasarkan teknik penyelesaian yang diperlukan. Sel petunjuk terkunci. |
| Tebak Kata | Tampilkan huruf pertama, terakhir, jumlah huruf dan petunjuk. Contoh `K _ _ _ _ G` dengan petunjuk “hewan yang suka mengeong” untuk KUCING. Lima soal, tiga percobaan per soal. | Naikkan panjang kata dan kurangi detail petunjuk. Bentuk slot otomatis dari jawaban. Terima alternatif yang sesuai petunjuk dan pola jika tercantum dalam data. |
| Vocab Inggris & Jepang | Pilih bahasa dan level, lalu pilih arti bahasa Indonesia dari empat opsi untuk 10 soal. Contoh **猫** → kucing. Setelah menjawab, tampilkan bacaan **ねこ**, arti dan contoh penggunaan. | Inggris dasar, menengah dan lanjut. Jepang memakai kelompok latihan JLPT N5, N4, N3, N2, N1. Sediakan tombol bantu bacaan. Gunakan pengecoh sejenis dan konteks untuk kata bermakna ganda. |
| Sambung Kata | Mulai dari kata acak. Ketik kata Indonesia yang dimulai dengan huruf terakhir kata sebelumnya, misalnya **buku → ular → roti**. Menang setelah 10 sambungan sah. | Mode santai tanpa waktu, mode cepat dengan waktu per giliran. Cek kamus lokal, larang pengulangan, tampilkan alasan penolakan. Jika tidak ada lanjutan yang tersisa, beri kata awal baru tanpa menghapus skor. |

### Persiapan konten

- Simpan paket versi awal dalam `assets/content/`. Catat sumber, izin penggunaan, versi dan peninjau setiap paket. Gunakan materi buatan sendiri atau berlisensi sesuai kebutuhan distribusi.
- Untuk vocab, simpan ID stabil, bahasa, level, kata, bacaan, konteks, arti Indonesia, tiga pilihan salah dan contoh. Level JLPT adalah perkiraan latihan yang perlu ditinjau pengajar. Hindari klaim sebagai daftar resmi atau prediksi kelulusan.
- Target uji awal 30 entri per level yang dibuka. Target v1 minimal 100 per level Jepang dan Inggris, 150 soal Tebak Kata, 2.000 kata Sambung Kata dan 30 Sudoku per tingkat. Audit ketersediaan lanjutan per huruf. Mulai kurasi sejak tahap 1.
- Jalankan validator sebelum build untuk mengecek ID ganda, level kosong, pilihan ambigu yang ditandai peninjau, kelengkapan bacaan, panjang pola dan solusi Sudoku. Acak soal tanpa pengulangan dalam satu sesi. Simpan urutan opsi agar tidak berubah saat dilanjutkan.

## 3. Progres dan koleksi

**XP** menentukan level dan tidak dibelanjakan. Mulai dari level 1. Biaya naik dari level L adalah `100 + 10 × (L − 1)` XP. Bawa kelebihan XP ke level berikutnya. **Gold** hanya untuk kosmetik. Semua game dan tingkat kesulitan tersedia tanpa pembelian.

| Sesi | XP | Gold |
|---|---:|---:|
| Matematika atau Vocab, 10 soal selesai | 10 + 2 per benar | 5 + 1 per benar |
| Tebak Kata, 5 soal selesai | 10 + 4 per kata benar | 5 + 2 per kata benar |
| Sambung Kata, 10 sambungan tercapai | 30 | 15 |
| Color Puzzle atau Labirin, mudah / sedang / sulit selesai | 20 / 30 / 40 | 10 / 15 / 20 |
| Sudoku, mudah / sedang / sulit selesai | 40 / 60 / 80 | 20 / 30 / 40 |

Contoh alur awal dengan saldo nol — dua kuis dengan masing-masing 8 jawaban benar menghasilkan 52 XP dan 26 Gold. Pemain sudah bisa membeli topi seharga 25 Gold dan masih punya 1 Gold. Saat uji coba, ukur waktu sampai pembelian pertama dan Gold per menit tiap game. Sesuaikan hadiah jika satu mode terlalu dominan.

- **Achievement** adalah pencapaian terukur. **Badge** adalah ikon penghargaan yang bisa dipajang. Contoh *Langkah Pertama* untuk sesi pertama, *Poliglot* untuk satu kuis selesai di tiap bahasa, dan *Penjelajah* untuk menyelesaikan ketujuh game. Buka satu kali dan simpan tanggalnya.
- **Lemari** menyusun lapisan tubuh, baju, rambut, topi dan aksesori pada titik acuan yang sama. Sediakan opsi lepas per slot. Harga awal topi 25, baju 60, bingkai 80, banner 120 dan efek animasi 180 Gold.
- **Foto profil** opsional dari galeri. Salin potongan foto ke penyimpanan privat aplikasi. Jika file hilang, gunakan avatar. Bingkai dan efek seperti kilau bintang berlaku pada keduanya. Saat foto aktif, outfit tetap terlihat pada karakter di beranda. Banner punya slot sendiri. Sediakan versi diam untuk semua efek.

## 4. Arsitektur Flutter dan data offline

Pakai widget Flutter untuk navigasi dan kontrol, `CustomPainter` untuk papan yang membutuhkan gambar khusus, serta mesin aturan Dart murni per game. Mulai dengan `ChangeNotifier` per fitur dan injeksi repository lewat konstruktor. Gunakan SQLite melalui `sqflite` untuk transaksi lokal. Tambahkan dependensi saat fiturnya dikerjakan.

~~~text
lib/
  main.dart                  bootstrap database, migrasi, aplikasi
  app/                       rute, tema, navigasi
  core/                      storage, audio, komponen pixel, jam dan RNG
  features/
    home/  profile/  shop/  progression/
    games/
      shared/                katalog, sesi, jeda, hasil
      math/  color/  maze/  sudoku/  guess_word/  vocab/  word_chain/
assets/
  content/  sprites/  fonts/  audio/
tool/                        validator konten dan papan
~~~

Setiap game mendaftarkan ID, judul, kategori, ikon, pilihan level dan pembuat layar. Mesin menerima konfigurasi serta seed, memvalidasi aksi, menghasilkan state baru dan mengembalikan hasil akhir. UI mengirim aksi. Hanya layanan progres yang boleh menghitung hadiah dan mengubah saldo.

| Data SQLite | Isi dan aturan |
|---|---|
| player, settings | Nama, lokasi foto, total XP, Gold nonnegatif, preferensi. Hitung level dari total XP. |
| sessions | ID unik, game, level, status, seed, versi konten dan format, snapshot papan atau soal, langkah, waktu aktif dan hasil. |
| ledger | Riwayat perubahan Gold dan XP dengan kunci peristiwa unik, misalnya `reward/<sessionId>` atau `buy/<itemId>`. |
| inventory, equipped | Kepemilikan unik per item dan satu pilihan per slot. Katalog harga serta aset dibundel lokal. |
| achievements, pinned_badges | Progres, tanggal terbuka dan maksimal tiga badge yang sudah dimiliki. |

**Aturan penyimpanan**

1. Simpan setelah aksi sah dan saat jeda. Urutkan penulisan agar snapshot lama tidak menimpa yang baru. Simpan waktu aktif, bukan selisih waktu selama aplikasi tertutup.
2. Saat aksi terakhir, simpan hasil, ubah sesi aktif menjadi selesai, tulis ledger, tambah saldo dan evaluasi achievement dalam satu transaksi. Jika sesi sudah selesai, kembalikan hasil tersimpan. Membuka ulang hasil atau mengetuk dua kali tidak menambah hadiah. Sesi yang dibatalkan tidak memberi hadiah.
3. Saat membeli, validasi ID, harga katalog, kepemilikan dan saldo dalam satu transaksi. Kurangi saldo, catat pembelian dan masukkan item ke inventaris bersama-sama. Jika gagal, pertahankan saldo dan tampilkan opsi coba lagi.
4. Versikan skema dan snapshot. Uji migrasi dengan data versi sebelumnya. Simpan isi soal aktif agar pembaruan paket tidak merusak sesi. Jika satu sesi rusak, tawarkan mulai ulang sesi itu saja. Jangan reset profil atau pembelian.
5. Seluruh aset inti ikut dalam APK. Tidak memerlukan login, server, CDN atau unduhan pertama. Jelaskan di pengaturan bahwa menghapus data aplikasi dapat menghilangkan progres. Ekspor/impor cadangan lokal menjadi prioritas setelah v1.

## 5. Urutan pengerjaan

| Tahap | Pekerjaan | Syarat selesai |
|---|---|---|
| 1 · Fondasi | Ganti demo counter dan tesnya. Buat navigasi, tema pixel, profil awal, database, katalog dan komponen sesi. Mulai kurasi konten. | Instalasi baru dalam mode pesawat membuka beranda. Perubahan nama bertahan setelah restart. |
| 2 · MVP internal | Implementasikan Matematika dan Color Puzzle, hasil, XP, Gold, satu achievement, satu topi dan pratinjau profil. | Main, lanjutkan sesi, beli dan pasang topi, tutup paksa lalu buka lagi. Saldo dan tampilan tepat. |
| 3 · Logika | Tambahkan Labirin dan Sudoku, kontrol, catatan, validasi papan dan statistik terbaik. | Semua labirin uji bisa diselesaikan. Setiap Sudoku memiliki satu solusi. Jeda memulihkan papan dan catatan. |
| 4 · Bahasa | Tambahkan Tebak Kata, Vocab dan Sambung Kata, indeks kamus, filter level, pembahasan dan validator paket. | Seluruh level dapat dimainkan offline. Teks Jepang terbaca, pola kata benar dan rantai buntu tertangani. |
| 5 · Personalisasi | Lengkapi lemari, foto, bingkai, banner, efek, badge, daftar achievement dan pengaturan aksesibilitas. | Pratinjau tidak memotong saldo. Semua item bertahan setelah restart. Mode minim gerak menghentikan animasi kosmetik. |
| 6 · Rilis Android | Uji perangkat, migrasi, konsumsi memori, ukuran APK, keterbacaan dan keseimbangan hadiah. Lengkapi kredit aset. | Seluruh daftar verifikasi di bawah lulus pada build kandidat rilis. |

### Verifikasi sebelum rilis

- [ ] Unit test tiap mesin dengan seed tetap, input salah, kemenangan dan pemulihan snapshot. Uji setidaknya 1.000 seed untuk generator labirin dan warna.
- [ ] Uji transaksi dengan penyelesaian berulang, pembelian bersamaan, saldo kurang, pembatalan dan kegagalan tulis. Cocokkan saldo dengan ledger.
- [ ] Widget test untuk beranda, filter, jeda, hasil, pembelian, badge dan profil. Cek lebar 320 dp, teks besar, pembaca layar dan mode bantu warna.
- [ ] Integration test dari profil baru hingga membeli dan memasang kosmetik. Tutup paksa di tengah setiap game dan sesudah menerima hadiah. Ulangi setelah pembaruan aplikasi.
- [ ] Pada perangkat Android dalam mode pesawat sejak peluncuran pertama, selesaikan ketujuh game, buka semua level vocab, ganti foto dan gunakan toko.
- [ ] Jalankan `flutter analyze`, `flutter test`, `flutter test integration_test` dengan perangkat Android, lalu `flutter build apk --release`. Uji APK hasil build.

**Setelah v1** — Tambahkan cadangan lokal, latihan ulang vocab yang sering salah, tantangan harian dengan seed lokal, lalu pertimbangkan game memori pola dan urutan angka. Pertahankan akses offline untuk seluruh koleksi inti.
