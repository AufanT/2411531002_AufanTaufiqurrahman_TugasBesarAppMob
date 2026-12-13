import 'package:tontonin_2011/models/media.dart';
import 'package:tontonin_2011/services/watchlist_db.dart';

/// Database palsu di memori, tanpa sqflite.
class FakeWatchlistDb extends WatchlistDb {
  // Kunci meniru primary key gabungan type dan id.
  final Map<String, Media> data = {};

  @override
  Future<void> add(Media media) async => data[media.heroTag] = media;

  @override
  Future<List<Media>> getAll() async => data.values.toList();

  @override
  Future<void> remove(Media media) async => data.remove(media.heroTag);
}
