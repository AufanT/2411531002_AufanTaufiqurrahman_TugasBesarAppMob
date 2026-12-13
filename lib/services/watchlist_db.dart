import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/media.dart';

/// Penyimpanan watchlist di SQLite, jadi tetap ada setelah aplikasi ditutup.
class WatchlistDb {
  static const _table = 'watchlist';

  Future<Database>? _db;

  // Dibuka saat pertama dipakai, lalu dipakai ulang.
  Future<Database> get _database => _db ??= _open();

  Future<Database> _open() async {
    return openDatabase(
      join(await getDatabasesPath(), 'watchlist.db'),
      version: 1,
      // Hanya dijalankan sekali, saat file database belum ada.
      // Primary key gabungan: id film dan id TV bisa sama.
      onCreate: (db, version) => db.execute('''
        CREATE TABLE $_table (
          type TEXT NOT NULL,
          id INTEGER NOT NULL,
          title TEXT NOT NULL,
          poster_path TEXT,
          overview TEXT NOT NULL,
          vote_average REAL NOT NULL,
          release_date TEXT NOT NULL,
          PRIMARY KEY (type, id)
        )
      '''),
    );
  }

  Future<void> add(Media media) async {
    final db = await _database;
    await db.insert(
      _table,
      media.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Media>> getAll() async {
    final db = await _database;
    final rows = await db.query(_table);
    return rows
        .map((row) => Media.fromJson(row, row['type'] as String))
        .toList();
  }

  Future<void> remove(Media media) async {
    final db = await _database;
    await db.delete(
      _table,
      where: 'type = ? AND id = ?',
      whereArgs: [media.type, media.id],
    );
  }
}
