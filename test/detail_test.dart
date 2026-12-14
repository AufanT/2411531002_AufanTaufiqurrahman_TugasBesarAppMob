import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tontonin_2011/models/media.dart';
import 'package:tontonin_2011/pages/detail_page.dart';
import 'package:tontonin_2011/providers/watchlist_provider.dart';
import 'package:tontonin_2011/widgets/poster.dart';

import 'fakes.dart';

// HP kecil, mode terang (bawaan MaterialApp), huruf diperbesar. Widget yang
// overflow otomatis menggagalkan test.
Future<void> bukaDiHpKecil(
  WidgetTester tester,
  Media media,
  FakeWatchlistDb db,
) async {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => WatchlistProvider(db),
      child: MaterialApp(
        home: DetailPage(media: media, heroTag: 'baris-${media.heroTag}'),
      ),
    ),
  );
}

void main() {
  testWidgets('detail di HP kecil: poster, kotak info, dan watchlist', (
    tester,
  ) async {
    final media = Media(
      id: 1,
      type: 'tv',
      title: 'Judul Series yang Sangat Panjang Sekali Sampai Beberapa Baris',
      posterPath: null, // placeholder, jadi tidak ada gambar dari jaringan
      overview: 'Sinopsis panjang. ' * 60,
      voteAverage: 8.46,
      releaseDate: '2024-05-01',
    );
    final db = FakeWatchlistDb();
    await bukaDiHpKecil(tester, media, db);

    expect(tester.getSize(find.byType(Poster)), const Size(120, 180));
    expect(
      tester.widget<Hero>(find.byType(Hero)).tag,
      'baris-${media.heroTag}',
    );
    for (final teks in [
      'TV · 2024',
      'Rating',
      '★ 8.5',
      'Rilis',
      '1 Mei 2024',
      'Sinopsis',
    ]) {
      expect(find.text(teks), findsOneWidget);
    }
    // Judul dan meta di kanan poster, di bawah backdrop (tinggi 250).
    final poster = tester.getRect(find.byType(Poster));
    // last: placeholder poster juga menampilkan judul.
    final judul = tester.getTopLeft(find.text(media.title).last);
    expect(judul.dx, greaterThan(poster.right));
    expect(judul.dy, greaterThan(250));
    expect(find.text('Tipe'), findsOneWidget);
    expect(find.text('TV'), findsOneWidget);

    await tester.ensureVisible(find.text('Watchlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Watchlist'));
    await tester.pumpAndSettle();
    expect(find.text('Tersimpan'), findsOneWidget);
    expect(db.data, contains(media.heroTag));
    // Tombol kembali tetap ada setelah digulir.
    expect(find.byType(BackButton).hitTestable(), findsOneWidget);
  });

  testWidgets('detail tanpa tanggal, rating, dan sinopsis', (tester) async {
    const media = Media(
      id: 2,
      type: 'movie',
      title: 'Film Palsu',
      posterPath: null,
      overview: '',
      voteAverage: 0,
      releaseDate: '',
    );
    await bukaDiHpKecil(tester, media, FakeWatchlistDb());

    expect(find.text('★ –'), findsOneWidget);
    expect(find.text('–'), findsOneWidget); // rilis
    expect(find.text('Film'), findsNWidgets(2)); // meta dan kotak Tipe
    expect(find.text('Sinopsis belum tersedia.'), findsOneWidget);
  });
}
