import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/media.dart';

/// Penyimpanan watchlist dan favorit di SQLite, jadi tetap ada setelah
/// aplikasi ditutup.
class WatchlistDb {
  static const tableWatchlist = 'watchlist';
  static const tableFavorit = 'favorit';

  Future<Database>? _db;

  // Dibuka saat pertama dipakai, lalu dipakai ulang.
  Future<Database> get _database => _db ??= _open();

  Future<Database> _open() async {
    return openDatabase(
      join(await getDatabasesPath(), 'watchlist.db'),
      version: 2,
      // Instal baru (file database belum ada): buat kedua tabel.
      onCreate: (db, version) async {
        await _createTable(db, tableWatchlist);
        await _createTable(db, tableFavorit);
      },
      // Database lama: hanya menambah tabel, isi watchlist tidak disentuh.
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) await _createTable(db, tableFavorit);
      },
    );
  }

  // Primary key gabungan: id film dan id TV bisa sama.
  // IF NOT EXISTS: setelah kembali ke aplikasi versi 1, onUpgrade jalan lagi.
  Future<void> _createTable(Database db, String table) => db.execute('''
    CREATE TABLE IF NOT EXISTS $table (
      type TEXT NOT NULL,
      id INTEGER NOT NULL,
      title TEXT NOT NULL,
      poster_path TEXT,
      overview TEXT NOT NULL,
      vote_average REAL NOT NULL,
      release_date TEXT NOT NULL,
      PRIMARY KEY (type, id)
    )
  ''');

  Future<void> add(Media media, {String table = tableWatchlist}) async {
    final db = await _database;
    await db.insert(
      table,
      media.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Media>> getAll({String table = tableWatchlist}) async {
    final db = await _database;
    final rows = await db.query(table);
    return rows
        .map((row) => Media.fromJson(row, row['type'] as String))
        .toList();
  }

  Future<void> remove(Media media, {String table = tableWatchlist}) async {
    final db = await _database;
    await db.delete(
      table,
      where: 'type = ? AND id = ?',
      whereArgs: [media.type, media.id],
    );
  }
}
