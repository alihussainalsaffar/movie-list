import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/movie.dart';
import 'movie_source.dart';

/// Stores the movies in a SQLite database and lets SQL sort and search them.
///
/// On the first start the database is empty, so the JSON file is copied into
/// it once. After that every list comes from a query.
class DatabaseMovieSource implements MovieSource {
  static const _table = 'movies';
  static const _order = 'rating IS NULL, rating DESC, title COLLATE NOCASE';

  Future<Database>? _database;

  Future<Database> _open() => _database ??= _create();

  Future<Database> _create() async {
    final folder = await getDatabasesPath();
    return openDatabase(
      p.join(folder, 'movies.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            genre TEXT NOT NULL,
            rating REAL,
            data TEXT NOT NULL
          )''');
        await db.execute('CREATE INDEX movies_by_rating ON $_table (rating)');
        final batch = db.batch();
        for (final movie in await loadMoviesFromAsset()) {
          batch.insert(_table, {
            'id': movie.imdbId,
            'title': movie.title,
            'genre': movie.genre,
            'rating': movie.rating,
            'data': jsonEncode(movie.toJson()),
          });
        }
        await batch.commit(noResult: true);
      },
    );
  }

  Future<List<Movie>> _query({String? where, List<Object?>? args}) async {
    final db = await _open();
    final rows = await db.query(
      _table,
      columns: ['data'],
      where: where,
      whereArgs: args,
      orderBy: _order,
    );
    return [
      for (final row in rows)
        Movie.fromJson(
          jsonDecode(row['data'] as String) as Map<String, dynamic>,
        ),
    ];
  }

  @override
  Future<List<Movie>> topRated() => _query();

  /// SQLite's LIKE ignores case for these titles, so it works like ILIKE.
  @override
  Future<List<Movie>> search(String query) {
    final pattern = query.trim();
    if (pattern.isEmpty) return topRated();
    return _query(where: "title LIKE '%' || ? || '%'", args: [pattern]);
  }
}
