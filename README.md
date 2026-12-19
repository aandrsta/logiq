# Logiq

Arcade Flutter Android yang bisa dimainkan tanpa login atau koneksi. Math Quiz, Color Puzzle, Labirin, Sudoku, Tebak Kata, Vocab dan Sambung Kata berbagi profil, XP, Gold, badge dan koleksi kosmetik.

## Pengembangan

Gunakan Flutter dengan Dart yang memenuhi `pubspec.yaml` dan Android SDK. Jalankan `flutter pub get`, kemudian `flutter test`. Untuk membuka aplikasi pada perangkat yang terhubung, gunakan `flutter run`.

- `lib/games.dart` berisi aturan dan generator. `assets/content/` memuat 90 Sudoku, 150 petunjuk, 800 entri kosakata dan kamus Sambung Kata. Kosakata dan petunjuk disusun untuk Logiq. Pembagian JLPT N5–N1 merupakan perkiraan latihan. Kamus terbatas dan dapat menolak kata Indonesia yang valid.
- `lib/player.dart` menyimpan snapshot pemain dan ledger transaksi dalam SQLite. Satu sesi per game bisa dilanjutkan. Menghapus data aplikasi menghapus progres. Foto pilihan disalin dalam ukuran kecil ke profil lokal.
- `lib/art.dart`, `lib/main.dart` dan `lib/play.dart` menangani ilustrasi pixel, navigasi, toko, profil dan permainan.
- `test/logiq_test.dart` memeriksa konten, aturan, alur UI dan penyimpanan melalui writer tiruan. Periksa galeri, SQLite native, audio, getaran dan pemulihan setelah tutup paksa pada perangkat Android sebelum distribusi.

## Launcher rilis

Dari PowerShell di root proyek, jalankan `.\release.ps1` untuk menu interaktif. Perintah berikut memilih mode secara langsung.

| Perintah | Efek |
| --- | --- |
| `.\release.ps1 -Action test` | Hanya menjalankan tes Flutter |
| `.\release.ps1 -Action ci` | Memeriksa kode dan tes, lalu menawarkan commit berkas staged dan push ke origin |
| `.\release.ps1 -Action apk` | Membuat APK ARM64 lokal di `build/app/outputs/flutter-apk/app-release.apk` tanpa push |
| `.\release.ps1 -Action release -Bump current` | Mengirim versi pertama dari pubspec beserta tag, misalnya `v1.0.0`, untuk publikasi GitHub Releases |
| `.\release.ps1 -Action release -Bump patch` | Menaikkan versi patch dan nomor build, membuat commit dan tag, lalu mengirim keduanya. Pilihan lain adalah `minor` dan `major` |
| `.\release.ps1 -Action patch -ReleaseVersion latest` | Patch Shorebird menggunakan GitHub CLI atau tambahkan `-LocalPatch` untuk CLI lokal |

Semua mode selain tes menjalankan analisis dan tes terlebih dahulu. Mode push memerlukan repositori Git dengan branch aktif dan remote `origin`. Tinjau dan stage hanya file yang ingin dikirim. Skrip berhenti jika masih ada perubahan di luar commit. Saat push gagal, periksa commit dan tag lokal sebelum mencoba lagi.

### Signing Android

Gunakan keystore rilis milik Logiq dan simpan cadangannya secara aman. Untuk build lokal, buat `android/key.properties` yang diabaikan Git. Gunakan path absolut dengan garis miring biasa, atau path relatif terhadap folder `android`.

~~~properties
storeFile=C:/lokasi-privat/logiq.jks
storePassword=GANTI_DENGAN_SANDI_STORE
keyAlias=GANTI_DENGAN_ALIAS
keyPassword=GANTI_DENGAN_SANDI_KEY
~~~

Untuk GitHub Actions, siapkan repository secrets `KEYSTORE_BASE64` (isi biner keystore yang dikodekan Base64), `KEYSTORE_STORE_PASSWORD`, `KEYSTORE_KEY_ALIAS` dan `KEYSTORE_KEY_PASSWORD`. Jangan commit keystore atau kredensial. Gunakan kunci yang sama untuk semua pembaruan.

Workflow `.github/workflows/base-release.yml` memverifikasi tag dan versi, menjalankan CI, membangun APK ARM64 bertanda tangan, lalu menerbitkan aset GitHub Release. Workflow `ci.yml` juga berjalan pada push branch dan pull request.

### Shorebird opsional

Secara bawaan rilis memakai Flutter biasa. Untuk mengaktifkan OTA, inisialisasi proyek Shorebird khusus Logiq lewat CLI, sertakan konfigurasi `shorebird.yaml` beserta registrasinya sebagai aset, dan atur secret `SHOREBIRD_TOKEN`. Terbitkan base release Shorebird sebelum mengirim patch. Untuk mode remote, workflow `ota_patch.yml` harus sudah ada di branch default dan GitHub CLI harus terautentikasi. Untuk perubahan aset, plugin atau kode native, buat base release baru.

Alur launcher diadaptasi dari [Daeri](https://github.com/aandrsta/daeri/blob/main/release.ps1).
