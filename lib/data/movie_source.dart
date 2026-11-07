import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/movie.dart';
import 'database_source.dart';
import 'ilike.dart';

const moviesAsset = 'assets/movies.json';

/// Reads and decodes the movies file that ships with the app.
Future<List<Movie>> loadMoviesFromAsset([AssetBundle? bundle]) async {
  final text = await (bundle ?? rootBundle).loadString(moviesAsset);
  final list = jsonDecode(text) as List<dynamic>;
  return [
    for (final item in list) Movie.fromJson(item as Map<String, dynamic>),
  ];
}

/// Where the home page gets its movies from.
abstract class MovieSource {
  /// Every movie, highest rating first.
  Future<List<Movie>> topRated();

  /// Movies whose title matches [query] like SQL's ILIKE, highest rating first.
  Future<List<Movie>> search(String query);

  /// A SQLite database on Android, iOS and macOS, and the JSON file elsewhere
  /// (the web and Windows), where the database package does not run.
  factory MovieSource.forPlatform() {
    final hasDatabase =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS);
    return hasDatabase ? DatabaseMovieSource() : JsonMovieSource();
  }
}

/// Keeps the decoded JSON file in memory and filters it in Dart.
class JsonMovieSource implements MovieSource {
  final AssetBundle? bundle;
  Future<List<Movie>>? _movies;

  JsonMovieSource({this.bundle});

  Future<List<Movie>> _all() =>
      _movies ??= loadMoviesFromAsset(bundle).then(sortTopRated);

  @override
  Future<List<Movie>> topRated() => _all();

  @override
  Future<List<Movie>> search(String query) async {
    final movies = await _all();
    final pattern = query.trim();
    if (pattern.isEmpty) return movies;
    return [
      for (final movie in movies)
        if (ilike(movie.title, pattern)) movie,
    ];
  }
}
