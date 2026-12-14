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
    final lencana = find.bySemanticsLabel('Ada di watchlist');
    expect(lencana, findsNothing);

    await tester.longPress(find.byType(Poster));
    await tester.pumpAndSettle();
    expect(find.text('Favorit'), findsOneWidget);
    expect(find.text('Lihat detail'), findsOneWidget);

    await tester.tap(find.text('Watchlist'));
    await tester.pumpAndSettle();
    // Menu tetap terbuka dan statusnya berubah.
    expect(find.text('Tersimpan'), findsOneWidget);
    expect(db.data, contains(media.heroTag));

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
