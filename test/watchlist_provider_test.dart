import 'package:flutter_test/flutter_test.dart';
import 'package:tontonin_2011/models/media.dart';
import 'package:tontonin_2011/providers/watchlist_provider.dart';

import 'fakes.dart';

Media media(int id, String type) => Media(
  id: id,
  type: type,
  title: '$type $id',
  posterPath: null,
  overview: '',
  voteAverage: 0,
  releaseDate: '',
);

void main() {
  late FakeWatchlistDb db;
  late WatchlistProvider watchlist;

  setUp(() {
    db = FakeWatchlistDb();
    watchlist = WatchlistProvider(db);
  });

  test('load mengambil data yang sudah tersimpan', () async {
    await db.add(media(1, 'movie'));

    await watchlist.load();

    expect(watchlist.isSaved(media(1, 'movie')), isTrue);
  });

  test('toggle menyimpan lalu menghapus, dan memberi tahu listener', () async {
    var notifikasi = 0;
    watchlist.addListener(() => notifikasi++);

    await watchlist.toggle(media(1, 'movie'));
    expect(watchlist.items, hasLength(1));
    expect(db.data, hasLength(1));

    await watchlist.toggle(media(1, 'movie'));
    expect(watchlist.items, isEmpty);
    expect(db.data, isEmpty);
    expect(notifikasi, 2);
  });

  test('id sama beda type dihitung dua, simpan ulang tidak dobel', () async {
    await watchlist.add(media(1, 'movie'));
    await watchlist.add(media(1, 'tv'));
    await watchlist.add(media(1, 'tv'));

    expect(watchlist.items, hasLength(2));

    await watchlist.remove(media(1, 'movie'));
    expect(watchlist.isSaved(media(1, 'tv')), isTrue);
  });

  test('remove langsung menghilangkan item tanpa menunggu database', () async {
    await watchlist.add(media(1, 'movie'));

    final selesai = watchlist.remove(media(1, 'movie'));
    expect(watchlist.items, isEmpty);
    await selesai;
  });
}
