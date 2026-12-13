import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tontonin_2011/models/media.dart';
import 'package:tontonin_2011/pages/detail_page.dart';
import 'package:tontonin_2011/pages/home_page.dart';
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

void main() {
  testWidgets('beranda: loading, error, lalu coba lagi menampilkan data', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomePage(service: FakeTmdbService(), auth: FakeAuthService()),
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
        child: MaterialApp(
          home: HomePage(service: service, auth: FakeAuthService()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Poster));
    await tester.pumpAndSettle();

    expect(find.byType(DetailPage), findsOneWidget);
    expect(find.text('Sinopsis belum tersedia.'), findsOneWidget);
  });
}
