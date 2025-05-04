import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../../features/movies/models/movie.dart';
import 'package:flutter/foundation.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() => _instance;

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'wookie_movies.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE movies(
        id TEXT PRIMARY KEY,
        title TEXT,
        backdrop TEXT,
        poster TEXT,
        overview TEXT,
        classification TEXT,
        imdbRating REAL,
        length TEXT,
        releasedOn TEXT,
        slug TEXT,
        cast TEXT,
        director TEXT,
        genres TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE last_fetch(
        id INTEGER PRIMARY KEY,
        timestamp INTEGER
      )
    ''');
  }

  // Save movies to database
  Future<void> saveMovies(List<Movie> movies) async {
    final db = await database;
    Batch batch = db.batch();

    for (var movie in movies) {
      batch.insert(
        'movies',
        {
          'id': movie.id,
          'title': movie.title,
          'backdrop': movie.backdrop,
          'poster': movie.poster,
          'overview': movie.overview,
          'classification': movie.classification,
          'imdbRating': movie.imdbRating,
          'length': movie.length,
          'releasedOn': movie.releasedOn.toIso8601String(),
          'slug': movie.slug,
          'cast': movie.cast.join(','),
          'director': movie.director.join(','),
          'genres': movie.genres.join(','),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
    await _updateLastFetchTime();
  }

  // Get all movies from database
  Future<List<Movie>> getMovies() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('movies');

    return List.generate(maps.length, (i) => _mapToMovie(maps[i]));
  }

  // Get a single movie by ID
  Future<Movie?> getMovie(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'movies',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return _mapToMovie(maps.first);
    }
    return null;
  }

  // Helper function to convert Map to Movie object
  Movie _mapToMovie(Map<String, dynamic> map) {
    return Movie(
      id: map['id'],
      title: map['title'],
      backdrop: map['backdrop'],
      poster: map['poster'],
      overview: map['overview'],
      classification: map['classification'],
      imdbRating: map['imdbRating'],
      length: map['length'],
      releasedOn: DateTime.parse(map['releasedOn']),
      slug: map['slug'],
      cast: map['cast'].split(','),
      director: map['director'].split(','),
      genres: map['genres'].split(','),
    );
  }

  // Update last fetch time
  Future<void> _updateLastFetchTime() async {
    final db = await database;
    await db.insert(
      'last_fetch',
      {'id': 1, 'timestamp': DateTime.now().millisecondsSinceEpoch},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Check if cache is valid (less than 1 hour old)
  Future<bool> isCacheValid() async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query('last_fetch');

    if (result.isEmpty) {
      return false;
    }

    final lastFetchTime =
        DateTime.fromMillisecondsSinceEpoch(result.first['timestamp']);
    final difference = DateTime.now().difference(lastFetchTime);

    // Cache is valid if less than 1 hour old
    return difference.inHours < 1;
  }

  // Clear all data
  Future<void> clearDatabase() async {
    final db = await database;
    await db.delete('movies');
    await db.delete('last_fetch');
  }
}
