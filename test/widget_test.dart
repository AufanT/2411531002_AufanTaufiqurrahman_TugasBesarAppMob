import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tontonin_2011/main.dart';
import 'package:tontonin_2011/models/media.dart';
import 'package:tontonin_2011/pages/detail_page.dart';
import 'package:tontonin_2011/pages/home_page.dart';
import 'package:tontonin_2011/pages/login_page.dart';
import 'package:tontonin_2011/providers/watchlist_provider.dart';
import 'package:tontonin_2011/services/tmdb_service.dart';
import 'package:tontonin_2011/widgets/poster.dart';

import 'fakes.dart';

// Service palsu: tanpa jaringan. Panggilan pertama gagal, berikutnya berhasil.
class FakeTmdbService extends TmdbService {
  int panggilan = 0;

  FakeTmdbService() : super(apiKey: 'key-palsu');

  @override
  Future<List<Media>> getMovies() => _jawab();

  @override
  Future<List<Media>> getSeries() => _jawab();

  @override
  Future<List<Media>> getAnime() => _jawab();

  Future<List<Media>> _jawab() async {
    panggilan++;
    if (panggilan == 1) throw const TmdbException('Tidak bisa terhubung.');
    return const [
      Media(
        id: 1,
        type: 'movie',
        title: 'Film Palsu',
        posterPath: null, // placeholder, jadi tidak ada gambar dari jaringan
        overview: '',
        voteAverage: 0,
        releaseDate: '',
      ),
    ];
  }
}

// User palsu: aplikasi hanya memeriksa apakah user-nya null atau tidak.
class FakeUser extends Fake implements User {}

// Auth palsu yang sesinya bisa berubah: mulai login, logout mengirim null.
class FakeAuthBerSesi extends FakeAuthService {
  final sesi = StreamController<User?>()..add(FakeUser());

  @override
  Stream<User?> authStateChanges() => sesi.stream;

  @override
  Future<void> logout() async => sesi.add(null);
}

// Label menu bawah. Judul AppBar bisa memakai teks yang sama.
Finder menu(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

void main() {
  testWidgets('beranda:loading, error, lalu coba lagi menampilkan data', (
    tester,
  ) async {
    // Poster membaca WatchlistProvider untuk lencana bookmark.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => WatchlistProvider(FakeWatchlistDb()),
        child: MaterialApp(home: HomePage(service: FakeTmdbService())),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump();
    expect(find.text('Tidak bisa terhubung.'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Film Palsu'), findsOneWidget);
    expect(find.text('Coba lagi'), findsNothing);
  });

  testWidgets('tap poster membuka halaman detail', (tester) async {
    // panggilan = 1: lewati kegagalan pertama milik service palsu.
    final service = FakeTmdbService()..panggilan = 1;
    // Sama seperti main.dart: provider berada di atas MaterialApp.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => WatchlistProvider(FakeWatchlistDb()),
        child: MaterialApp(home: HomePage(service: service)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Poster));
    await tester.pumpAndSettle();

    expect(find.byType(DetailPage), findsOneWidget);
    expect(find.text('Sinopsis belum tersedia.'), findsOneWidget);
  });

  testWidgets('shell: pindah menu, ganti tema, lalu logout ke login', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      MyApp(
        prefs: prefs,
        auth: FakeAuthBerSesi(),
        service: FakeTmdbService()..panggilan = 1,
        db: FakeWatchlistDb(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Film Palsu'), findsOneWidget);

    await tester.tap(menu('Cari'));
    await tester.pumpAndSettle();
    expect(find.text('Segera hadir'), findsOneWidget);

    await tester.tap(menu('Koleksi'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada tontonan di watchlist.'), findsOneWidget);

    await tester.tap(menu('Profil'));
    await tester.pumpAndSettle();
    // Ganti tema tidak boleh mengembalikan menu ke Beranda.
    await tester.tap(find.text('Mode gelap'));
    await tester.pumpAndSettle();
    // Ikon matahari: tema sudah berganti dan halaman Profil masih tampil.
    expect(find.byIcon(Icons.light_mode), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Keluar'), 200);
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
