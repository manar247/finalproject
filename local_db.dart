import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'movie.dart';

class LocalDb {
  Database? _db;
  final Map<int, Movie> _webStore = <int, Movie>{};

  Future<Database> get db async {
    if (_db != null) return _db!;
    final path = p.join(await getDatabasesPath(), 'movies.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (Database database, int version) async {
        await database.execute(
          'CREATE TABLE watchlist(id INTEGER PRIMARY KEY, title TEXT, poster_path TEXT, rating REAL, note TEXT)',
        );
      },
    );
    return _db!;
  }

  Future<void> save(Movie movie) async {
    if (kIsWeb) {
      _webStore[movie.id] = movie;
      return;
    }
    final database = await db;
    await database.insert(
      'watchlist',
      movie.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> remove(int id) async {
    if (kIsWeb) {
      _webStore.remove(id);
      return;
    }
    final database = await db;
    await database.delete('watchlist', where: 'id = ?', whereArgs: <Object>[id]);
  }

  Future<List<Movie>> getAll() async {
    if (kIsWeb) {
      return _webStore.values.toList().reversed.toList();
    }
    final database = await db;
    final rows = await database.query('watchlist', orderBy: 'rowid DESC');
    return rows.map(Movie.fromMap).toList();
  }
}