# Tontonin 2011

Katalog dan watchlist film, series, dan anime untuk Android, dibuat dengan Flutter. Data tontonan diambil dari TMDB, login memakai Firebase Authentication, dan watchlist disimpan di perangkat.

Proyek Akhir mata kuliah Aplikasi Mobile (DIF61144) dan praktikumnya (DIF61145), Informatika Universitas Andalas.

## Identitas

| | |
|---|---|
| Pemilik | Aufan Taufiqurrahman |
| NIM | 2411532011 |
| Nama aplikasi | Tontonin 2011 |
| Nama proyek | `tontonin_2011` |
| applicationId | `dev.appmob.zicstor.tontonin_2011` |

## Fitur

**Akun**
- Daftar, masuk, dan keluar dengan email dan password (Firebase Auth).
- Validasi form (email harus memuat `@`, password minimal 6 karakter) dan pesan error dalam bahasa Indonesia.
- Beranda hanya bisa dibuka setelah login.

**Beranda**
- Carousel 5 film unggulan (backdrop, judul, tahun, rating, tombol Lihat detail dan Watchlist) yang berganti tiap 5 detik dan bisa digeser, lalu tiga baris horizontal: Film Populer, Series Populer (non-animasi), dan Anime Populer (animasi berbahasa Jepang). Tiap baris menampilkan halaman pertama hasil TMDB.
- **Semua ›** membuka satu kategori dalam grid penuh.
- Indikator loading, placeholder jika poster tidak ada atau gagal dimuat, dan pull-to-refresh.
- Tekan lama poster (di Beranda, halaman Semua, Cari, dan Koleksi) untuk menu Watchlist, Favorit, dan Lihat detail. Poster yang ada di watchlist diberi lencana bookmark (kecuali di Koleksi).
- Tampilan khusus saat memuat, data kosong, dan error (dengan tombol **Coba lagi**). Tiap baris berdiri sendiri, jadi satu yang gagal tidak mengganggu yang lain. Tiap permintaan ke TMDB punya timeout 10 detik.

**Cari**
- Mencari film dan series (termasuk anime) berdasarkan judul; request dikirim 500 ms setelah berhenti mengetik. Yang ditampilkan halaman pertama hasil TMDB, tanpa konten dewasa.
- Hasil berupa grid poster: tap untuk detail, tekan lama untuk menu.
- Tampilan khusus saat belum mengetik, memuat, tidak ada hasil, dan error (dengan tombol **Coba lagi**).

**Detail**
- Backdrop dengan poster menumpuk, judul, tahun, kotak info (rating, rilis, tipe), dan sinopsis.
- Animasi Hero pada poster dari Beranda, halaman Semua, dan hasil Cari ke detail.
- Tombol Watchlist dan Favorit untuk menyimpan atau menghapus.

**Koleksi**
- Dua tab, Watchlist dan Favorit, masing-masing dengan jumlah item.
- Tiap baris berisi poster, judul, tipe dan tahun, serta rating.
- Disimpan di SQLite, jadi tetap ada setelah aplikasi ditutup.
- Tap item untuk membuka detail, geser ke kiri untuk menghapus.
- Berlaku per perangkat, tidak dipisah per akun.

**Tema**
- Tombol bulan/matahari di kanan atas Beranda mengganti mode gelap/terang dengan animasi ikon. Pilihan disimpan di `shared_preferences` (bawaan: gelap).

**Profil**
- Huruf awal email, email, tanggal akun dibuat, dan terakhir login.
- Identitas pemilik, atribusi TMDB, dan tombol keluar.

## Cara menjalankan

Yang dibutuhkan: Flutter stable (Dart 3.13.2 atau lebih baru), emulator atau HP Android, dan koneksi internet. Konfigurasi Firebase di repositori ini hanya untuk Android.

### 1. Ambil API key TMDB

1. Buat akun di [themoviedb.org](https://www.themoviedb.org/) dan verifikasi email.
2. Buka **Settings → API**, lalu ajukan API key tipe *Developer*.
3. Salin nilai **API Key** (v3). Jangan memakai *API Read Access Token*, karena aplikasi ini tidak mendukungnya.

Jangan menulis key di kode dan jangan meng-commit-nya.

### 2. Jalankan

```sh
flutter pub get
flutter run --dart-define=TMDB_API_KEY=<key>
```

Ganti `<key>` dengan API key milik sendiri. Jika muncul pesan "API key TMDB tidak valid atau belum diisi.", periksa nilai `--dart-define`.

### Test dan analisis

```sh
flutter test
flutter analyze
```

Test memakai data palsu, jadi tidak butuh API key, jaringan, atau Firebase asli.

### Build APK release

APK release ditandatangani dengan keystore sendiri. Buat `android/key.properties` (tidak di-commit) berisi:

```properties
storeFile=<path ke file keystore .jks>
storePassword=<password keystore>
keyAlias=<alias key>
keyPassword=<password key>
```

`storeFile` yang berupa path relatif dihitung dari folder `android/app/`. Tanpa file ini, build release gagal. Lalu jalankan:

```sh
flutter build apk --release --dart-define=TMDB_API_KEY=<key>
```

Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk`.

## Struktur folder

```
lib/
  main.dart     titik masuk: Firebase, Provider, tema, gerbang login
  theme.dart    warna mode gelap
  firebase_options.dart   konfigurasi Firebase
  models/       kelas data Media dan fromJson
  services/     HTTP TMDB, Firebase Auth, database SQLite
  providers/    ChangeNotifier (setelan, watchlist, dan favorit)
  pages/        satu file per halaman
  widgets/      widget yang dipakai ulang (form login, poster, grid)
assets/         logo, ikon, dan font
test/           unit test dan widget test
```

## Paket yang dipakai

| Paket | Kegunaan |
|---|---|
| `http` | Memanggil TMDB API |
| `provider` | State management dengan `ChangeNotifier` |
| `firebase_core`, `firebase_auth` | Autentikasi email/password |
| `sqflite`, `path` | Database watchlist dan favorit |
| `shared_preferences` | Menyimpan setelan mode gelap |
| `flutter_lints` (dev) | Aturan analisis kode |
| `flutter_launcher_icons` (dev) | Membuat ikon aplikasi |

Font: [Poppins](https://fonts.google.com/specimen/Poppins), lisensi SIL Open Font License (`assets/fonts/OFL.txt`).

## Atribusi TMDB

<img src="assets/images/tmdb-logo.png" alt="Logo TMDB" width="160">

Data dan poster berasal dari [TMDB](https://www.themoviedb.org/).

> This product uses the TMDB API but is not endorsed or certified by TMDB.
