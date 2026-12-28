# Logiq

Arcade Flutter untuk Android dengan satu profil lokal. Semua permainan, ilustrasi vektor, kamus, soal dan progres tersedia sejak pertama dibuka dalam mode pesawat. Tidak memerlukan akun.

## LOGIQ ANALOG

Beranda memadukan layar LCD hijau muda, bodi gading dan tombol berprofil timbul. Seluruh ikon dan sampul permainan digambar manual sebagai geometri vektor di [game_art.dart](lib/game_art.dart). Tidak ada sampul dari generator gambar. Space Grotesk, IBM Plex Sans, IBM Plex Mono dan subset Noto Sans JP dibundel bersama lisensi masing-masing di `assets/fonts/`. Bila menambah kosakata Jepang, periksa cakupan karakter subset sebelum merilis.

Jalankan `flutter test --no-pub test/preview.dart` setelah mengambil dependensi untuk merender 19 pratinjau lokal di `docs/screens/analog-*.png`. Pratinjau memakai widget Flutter pada 390 × 844 dp dengan profil uji dan mencakup 12 permainan, Beranda, Daftar, pilihan tingkat, hasil, Toko, dan dua tampilan Profil.

## Bermain

Geser rel Beranda atau gunakan panah untuk memilih permainan. **Acak** memilih permainan lain dalam kategori yang sama. **Daftar** membuka pilihan dengan nama dan deskripsi. Ketuk **Main** untuk melihat contoh dan memilih tingkat. Saat ada sesi tersimpan, **Lanjutkan** membuka sesi tersebut dan **Pilih tingkat lain** membuka pilihan tingkat.

Di **Profil**, ketuk medali untuk melihat syarat atau menyematkan maksimal tiga badge. Buka tab **Rekor** untuk melihat catatan per tingkat atau **Pengaturan** untuk mengubah suara, getaran dan animasi. Di **Toko**, ketuk item untuk melihatnya di avatar. Konfirmasi pembelian dengan Gold, lalu pilih **Pasang** dari Katalog atau Lemari.

| Permainan | Tujuan | Rekor per tingkat |
| --- | --- | --- |
| Math Quiz, Vocab | 10 soal dengan pembahasan | Jawaban benar terbanyak |
| Tebak Kata | 5 kata, 3 kesempatan per kata | Jawaban benar terbanyak |
| Sambung Kata | 10 sambungan unik. Mode Cepat memberi 20 detik per giliran | Waktu aktif tercepat |
| Labirin | Geser atau gunakan panah untuk mencapai bendera | Waktu aktif tercepat |
| Sudoku | Lengkapi 9 × 9 tanpa konflik. Cubit untuk zoom | Waktu aktif tercepat |
| Lampu Logika | Padamkan semua lampu dengan membalik ubin dan tetangga langsung | Langkah tersedikit, lalu waktu aktif tercepat |
| Susun Kata | Isi teka-teki silang dengan huruf yang tersedia | Waktu aktif tercepat |
| Jalur Sinyal | Putar ubin hingga semua penerima terhubung ke sumber | Waktu aktif tercepat |
| Teka-teki Logika | 5 soal acak dari 10 per tingkat, satu petunjuk per soal | Jawaban benar terbanyak |
| Cari Perbedaan | 3 pasang adegan per tingkat, 9, 15 atau 21 temuan. Cubit dan geser kedua gambar bersama | Waktu aktif tercepat |
| Ingat Pola | Ulangi 5 pola pada papan 3 × 3 hingga 5 × 5. Tiga kesalahan dalam satu ronde mengakhiri sesi | Waktu aktif tercepat |

Color Puzzle hanya tersedia untuk melanjutkan atau mengelola simpanan lama. Katalog aktif berisi 12 permainan.

Setiap 1 Gold disertai 2 XP. Teka-teki Logika memberi 5 Gold dasar, 2 per jawaban benar dan bonus tingkat 0/2/4. Cari Perbedaan memberi 15/20/25 Gold. Ingat Pola memberi 10/15/20 Gold. Angka mengikuti urutan Mudah, Sedang, Sulit. Gagal karena waktu atau kesempatan habis tidak menghasilkan hadiah.

## Sesi dan penyimpanan

- **Jeda** atau Back menghentikan waktu dan interaksi. Kehilangan fokus, mengunci layar dan berpindah aplikasi juga menjeda. Ketuk **Lanjutkan** untuk bermain lagi. Contoh Ingat Pola diulang dari awal jika terputus. Jawaban parsial tetap ada saat Giliranmu.
- **Simpan & keluar** menyimpan satu ronde per game. Tunggu hingga kembali ke Beranda. Jika penulisan gagal, coba lagi di layar jeda. Penanda di LCD menunjukkan permainan yang punya simpanan. Tombol **Lanjutkan** juga tersedia di **Daftar**.
- **Lanjutkan** dari Beranda mengonsumsi simpanan setelah transaksi berhasil. Untuk mempertahankan ronde setelah aplikasi ditutup lagi, pilih **Simpan & keluar** lagi.
- **Akhiri sesi** meminta konfirmasi lalu membuang ronde tanpa hadiah. Menutup task dari Recent Apps, force-stop dan kematian proses juga mengakhiri ronde sementara. Simpanan game lain tidak terpengaruh.
- **Pemulihan versi lama** menampilkan ronde lama yang valid secara terpisah. Pilih Simpan atau Buang per ronde. Satu ronde rusak dilewati tanpa mereset profil. Badge Penjelajah lama tetap dimiliki. Pemain baru perlu menyelesaikan 12 game dalam katalog.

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

Tes di `test/` mencakup siklus hidup, migrasi, kegagalan dan antrean tulis, transaksi hadiah, semua tingkat, isi bank soal, piksel adegan dan koordinat zoom, kedua fase pola, pembelian ulang setelah penulisan gagal, serta lebar 320, 360, 390 dan 412 dp pada skala teks 1,0 dan 1,6. Tes tampilan juga mencakup layar pendek dan lanskap 640 × 320 dp.

### Pemeriksaan Android

Gunakan emulator AOSP khusus pengujian dengan `sqlite3`, `uiautomator` dan APK debug terinstal. Mulai dari Beranda tanpa simpanan Math Quiz. Di PowerShell jalankan `.\tool\android_sessions.ps1 -Serial emulator-5582` dengan serial emulator yang sesuai. Skrip memulai Math Quiz, menyimpan melalui Back, menjalankan force-stop, melanjutkan, membuat ulang task dan membandingkan profil SQLite. Skrip tidak menghapus data aplikasi.

Untuk mengulang uji manual, simpan Sudoku lalu mainkan Cari Perbedaan. Simpan setelah tiga temuan dan lanjutkan. Sapu Logiq dari Recent Apps. Buka ulang dan pastikan hanya Sudoku yang tersedia. Ulangi secara terpisah dengan force-stop saat bermain Sambung Kata Cepat. Periksa Back melalui gestur tepi layar, pembatalan dialog, layar terkunci, keyboard dan kemampuan menggulir pada perangkat fisik. Pastikan satu kemenangan hanya mengubah saldo satu kali.

### Hasil uji LOGIQ ANALOG 2.2.0

Analisis Flutter dengan peringatan dan info fatal, 69 tes otomatis, render 19 layar, dan build APK debug berhasil. APK debug berukuran 160.319.350 byte. Keempat font dan lisensinya berukuran total 1.646.419 byte. Pemeriksaan tabel karakter font mencakup seluruh 711 karakter non-ASCII unik di berkas Dart dalam `lib/` dan bank Vocab saat pengujian.

Pada emulator AOSP Android 16 x86_64 dalam mode pesawat, pembaruan dari APK 2.1.0 ke 2.2.0 mempertahankan isi snapshot SQLite secara identik. Lampu Logika dapat dilanjutkan dengan satu langkah dan empat lampu menyala. Uji sesi Math Quiz juga mencakup simpan, force-stop, lanjutkan dan pembuatan ulang task dalam proses yang sama.

Pemeriksaan label kontrol menggunakan UI Automator. Pengujian TalkBack langsung, suara, getaran dan pengukuran frame serta memori dalam mode profile pada perangkat fisik masih diperlukan.

### Riwayat pengujian sebelum LOGIQ ANALOG

Pada emulator AOSP Android 16 (API 36, x86_64) dalam mode pesawat, aplikasi versi lama diperbarui tanpa menghapus profil. Sudoku muncul di Pemulihan. Setelah dipilih Simpan, Sudoku tetap ada ketika task dibuang lewat Recent Apps saat memainkan ulang Cari Perbedaan dan setelah force-stop pada Tebak Kata serta Sambung Kata. Gestur Back dari tepi layar menjeda Sudoku. Pembuatan ulang task dengan `NEW_TASK | CLEAR_TASK` dalam PID yang sama kembali ke Beranda. Pada mode Cepat, waktu tetap 13 detik setelah lebih dari 60 detik di latar belakang dan menjadi 12 detik setelah satu detik bermain lagi.

Pada APK sebelumnya, contoh Ingat Pola dapat disimpan saat jawaban masih sebagian. Sesi Teka-teki Logika menampilkan pembahasan dan hasil 5/5. SQLite mencatat satu hadiah 30 XP dan 15 Gold. Pengujian penyelesaian semua tingkat dilakukan otomatis di Flutter. Perangkat fisik, TalkBack, suara dan getaran perangkat keras belum diverifikasi.

Ketika ruang disk host habis dalam pengujian, emulator melaporkan kegagalan sinkronisasi jurnal SQLite. Layar jeda tetap terbuka. Setelah tersedia ruang disk, **Coba lagi** berhasil menyimpan Math Quiz bersama progres sebelumnya.
