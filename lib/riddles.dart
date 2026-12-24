import 'dart:math';

// Pertanyaan | jawaban | tiga pengecoh | petunjuk | langkah penalaran
const riddles = [
  [
    'Di lintasan awan, Ria finis lebih awal dari Bimo. Bimo lebih awal dari Tio. Siapa finis kedua dari ketiganya?|Bimo|Tio|Ria|Seri|Mulai dari yang paling cepat.|Urutannya Ria, Bimo, Tio. Bimo berada di tengah.',
    'Kunci ada di satu dari empat laci bernomor 1–4. Nomornya genap dan lebih kecil dari 4. Laci mana?|2|1|3|4|Cari dua nomor genap.|Hanya 2 dan 4 yang genap. Batas kurang dari 4 menyisakan 2.',
    'Robot menghadap utara lalu berputar seperempat putaran ke kanan. Ke mana ia menghadap?|Timur|Barat|Selatan|Utara|Bayangkan utara di atas peta.|Kanan dari arah utara adalah timur.',
    'Lampu toko berganti merah, biru, hijau, lalu mengulang dari merah. Apa warna kelima?|Biru|Hijau|Merah|Kuning|Warna keempat sama dengan pertama.|Setelah tiga warna, urutan kembali ke merah lalu biru.',
    'Empat kursi berderet. Dina di ujung kiri. Budi tepat di kanan Dina. Di kursi nomor berapa Budi dari kiri?|2|1|3|4|Nomori kursi dari ujung Dina.|Dina di kursi 1. Satu tempat ke kanan adalah kursi 2.',
    'Semua pengantar di Pulau Nila memakai sepatu bot. Nara pengantar di sana. Apa yang pasti ia pakai?|Sepatu bot|Syal|Baret|Kacamata|Cari ciri yang berlaku bagi semua pengantar.|Nara termasuk kelompok pengantar. Aturan sepatu bot berlaku untuknya.',
    'Jam buka menara dua jam setelah pukul 07.00. Kapan menara buka?|09.00|05.00|08.00|10.00|Maju dua jam.|Dari 07.00 ke 08.00 satu jam, lalu ke 09.00 dua jam.',
    'Koin lebih ringan dari batu. Batu lebih ringan dari buku. Mana yang paling berat di antara ketiganya?|Buku|Koin|Batu|Semua sama|Urutkan dari yang ringan.|Koin, batu, lalu buku. Buku lebih berat dari dua benda lain.',
    'Hari ini Rabu. Festival berlangsung lusa. Hari apa festival itu?|Jumat|Selasa|Kamis|Sabtu|Lusa berarti dua hari lagi.|Satu hari setelah Rabu adalah Kamis. Satu hari lagi Jumat.',
    'Lina punya satu apel, satu pir dan satu jeruk. Apel dimakan, pir diberikan. Buah apa yang tersisa?|Jeruk|Apel|Pir|Tidak ada|Coret dua buah yang keluar.|Apel dan pir sudah keluar dari persediaan. Tinggal jeruk.',
  ],
  [
    'Bus A tiba setiap 6 menit dan B setiap 8 menit. Keduanya tiba pukul 08.00. Kapan pertama kali keduanya tiba bersama lagi?|08.24|08.12|08.14|08.48|Bandingkan kelipatan 6 dan 8.|A tiba pada menit 6, 12, 18, 24. B pada 8, 16, 24. Pertemuan pertama pada menit 24.',
    'Empat kotak A–D berjajar. C paling kanan, A tepat di kiri B, D di kiri A. Apa urutannya dari kiri?|DABC|ABDC|DBAC|CABD|Anggap AB sebagai satu pasangan.|D harus mendahului AB dan C harus terakhir. Hasilnya D, A, B, C.',
    'Satu dari empat peti berisi peta. Tepat satu ucapan benar. Nia berkata “di A”, Ari “bukan di A”, Sita “di B”, Uli “di C”. Peti mana yang pasti kosong?|B dan C|A dan D|A dan B|C dan D|Dua ucapan pertama berlawanan.|Salah satu ucapan tentang A pasti benar. Dua ucapan lain pasti salah sehingga B dan C kosong.',
    'Semua kapal berlayar jika lonceng berbunyi. Kapal K masih bersandar dan belum berlayar. Apa yang pasti tentang tanda keberangkatan hari ini?|Lonceng belum berbunyi|Semua berlayar|Lonceng sudah berbunyi|K sudah berlayar|Uji akibat jika lonceng sudah berbunyi.|Kalau sudah berbunyi, K juga berlayar. Karena K belum berlayar, tandanya belum berbunyi.',
    'Nomor tiket dua digit. Jumlah digit 9, angka puluhan dua kali angka satuan. Berapa nomornya?|63|36|45|72|Bagi jumlah menjadi tiga bagian sama.|Satuan satu bagian, puluhan dua bagian. Satu bagian 3, sehingga puluhan 6.',
    'Di rak ada kaus kaki dari tiga warna, masing-masing empat buah. Dalam gelap, berapa paling sedikit yang harus diambil agar pasti ada dua berwarna sama?|4|2|3|7|Bayangkan setiap pengambilan awal berbeda warna.|Tiga pertama bisa berbeda semua. Yang keempat pasti mengulang warna.',
    'Jam dinding maju 5 menit setiap jam nyata. Pukul 12.00 jam itu tepat. Apa yang ditunjukkannya saat waktu nyata 15.00?|15.15|14.45|15.05|15.30|Hitung selisih setelah tiga jam.|Tiga jam membuat jam dinding maju 15 menit. Tambahkan ke 15.00.',
    'Enam peserta saling berjabat tangan tepat sekali per pasangan. Berapa jabat tangan terjadi?|15|30|12|21|Jangan hitung pasangan yang sama dua kali.|Peserta pertama punya 5 pasangan, berikutnya 4 yang baru, lalu 3, 2 dan 1. Total 15.',
    'Tiga robot, masing-masing dengan laju tetap yang sama, membuat tiga lampu dalam enam menit. Berapa menit enam robot membuat enam lampu bersamaan?|6|3|9|12|Berapa waktu satu robot membuat satu lampu?|Setiap robot membuat satu lampu dalam enam menit. Enam robot bekerja serentak selama enam menit.',
    'Sari ada di urutan ke-7 dari depan dan ke-5 dari belakang. Berapa orang di barisan termasuk Sari?|11|10|12|13|Sari terhitung dari kedua sisi.|Ada 6 orang di depan, 4 di belakang dan Sari sendiri. Total 11.',
  ],
  [
    'A, B, C masing-masing selalu jujur atau selalu bohong. A bilang “B bohong”, B bilang “C bohong”, C bilang “A dan B berbeda jenis”. Siapa yang jujur?|A dan C|B saja|A saja|B dan C|A dan B pasti berbeda jenis.|A menyangkal B, jadi ucapan C benar. B berbohong tentang C. Maka A jujur.',
    'Tiga keranjang berlabel apel, pir, campur. Isinya masing-masing satu jenis label itu, semua label salah. Satu buah dari keranjang berlabel campur ternyata pir. Apa isi keranjang berlabel apel?|Campur|Apel saja|Pir saja|Tidak dapat ditentukan|Keranjang berlabel campur pasti berisi satu jenis.|Label campur berisi pir saja. Label apel tidak boleh apel dan pir sudah terpakai, jadi isinya campur.',
    'Empat penjaga menyeberangi jembatan dengan satu obor. Waktu mereka 1, 2, 5, 10 menit. Maksimal dua sekali jalan, mengikuti yang lambat. Obor wajib dibawa. Berapa waktu minimum semua sampai?|17 menit|15 menit|19 menit|21 menit|Gunakan dua tercepat sebagai pengantar.|1 dan 2 pergi, 1 kembali, 5 dan 10 pergi, 2 kembali, 1 dan 2 pergi. Total 2 + 1 + 10 + 2 + 2 = 17. Mengantar dua terlambat terpisah butuh minimal 19.',
    'Sebuah bilangan antara 20 dan 40 bersisa 2 saat dibagi 5 dan bersisa 1 saat dibagi 3. Apa semua kemungkinan nilainya?|22 atau 37|27 saja|32 saja|27 atau 32|Periksa 22, 27, 32, 37.|Dari kandidat bersisa 2 ketika dibagi 5, hanya 22 dan 37 bersisa 1 ketika dibagi 3. Keduanya mungkin.',
    'Di kelas 30 orang, 18 suka labirin, 16 suka Sudoku dan 4 tidak suka keduanya sama sekali. Berapa yang suka kedua game?|8|4|12|10|Hitung yang menyukai sedikitnya satu game.|Ada 26 penyuka game. Jumlah 18 + 16 menghitung penyuka keduanya dua kali. Kelebihannya 8.',
    'Kode tiga digit berbeda memakai 1–5. Digit tengah dua kali digit pertama. Digit terakhir sama dengan jumlah dua digit sebelumnya. Berapa kodenya?|123|246|132|234|Uji angka pertama 1 dan 2.|Jika awalnya 2, akhirnya 6 di luar rentang. Angka awal lebih besar juga gagal. Awal 1 memberi 2 dan 3.',
    'Lima lampu bernomor 1–5 awalnya mati. Untuk setiap k dari 1 sampai 5, balik keadaan semua lampu yang nomornya kelipatan k. Mana yang menyala di akhir?|1 dan 4|2 dan 3|1, 3 dan 5|Semua|Hitung banyak pembagi setiap nomor.|Lampu 1 berubah sekali dan 4 tiga kali. Nomor 2, 3 dan 5 berubah dua kali sehingga kembali mati.',
    'Tiga tahun lalu umur Ika empat kali umur Umi. Tiga tahun lagi umur Ika dua kali umur Umi. Berapa umur Umi sekarang?|6 tahun|3 tahun|9 tahun|12 tahun|Selisih dua waktu itu enam tahun.|Jika dulu Umi x, maka 4x + 6 = 2(x + 6). Jadi x = 3. Sekarang Umi 6 tahun.',
    'Di antara 9 kristal, tepat satu lebih berat. Berapa penimbangan minimum dengan neraca dua sisi tanpa anak timbangan agar pasti menemukannya?|2|1|3|4|Setiap penimbangan punya tiga kemungkinan hasil.|Timbang 3 lawan 3. Kelompok lebih berat atau kelompok sisa saat seimbang memuat target. Timbang 1 lawan 1 di kelompok itu. Satu penimbangan saja hanya membedakan tiga hasil.',
    'Empat proyek P, Q, R, S dikerjakan satu per hari. P sebelum R, Q setelah R, S sebelum Q. Ada berapa urutan sah?|3|2|4|6|Tetapkan urutan P, R, Q lalu sisipkan S.|S bisa sebelum P, di antara P dan R, atau di antara R dan Q. Tidak boleh setelah Q.',
  ],
];

List<Map<String, dynamic>> logicQuiz(int level, Random random) {
  final pool = [...riddles[level]]..shuffle(random);
  return [for (final row in pool.take(5)) parseRiddle(row, random)];
}

Map<String, dynamic> parseRiddle(String row, Random random) {
  final fields = row.split('|');
  return {
    'q': fields[0],
    'a': fields[1],
    'options': fields.sublist(1, 5)..shuffle(random),
    'hint': fields[5],
    'example': fields[6],
  };
}
