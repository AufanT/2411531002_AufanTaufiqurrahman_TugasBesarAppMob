import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tontonin_2011/models/media.dart';
import 'package:tontonin_2011/pages/cari_page.dart';
import 'package:tontonin_2011/pages/detail_page.dart';
import 'package:tontonin_2011/providers/watchlist_provider.dart';
import 'package:tontonin_2011/services/tmdb_service.dart';

import 'fakes.dart';

// Service palsu: mencatat kata kunci, dan test yang menentukan kapan serta apa
// jawabannya.
class FakeSearchService extends TmdbService {
  final kataKunci = <String>[];
  final jawaban = <Completer<List<Media>>>[];

  FakeSearchService() : super(apiKey: 'key-palsu');

  @override
  Future<List<Media>> search(String kata) {
    kataKunci.add(kata);
    jawaban.add(Completer<List<Media>>());
    return jawaban.last.future;
  }
}

Media film(String title) => Media(
  id: 1,
  type: 'movie',
  title: title,
  posterPath: null, // placeholder, jadi tidak ada gambar dari jaringan
  overview: '',
  voteAverage: 0,
  releaseDate: '',
);

void main() {
  testWidgets('cari: debounce 500 ms dan jawaban lama dibuang', (tester) async {
    const setengahDetik = Duration(milliseconds: 500);
    const awal = 'Ketik judul film, series, atau anime.';
    final service = FakeSearchService();
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => WatchlistProvider(FakeWatchlistDb()),
        child: MaterialApp(home: CariPage(service: service)),
      ),
    );
    Future<void> ketik(String teks) =>
        tester.enterText(find.byType(TextField), teks);

    // Mengetik lagi sebelum 500 ms mengulang hitungan.
    await ketik('na');
    await tester.pump(const Duration(milliseconds: 300));
    await ketik('  naruto ');
    await tester.pump(const Duration(milliseconds: 499));
    expect(service.kataKunci, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    expect(service.kataKunci, ['naruto']); // sudah di-trim

    // Error dari kata kunci lama tidak ditampilkan.
    await ketik('bleach');
    service.jawaban[0].completeError(const TmdbException('Error lama'));
    await tester.pump();
    expect(find.text('Error lama'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Data dari kata kunci lama juga tidak ditampilkan.
    await tester.pump(setengahDetik);
    await ketik('frieren');
    service.jawaban[1].complete([film('Hasil Lama')]);
    await tester.pump();
    expect(find.text('Hasil Lama'), findsNothing);

    // Jawaban untuk kata kunci terbaru tampil.
    await tester.pump(setengahDetik);
    service.jawaban[2].complete([film('Hasil Baru')]);
    await tester.pump();
    expect(find.text('Hasil Baru'), findsOneWidget);

    // Poster hasil memakai Hero berawalan cari-, dan detail menerima tag itu.
    expect(tester.widget<Hero>(find.byType(Hero)).tag, 'cari-movie-1');
    await tester.tap(find.byType(Hero));
    await tester.pumpAndSettle();
    expect(
      tester.widget<DetailPage>(find.byType(DetailPage)).heroTag,
      'cari-movie-1',
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Hanya spasi: kembali ke awal tanpa memanggil API.
    await ketik('   ');
    await tester.pump(setengahDetik);
    expect(find.text(awal), findsOneWidget);
    expect(service.kataKunci, ['naruto', 'bleach', 'frieren']);

    // Halaman ditutup saat timer berjalan. Kalau dispose tidak membatalkannya,
    // test gagal karena masih ada timer.
    await ketik('x');
    await tester.pumpWidget(const SizedBox());
  });
}
