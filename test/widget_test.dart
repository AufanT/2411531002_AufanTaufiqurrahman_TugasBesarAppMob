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

import 'fakes.dart';

// Service palsu: tanpa jaringan. Panggilan pertama gagal, berikutnya berhasil.
class FakeTmdbService extends TmdbService {
  int panggilan = 0;

  FakeTmdbService() : super(apiKey: 'key-palsu');

  @override
  Future<List<Media>> getMovies() => _jawab('movie', 1, 'Film Palsu');

  @override
  Future<List<Media>> getSeries() => _jawab('tv', 2, 'Series Palsu');

  @override
  Future<List<Media>> getAnime() => _jawab('tv', 3, 'Anime Palsu');

  Future<List<Media>> _jawab(String type, int id, String title) async {
    panggilan++;
    if (panggilan == 1) throw const TmdbException('Tidak bisa terhubung.');
    return [
      Media(
        id: id,
        type: type,
        title: title,
        posterPath: null, // placeholder, jadi tidak ada gambar dari jaringan
        overview: '',
        voteAverage: 7.5,
        releaseDate: '2024-05-01',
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

Finder hero(String tag) =>
    find.byWidgetPredicate((widget) => widget is Hero && widget.tag == tag);

// Sama seperti main.dart: provider berada di atas MaterialApp. Poster
// membacanya untuk lencana bookmark.
Widget beranda(TmdbService service) => ChangeNotifierProvider(
  create: (_) => WatchlistProvider(FakeWatchlistDb()),
  child: MaterialApp(home: HomePage(service: service)),
);

void main() {
  testWidgets('beranda: satu baris gagal, baris lain tetap tampil', (
    tester,
  ) async {
    // Panggilan pertama adalah getMovies, jadi hanya baris Film yang gagal.
    await tester.pumpWidget(beranda(FakeTmdbService()));
    expect(find.byType(CircularProgressIndicator), findsNWidgets(3));

    await tester.pump();
    expect(find.text('Tidak bisa terhubung.'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
    expect(find.text('Series Palsu'), findsOneWidget);
    expect(find.text('Anime Palsu'), findsOneWidget);
    // Banner ikut disembunyikan selama film gagal dimuat.
    expect(find.text('Film Palsu'), findsNothing);

    await tester.tap(find.text('Coba lagi'));
    await tester.pump();
    await tester.pump();
    // Sekali di banner, sekali di baris Film.
    expect(find.text('Film Palsu'), findsNWidgets(2));
    expect(find.text('Coba lagi'), findsNothing);
  });

  testWidgets('beranda: banner, baris, dan Semua membuka detail', (
    tester,
  ) async {
    // panggilan = 1: lewati kegagalan pertama milik service palsu.
    await tester.pumpWidget(beranda(FakeTmdbService()..panggilan = 1));
    await tester.pumpAndSettle();

    // Tap [sasaran], periksa tag yang diterima detail, lalu kembali.
    Future<void> bukaDetail(Finder sasaran, String? tag) async {
      await tester.ensureVisible(sasaran);
      await tester.pumpAndSettle();
      await tester.tap(sasaran);
      await tester.pumpAndSettle();
      expect(tester.widget<DetailPage>(find.byType(DetailPage)).heroTag, tag);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }

    // Banner (judul pertama) tidak memakai Hero.
    expect(hero('banner-movie-1'), findsNothing);
    await bukaDetail(find.text('Film Palsu').first, null);
    await bukaDetail(hero('baris-movie-1'), 'baris-movie-1');

    await tester.ensureVisible(find.text('Semua ›').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Semua ›').first);
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);
    await bukaDetail(hero('semua-movie-1'), 'semua-movie-1');
  });

  testWidgets('beranda: tombol banner dan rating', (tester) async {
    await tester.pumpWidget(beranda(FakeTmdbService()..panggilan = 1));
    await tester.pumpAndSettle();

    expect(find.text('Film unggulan'), findsOneWidget);
    expect(find.text('2024 · ★ 7.5'), findsOneWidget);
    expect(find.text('★ 7.5'), findsNWidgets(3)); // satu per baris

    Future<void> tekan(String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await tekan('+ Watchlist');
    expect(find.text('Tersimpan'), findsOneWidget);
    // Tombol tidak ikut membuka detail.
    expect(find.byType(DetailPage), findsNothing);

    await tekan('Tersimpan');
    expect(find.text('+ Watchlist'), findsOneWidget);

    await tekan('Lihat detail');
    expect(tester.widget<DetailPage>(find.byType(DetailPage)).heroTag, isNull);
  });

  testWidgets('beranda: tidak overflow di HP sempit dengan huruf besar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    // Overflow membuat test gagal dengan sendirinya.
    await tester.pumpWidget(beranda(FakeTmdbService()..panggilan = 1));
    await tester.pumpAndSettle();
    expect(find.text('Lihat detail'), findsOneWidget);
  });

  testWidgets('beranda: tarik ke bawah memuat ulang ketiga baris', (
    tester,
  ) async {
    final service = FakeTmdbService()..panggilan = 1;
    await tester.pumpWidget(beranda(service));
    await tester.pumpAndSettle();
    expect(service.panggilan, 4);

    await tester.fling(
      find.byType(SingleChildScrollView),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
    expect(service.panggilan, 7);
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
    expect(find.text('Film Palsu'), findsNWidgets(2));

    await tester.tap(menu('Cari'));
    await tester.pumpAndSettle();
    expect(find.text('Ketik judul film, series, atau anime.'), findsOneWidget);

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
