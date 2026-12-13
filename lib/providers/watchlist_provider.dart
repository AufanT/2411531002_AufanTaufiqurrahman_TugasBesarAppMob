import 'package:flutter/foundation.dart';

import '../models/media.dart';
import '../services/watchlist_db.dart';

/// Isi watchlist yang dipakai bersama oleh halaman detail dan watchlist.
class WatchlistProvider extends ChangeNotifier {
  final WatchlistDb db;
  List<Media> _items = [];

  WatchlistProvider(this.db);

  List<Media> get items => _items;

  // heroTag berisi type dan id, sama dengan primary key di database.
  bool isSaved(Media media) =>
      _items.any((item) => item.heroTag == media.heroTag);

  Future<void> load() async {
    _items = await db.getAll();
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
}
