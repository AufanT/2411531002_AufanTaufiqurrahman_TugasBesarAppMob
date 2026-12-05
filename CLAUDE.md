# CLAUDE.md — Proyek Akhir Aplikasi Mobile (Tontonin)

> Sesuaikan nama aplikasi/proyek di bawah jika berbeda dari yang sudah dibuat.

## Konteks
- Tugas Proyek Akhir individu, pengganti UAS Aplikasi Mobile (DIF61144) dan Ujian Praktikum (DIF61145), Informatika Universitas Andalas. Dosen: Arifan Rahman, M.Kom. (GitHub: arifanr).
- Pemilik: Aufan Taufiqurrahman (Zicstor), NIM 2411532011.
- Aplikasi: **Tontonin** — katalog dan watchlist film, series, dan anime.
- Nama proyek: `tontonin_2011` · applicationId: `dev.appmob.zicstor.tontonin_2011` · label di HP (`android:label`): `Tontonin 2011`.
- Penilaian lewat ujian lisan ±15 menit: demo, penelusuran kode, live change, tanya jawab. **Semua kode harus bisa dijelaskan oleh pemilik.**

## Sumber data
- **TMDB API** (REST, GET, JSON), base URL `https://api.themoviedb.org/3`.
- API key dikirim lewat `--dart-define=TMDB_API_KEY=...`, dibaca dengan `String.fromEnvironment('TMDB_API_KEY')`. **Jangan pernah menulis key di kode atau meng-commit-nya.**
- Kategori:
  - Film: `/discover/movie` atau `/movie/popular`
  - Series: `/discover/tv` + `without_genres=16`
  - Anime: `/discover/tv` + `with_genres=16&with_original_language=ja` (verifikasi ID genre via `/genre/tv/list`)
- Gambar poster dari `poster_path` (base `https://image.tmdb.org/t/p/w500`); `poster_path` bisa null.
- Cantumkan atribusi TMDB di halaman pengaturan/tentang.

## Fitur wajib (semua harus terpenuhi)
- **W1** Min. 4 halaman: login, daftar, detail, pengaturan/profil. Data antarhalaman lewat constructor atau argumen route.
- **W2** `ListView.builder`/`GridView.builder`; `Image.network` dengan `loadingBuilder` + `errorBuilder`; min. 1 aset lokal (logo) + 1 font kustom.
- **W3** Min. 1 `ChangeNotifier` (Provider) dipakai di ≥2 halaman (mis. watchlist/filter). `context.watch` untuk tampilan, `context.read` untuk aksi.
- **W4** Model dengan `fromJson`; HTTP di `services/` (terpisah dari widget); cek `statusCode`; ada `timeout`. Tangani 4 keadaan: loading, data, kosong, error + tombol coba lagi.
- **W5** Min. 1 pengaturan di `shared_preferences`; data pengguna (watchlist) di `sqflite` dengan tambah, tampil, hapus; tetap ada setelah aplikasi ditutup.
- **W6** Min. 1 `Hero` antarhalaman (poster list → detail) + 1 animasi lain + 1 gesture selain tap (swipe-to-delete / long press / pull-to-refresh).
- **W7** Firebase Auth email/password: registrasi, login, logout; pesan error dalam bahasa Indonesia yang mudah dimengerti; halaman utama hanya setelah login (pakai `authStateChanges`).
- **W8** Min. 3 test lulus (≥1 unit test, ≥1 widget test), pakai fake/mock, bukan jaringan asli. `flutter analyze` tanpa error.
- **W9** APK release ditandatangani keystore sendiri; nama + ikon sendiri; izin INTERNET di `android/app/src/main/AndroidManifest.xml`.
- **W10** Identitas proyek sesuai format di atas.

Bonus (opsional, hanya jika semua wajib jalan): search dengan debounce, paginasi/infinite scroll, cache offline di SQLite, Firestore, layout responsif (LayoutBuilder), integration test.

## Skenario demo ujian (aplikasi harus lolos ini)
login → daftar dari API → detail (Hero) → simpan ke watchlist → tutup & buka lagi (data tetap ada) → matikan internet (error state + coba lagi) → logout.

## Struktur folder
```
lib/
  main.dart        ← MultiProvider, tema
  models/          ← kelas data + fromJson
  services/        ← HTTP (TMDB), Firebase Auth, database
  providers/       ← ChangeNotifier
  pages/           ← satu file per halaman
  widgets/         ← widget yang dipakai ulang
test/              ← unit test dan widget test
```

## Aturan kerja untuk Claude
- **Jangan commit atau push.** Siapkan perubahan saja; pemilik yang commit dan push sendiri. Jangan pernah menambahkan baris co-author/atribusi Claude di pesan commit. Boleh menyarankan pesan commit yang deskriptif.
- Riwayat commit dinilai: min. 15 commit dalam min. 3 minggu berbeda. Kerjakan per fitur kecil supaya bisa di-commit bertahap.
- Jangan commit `*.jks`, `key.properties`, API key. Pastikan semuanya ada di `.gitignore`.
- Gunakan Flutter stable + Dart 3, kode sederhana dan mudah dijelaskan. Hindari pola atau paket yang tidak dipelajari di kelas (state management selain Provider, codegen, dll.) kecuali diminta.
- Setelah membuat/mengubah kode, jelaskan alurnya singkat dalam bahasa Indonesia (istilah teknis tetap dipakai) supaya pemilik siap ditanya saat ujian lisan.
- Setiap bantuan yang signifikan, catat di `AI_USAGE.md` (tanggal, untuk apa, file yang terlibat) untuk bagian "Penggunaan AI" di laporan.
