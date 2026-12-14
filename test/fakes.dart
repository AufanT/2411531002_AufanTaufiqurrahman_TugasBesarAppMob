import 'package:firebase_auth/firebase_auth.dart';
import 'package:tontonin_2011/models/media.dart';
import 'package:tontonin_2011/services/auth_service.dart';
import 'package:tontonin_2011/services/watchlist_db.dart';

/// Database palsu di memori, tanpa sqflite.
class FakeWatchlistDb extends WatchlistDb {
  // Kunci meniru primary key gabungan type dan id.
  final Map<String, Media> data = {}; // tabel watchlist
  final Map<String, Media> favorit = {};

  Map<String, Media> _tabel(String table) =>
      table == WatchlistDb.tableFavorit ? favorit : data;

  @override
  Future<void> add(
    Media media, {
    String table = WatchlistDb.tableWatchlist,
  }) async => _tabel(table)[media.heroTag] = media;

  @override
  Future<List<Media>> getAll({
    String table = WatchlistDb.tableWatchlist,
  }) async => _tabel(table).values.toList();

  @override
  Future<void> remove(
    Media media, {
    String table = WatchlistDb.tableWatchlist,
  }) async => _tabel(table).remove(media.heroTag);
}

/// AuthService palsu. implements: constructor asli tidak dijalankan, jadi
/// Firebase tidak disentuh.
class FakeAuthService implements AuthService {
  int panggilanLogin = 0;

  @override
  Stream<User?> authStateChanges() => Stream.value(null);

  @override
  Future<void> login(String email, String password) async {
    panggilanLogin++;
    throw const AuthException('Email atau password salah.');
  }

  @override
  Future<void> register(String email, String password) async {}

  @override
  Future<void> logout() async {}
}
