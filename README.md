# Logiq

Arcade Flutter untuk Android dengan satu profil lokal. Semua permainan, ilustrasi vektor, kamus, soal dan progres tersedia sejak pertama dibuka dalam mode pesawat. Tidak memerlukan akun.

## Pratinjau tampilan

Tampilan Logiq memadukan panel putih, latar abu-abu, dan ilustrasi perak. Pratinjau berikut dirender dari widget Flutter pada lebar 390 dp.

| Beranda | Toko | Profil |
| --- | --- | --- |
| ![Roda permainan](docs/screens/silver-beranda.png) | ![Ruang coba](docs/screens/silver-toko.png) | ![Profil dan pencapaian](docs/screens/silver-profil.png) |

Lihat juga [Math Quiz](docs/screens/silver-kuis.png) dan [Cari Perbedaan](docs/screens/silver-perbedaan.png).

## Bermain

Putar cincin di Beranda, ketuk ikon game, atau geser bagian tengah roda. Gunakan panah untuk pindah satu game dan tombol acak untuk memilih game lain dalam kategori yang sama. Ketuk **Main** untuk melihat contoh dan memilih tingkat. Tombol **Daftar** menampilkan pilihan dalam bentuk daftar.

Di **Profil**, ketuk medali untuk melihat syarat atau menyematkan badge yang sudah diraih. Rekor dan pengaturan ada di tab masing-masing. Di **Toko**, ketuk item untuk mencobanya sebelum membeli dengan Gold.

| Permainan | Tujuan | Rekor per tingkat |
| --- | --- | --- |
| Math Quiz, Vocab | 10 soal dengan pembahasan | Jawaban benar terbanyak |
| Tebak Kata | 5 kata, 3 kesempatan per kata | Jawaban benar terbanyak |
| Sambung Kata | 10 sambungan unik. Mode Cepat memberi 20 detik per giliran | Waktu aktif tercepat |
| Labirin | Geser atau gunakan panah untuk mencapai bendera | Waktu aktif tercepat |
| Sudoku | Lengkapi 9 × 9 tanpa konflik. Cubit untuk zoom | Waktu aktif tercepat |
| Color Puzzle | Susun gradasi di antara empat sudut terkunci | Waktu aktif tercepat |
| Teka-teki Logika | 5 soal acak dari 10 per tingkat, satu petunjuk per soal | Jawaban benar terbanyak |
| Cari Perbedaan | 3 pasang adegan per tingkat, 9, 15 atau 21 temuan. Cubit dan geser kedua gambar bersama | Waktu aktif tercepat |
| Ingat Pola | Ulangi 5 pola pada papan 3 × 3 hingga 5 × 5. Tiga kesalahan dalam satu ronde mengakhiri sesi | Waktu aktif tercepat |

Untuk game baru, setiap 1 Gold disertai 2 XP. Teka-teki Logika memberi 5 Gold dasar, 2 per jawaban benar dan bonus tingkat 0/2/4. Cari Perbedaan memberi 15/20/25 Gold. Ingat Pola memberi 10/15/20 Gold. Angka mengikuti urutan Mudah, Sedang, Sulit. Gagal karena waktu atau kesempatan habis tidak menghasilkan hadiah.

## Sesi dan penyimpanan

- **Jeda** atau Back menghentikan waktu dan interaksi. Kehilangan fokus, mengunci layar dan berpindah aplikasi juga menjeda. Ketuk **Lanjutkan** untuk bermain lagi. Contoh Ingat Pola diulang dari awal jika terputus. Jawaban parsial tetap ada saat Giliranmu.
- **Simpan & keluar** menyimpan satu ronde per game. Tunggu hingga kembali ke Beranda. Jika penulisan gagal, coba lagi di layar jeda. Roda menandai game yang punya simpanan. Pilih ikonnya lalu ketuk **Lanjutkan**, atau gunakan tombol putar di **Daftar**.
- **Lanjutkan** dari Beranda mengonsumsi simpanan setelah transaksi berhasil. Untuk mempertahankan ronde setelah aplikasi ditutup lagi, pilih **Simpan & keluar** lagi.
- **Akhiri sesi** meminta konfirmasi lalu membuang ronde tanpa hadiah. Menutup task dari Recent Apps, force-stop dan kematian proses juga mengakhiri ronde sementara. Simpanan game lain tidak terpengaruh.
- **Pemulihan versi lama** menampilkan ronde lama yang valid secara terpisah. Pilih Simpan atau Buang per ronde. Satu ronde rusak dilewati tanpa mereset profil. Badge Penjelajah lama tetap dimiliki. Pemain baru perlu menyelesaikan 10 game.

Profil SQLite memakai tabel `player` dan `ledger` yang sama. Snapshot profil versi 2 membedakan `legacy` dan `active` yang hanya berisi simpanan manual. Ronde berjalan disimpan di memori dalam `Player._live`. Activity Android memakai mesin Flutter baru untuk setiap task baru. Tidak ada pemulihan rute bermain dari callback penutupan. Penulisan diserialkan, diperiksa terhadap snapshot sebelumnya, lalu diterapkan ke memori setelah transaksi berhasil. Hadiah dan pembelian memakai kunci ledger unik. Menghapus data aplikasi akan menghapus profil lokal.

## Build dan pengujian

Gunakan Flutter dengan Dart sesuai `pubspec.yaml` dan Android SDK. Jalankan dari root proyek.

```sh
flutter pub get
dart format lib test
flutter analyze --fatal-infos --fatal-warnings
flutter test --reporter expanded
flutter build apk --debug
```

APK uji berada di `build/app/outputs/flutter-apk/app-debug.apk`. Instal pembaruan dengan `adb install -r build/app/outputs/flutter-apk/app-debug.apk` bila tanda tangan cocok. Gunakan emulator terpisah untuk mencoba APK debug bila instalasi yang berisi progres ditandatangani dengan kunci lain.

### Regresi sesi

Pada versi awal, tes Sudoku dan Sambung Kata Cepat mencatat 7 detik aktif setelah 7 detik bermain dan 60 detik di latar belakang. Saat profil dimuat ulang, keduanya muncul kembali meski pemain tidak menyimpan. `begin`, aksi, jeda dan `dispose` menulis ronde ke snapshot. Setelah perbaikan, tes memeriksa bahwa daftar simpanan kosong. Mode Cepat tetap 13 detik saat dijeda lalu 12 detik setelah dilanjutkan selama satu detik.

Tes di `test/` mencakup siklus hidup, migrasi, kegagalan dan antrean tulis, transaksi hadiah, semua tingkat, isi bank soal, piksel adegan dan koordinat zoom, kedua fase pola, serta lebar 320, 360 dan 412 dp pada skala teks 1,6.

### Pemeriksaan Android

Gunakan emulator AOSP khusus pengujian dengan `sqlite3`, `uiautomator` dan APK debug terinstal. Mulai dari Beranda tanpa simpanan Math Quiz. Di PowerShell jalankan `.\tool\android_sessions.ps1 -Serial emulator-5582` dengan serial emulator yang sesuai. Skrip memulai Math Quiz, menyimpan melalui Back, menjalankan force-stop, melanjutkan, membuat ulang task dan membandingkan profil SQLite. Skrip tidak menghapus data aplikasi.

Untuk mengulang uji manual, simpan Sudoku lalu mainkan Cari Perbedaan. Simpan setelah tiga temuan dan lanjutkan. Sapu Logiq dari Recent Apps. Buka ulang dan pastikan hanya Sudoku yang tersedia. Ulangi secara terpisah dengan force-stop saat bermain Sambung Kata Cepat. Periksa Back melalui gestur tepi layar, pembatalan dialog, layar terkunci, keyboard dan kemampuan menggulir pada perangkat fisik. Pastikan satu kemenangan hanya mengubah saldo satu kali.

### Arsip tampilan sebelumnya di emulator Android 16

| Sebelum | Sesudah |
| --- | --- |
| [Beranda lama](docs/screens/sebelum.png) | [Beranda baru](docs/screens/sesudah.png) |
| [Sudoku lama](docs/screens/sudoku-sebelum.png) | [Konflik Sudoku](docs/screens/konflik.png) |
| [Ronde otomatis setelah force-stop](docs/screens/bug-sebelum.png) | [Pemulihan versi lama](docs/screens/pemulihan.png) |
| [Jeda setelah pindah aplikasi](docs/screens/timer-13.png) | [Satu detik setelah lanjut](docs/screens/timer-12.png) |

Lihat juga [Cari Perbedaan](docs/screens/perbedaan.png), [sesi dilanjutkan](docs/screens/lanjut.png), [jeda](docs/screens/jeda.png), [keyboard](docs/screens/keyboard.png), [setelah swipe](docs/screens/setelah-swipe.png) dan [setelah force-stop](docs/screens/setelah-force-stop.png).

### Hasil uji perangkat

Pada emulator AOSP Android 16 (API 36, x86_64) dalam mode pesawat, aplikasi versi lama diperbarui tanpa menghapus profil. Sudoku muncul di Pemulihan. Setelah dipilih Simpan, Sudoku tetap ada ketika task dibuang lewat Recent Apps saat memainkan ulang Cari Perbedaan dan setelah force-stop pada Tebak Kata serta Sambung Kata. Gestur Back dari tepi layar menjeda Sudoku. Pembuatan ulang task dengan `NEW_TASK | CLEAR_TASK` dalam PID yang sama kembali ke Beranda. Pada mode Cepat, waktu tetap 13 detik setelah lebih dari 60 detik di latar belakang dan menjadi 12 detik setelah satu detik bermain lagi.

Pada APK akhir, [contoh Ingat Pola](docs/screens/pola.png) dapat disimpan saat [jawaban masih sebagian](docs/screens/pola-simpan.png). Sesi [Teka-teki Logika](docs/screens/logika.png) menampilkan [pembahasan](docs/screens/bahas.png) dan [hasil 5/5](docs/screens/hasil.png). SQLite mencatat satu hadiah 30 XP dan 15 Gold. Pengujian penyelesaian semua tingkat dilakukan otomatis di Flutter. Perangkat fisik, TalkBack, suara dan getaran perangkat keras belum diverifikasi.

Ketika ruang disk host habis dalam pengujian, emulator melaporkan kegagalan sinkronisasi jurnal SQLite. Layar jeda tetap terbuka. Setelah tersedia ruang disk, **Coba lagi** berhasil menyimpan [Math Quiz bersama progres sebelumnya](docs/screens/retry.png).
