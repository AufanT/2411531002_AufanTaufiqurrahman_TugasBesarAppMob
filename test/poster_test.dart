import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tontonin_2011/models/media.dart';
import 'package:tontonin_2011/pages/detail_page.dart';
import 'package:tontonin_2011/providers/watchlist_provider.dart';
import 'package:tontonin_2011/widgets/poster.dart';

import 'fakes.dart';

const media = Media(
  id: 1,
  type: 'movie',
  title: 'Film Palsu',
  posterPath: null, // placeholder, jadi tidak ada gambar dari jaringan
  overview: '',
  voteAverage: 0,
  releaseDate: '',
);

void main() {
  testWidgets('tekan lama poster: menu, simpan, lencana, lalu lihat detail', (
    tester,
  ) async {
    final db = FakeWatchlistDb();
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => WatchlistProvider(db),
        child: const MaterialApp(
          home: Center(
            child: SizedBox(
              width: 112,
              height: 168,
              child: Poster(media: media),
            ),
          ),
        ),
      ),
    );
    // Dicari lewat widget-nya: semantics halaman di belakang menu diblokir.
    final lencana = find.byWidgetPredicate(
      (w) => w is Icon && w.semanticLabel == 'Ada di watchlist',
    );
    expect(lencana, findsNothing);

    await tester.longPress(find.byType(Poster));
    await tester.pumpAndSettle();
    final sheet = find.byType(BottomSheet);
    Finder diSheet(Finder isi) => find.descendant(of: sheet, matching: isi);

    expect(tester.widget<BottomSheet>(sheet).showDragHandle, isTrue);
    // Header: poster kecil, judul, dan meta (tahun dan rating kosong).
    expect(diSheet(find.byType(Poster)), findsOneWidget);
    expect(diSheet(find.text('Film Palsu')), findsOneWidget);
    expect(diSheet(find.text('Film · ★ –')), findsOneWidget);
    expect(diSheet(find.byType(Divider)), findsOneWidget);
    expect(find.text('Lihat detail'), findsOneWidget);
    expect(find.text('Tersimpan'), findsNothing);
    expect(find.text('Disukai'), findsNothing);

    // Poster di header tidak membuka menu kedua.
    await tester.longPress(diSheet(find.byType(Poster)));
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);

    await tester.tap(find.text('Watchlist'));
    await tester.pumpAndSettle();
    // Menu tetap terbuka, judul menu tetap, dan label status muncul.
    expect(find.text('Watchlist'), findsOneWidget);
    expect(find.text('Tersimpan'), findsOneWidget);
    expect(db.data, contains(media.heroTag));
    // Lencana hanya di poster asal, tidak di poster header.
    expect(lencana, findsOneWidget);

    await tester.tap(find.text('Favorit'));
    await tester.pumpAndSettle();
    expect(find.text('Disukai'), findsOneWidget);
    await tester.tap(find.text('Favorit'));
    await tester.pumpAndSettle();
    expect(find.text('Disukai'), findsNothing);

    await tester.tap(find.text('Lihat detail'));
    await tester.pumpAndSettle();
    expect(find.byType(DetailPage), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    expect(lencana, findsOneWidget);

    // Poster besar di detail tidak membuka menu.
    await tester.longPress(find.byType(Poster));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });
}
