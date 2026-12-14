import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tontonin_2011/models/media.dart';
import 'package:tontonin_2011/pages/detail_page.dart';
import 'package:tontonin_2011/pages/koleksi_page.dart';
import 'package:tontonin_2011/providers/watchlist_provider.dart';

import 'fakes.dart';

const media = Media(
  id: 1,
  type: 'movie',
  title: 'Film Palsu',
  posterPath: null, // placeholder, jadi tidak ada gambar dari jaringan
  overview: '',
  voteAverage: 7.5,
  releaseDate: '2026-05-01',
);

void main() {
  testWidgets('koleksi: detail, tambah favorit, lalu geser hapus per tab', (
    tester,
  ) async {
    final db = FakeWatchlistDb()..data[media.heroTag] = media;
    final provider = WatchlistProvider(db);
    await provider.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: KoleksiPage()),
      ),
    );
    expect(find.text('Watchlist (1)'), findsOneWidget);
    expect(find.text('Favorit (0)'), findsOneWidget);

    const petunjuk = 'Geser ke kiri untuk menghapus · tap untuk detail';
    expect(find.text(petunjuk), findsOneWidget);
    expect(find.text('Film · 2026'), findsOneWidget);
    expect(find.text('★ 7.5'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    // Item ini ada di watchlist, tetapi posternya di Koleksi tanpa lencana.
    expect(find.byIcon(Icons.bookmark), findsNothing);

    await tester.tap(find.text('Film Palsu'));
    await tester.pumpAndSettle();
    expect(find.byType(DetailPage), findsOneWidget);

    await tester.ensureVisible(find.text('Favorit'));
    await tester.tap(find.text('Favorit'));
    await tester.pumpAndSettle();
    expect(find.text('Disukai'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favorit (1)'));
    await tester.pumpAndSettle();

    // Digeser sedikit lalu dilepas: latar "Hapus" terlihat, item tetap ada.
    final geser = await tester.startGesture(
      tester.getCenter(find.byType(Dismissible)),
    );
    // Gerakan pertama dipakai untuk mengenali geseran.
    await geser.moveBy(const Offset(-50, 0));
    await geser.moveBy(const Offset(-100, 0));
    await tester.pump();
    expect(find.text('Hapus'), findsOneWidget);
    await geser.up();
    await tester.pumpAndSettle();
    expect(db.favorit, isNotEmpty);

    await tester.drag(find.byType(Dismissible), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada favorit.'), findsOneWidget);
    expect(find.text(petunjuk), findsNothing);
    expect(db.favorit, isEmpty);
    // Hapus dari favorit tidak menyentuh watchlist.
    expect(db.data, isNotEmpty);

    await tester.tap(find.text('Watchlist (1)'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Dismissible), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada tontonan di watchlist.'), findsOneWidget);
    expect(find.text('Watchlist (0)'), findsOneWidget);
    expect(db.data, isEmpty);
  });
}
