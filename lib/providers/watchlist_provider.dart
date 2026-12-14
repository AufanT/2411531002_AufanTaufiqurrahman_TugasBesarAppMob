import 'package:flutter/foundation.dart';

import '../models/media.dart';
import '../services/watchlist_db.dart';

/// Isi watchlist dan favorit yang dipakai bersama oleh beberapa halaman.
class WatchlistProvider extends ChangeNotifier {
  final WatchlistDb db;
  List<Media> _items = [];
  List<Media> _favorites = [];

  WatchlistProvider(this.db);

  List<Media> get items => _items;

  List<Media> get favorites => _favorites;

  // heroTag berisi type dan id, sama dengan primary key di database.
  bool isSaved(Media media) =>
      _items.any((item) => item.heroTag == media.heroTag);

  bool isFavorite(Media media) =>
      _favorites.any((item) => item.heroTag == media.heroTag);

  Future<void> load() async {
    _items = await db.getAll();
    _favorites = await db.getAll(table: WatchlistDb.tableFavorit);
    notifyListeners();
  }

  Future<void> add(Media media) async {
    await db.add(media);
    await load();
  }

  Future<void> remove(Media media) async {
    // List diubah sebelum await: Dismissible mengharuskan item yang sudah
    // digeser langsung hilang dari tampilan.
    _items = _items.where((item) => item.heroTag != media.heroTag).toList();
    notifyListeners();
    await db.remove(media);
  }

  Future<void> toggle(Media media) =>
      isSaved(media) ? remove(media) : add(media);

  Future<void> addFavorite(Media media) async {
    await db.add(media, table: WatchlistDb.tableFavorit);
    await load();
  }

  Future<void> removeFavorite(Media media) async {
    // Sama seperti remove: list diubah dulu untuk Dismissible.
    _favorites = _favorites
        .where((item) => item.heroTag != media.heroTag)
        .toList();
    notifyListeners();
    await db.remove(media, table: WatchlistDb.tableFavorit);
  }

  Future<void> toggleFavorite(Media media) =>
      isFavorite(media) ? removeFavorite(media) : addFavorite(media);
}
