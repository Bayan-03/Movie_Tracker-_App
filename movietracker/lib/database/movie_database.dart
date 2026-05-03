import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/movie.dart';

class MovieDatabase {
  MovieDatabase._();

  static final MovieDatabase instance = MovieDatabase._();

  static const String _databaseName = 'movie_tracker.db';
  static const int _databaseVersion = 1;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    final path = join(await getDatabasesPath(), _databaseName);
    _database = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE favorites(
            id INTEGER PRIMARY KEY,
            title TEXT NOT NULL,
            overview TEXT NOT NULL,
            posterPath TEXT NOT NULL,
            backdropPath TEXT NOT NULL,
            voteAverage REAL NOT NULL,
            releaseDate TEXT NOT NULL,
            savedAt INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE cached_movies(
            id INTEGER PRIMARY KEY,
            title TEXT NOT NULL,
            overview TEXT NOT NULL,
            posterPath TEXT NOT NULL,
            backdropPath TEXT NOT NULL,
            voteAverage REAL NOT NULL,
            releaseDate TEXT NOT NULL,
            cachedAt INTEGER NOT NULL
          )
        ''');
      },
    );

    return _database!;
  }

  Future<void> cacheMovies(List<Movie> movies) async {
    final db = await database;
    final batch = db.batch();
    final cachedAt = DateTime.now().millisecondsSinceEpoch;

    for (final movie in movies) {
      batch.insert('cached_movies', {
        ...movie.toMap(),
        'cachedAt': cachedAt,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    await batch.commit(noResult: true);
  }

  Future<List<Movie>> getCachedMovies() async {
    final db = await database;
    final rows = await db.query('cached_movies', orderBy: 'cachedAt DESC');
    return rows.map(Movie.fromMap).toList();
  }

  Future<List<Movie>> getFavoriteMovies() async {
    final db = await database;
    final rows = await db.query('favorites', orderBy: 'savedAt DESC');
    return rows.map(Movie.fromMap).toList();
  }

  Future<bool> isFavorite(int movieId) async {
    final db = await database;
    final rows = await db.query(
      'favorites',
      columns: ['id'],
      where: 'id = ?',
      whereArgs: [movieId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> addFavorite(Movie movie) async {
    final db = await database;
    await db.insert('favorites', {
      ...movie.toMap(),
      'savedAt': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> removeFavorite(int movieId) async {
    final db = await database;
    await db.delete('favorites', where: 'id = ?', whereArgs: [movieId]);
  }
}
