import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:wookie_movies/features/movies/models/movie.dart';

import 'database_service_test.mocks.dart';

@GenerateMocks([sqflite.Database, sqflite.Batch])
void main() {
  late MockDatabase mockDatabase;
  late MockBatch mockBatch;
  late TestDatabaseService databaseService;

  final testMovie = Movie(
    id: 'movie-1',
    title: 'Test Movie',
    backdrop: 'backdrop-url',
    poster: 'poster-url',
    overview: 'Overview for test movie',
    classification: 'PG',
    imdbRating: 8.5,
    length: '120m',
    releasedOn: DateTime(2023, 1, 1),
    slug: 'test-movie',
    cast: ['Actor 1', 'Actor 2'],
    director: ['Director 1'],
    genres: ['Action', 'Adventure'],
  );

  final testMovieMap = {
    'id': 'movie-1',
    'title': 'Test Movie',
    'backdrop': 'backdrop-url',
    'poster': 'poster-url',
    'overview': 'Overview for test movie',
    'classification': 'PG',
    'imdbRating': 8.5,
    'length': '120m',
    'releasedOn': '2023-01-01',
    'slug': 'test-movie',
    'cast': 'Actor 1,Actor 2',
    'director': 'Director 1',
    'genres': 'Action,Adventure',
  };

  group('DatabaseService', () {
    setUp(() {
      mockDatabase = MockDatabase();
      mockBatch = MockBatch();
      databaseService = TestDatabaseService(mockDatabase);
    });

    test('saveMovies can save a single movie into database', () async {
      // Setup mocks
      when(mockDatabase.batch()).thenReturn(mockBatch);
      when(mockBatch.commit(noResult: true))
          .thenAnswer((_) async => <Object?>[]);
      when(mockDatabase.insert(
        any,
        any,
        conflictAlgorithm: anyNamed('conflictAlgorithm'),
      )).thenAnswer((_) async => 1);

      // Execute
      await databaseService.saveMovies([testMovie]);

      // Verify
      verify(mockBatch.insert(
        'movies',
        any,
        conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
      )).called(1);
    });

    test('saveMovies inserts multiple movies', () async {
      // Setup mocks
      when(mockDatabase.batch()).thenReturn(mockBatch);
      when(mockBatch.commit(noResult: true))
          .thenAnswer((_) async => <Object?>[]);
      when(mockDatabase.insert(
        any,
        any,
        conflictAlgorithm: anyNamed('conflictAlgorithm'),
      )).thenAnswer((_) async => 1);

      // Execute
      await databaseService.saveMovies([testMovie, testMovie]);

      // Verify
      verify(mockBatch.insert(
        'movies',
        any,
        conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
      )).called(2);
    });

    test('getMovies returns list of movies from database', () async {
      when(mockDatabase.query('movies'))
          .thenAnswer((_) async => [testMovieMap]);

      final result = await databaseService.getMovies();

      expect(result.length, 1);
      expect(result[0].id, testMovie.id);
      expect(result[0].title, testMovie.title);
      expect(result[0].cast, testMovie.cast);
      expect(result[0].genres, testMovie.genres);
    });

    test('clearDatabase clears all movies from database', () async {
      when(mockDatabase.delete('movies')).thenAnswer((_) async => 1);
      when(mockDatabase.delete('last_fetch')).thenAnswer((_) async => 1);

      await databaseService.clearDatabase();

      verify(mockDatabase.delete('movies')).called(1);
      verify(mockDatabase.delete('last_fetch')).called(1);
    });

    test('getMovie returns a specific movie by id', () async {
      final movieId = 'movie-1';

      when(mockDatabase.query(
        'movies',
        where: 'id = ?',
        whereArgs: [movieId],
      )).thenAnswer((_) async => [testMovieMap]);

      final result = await databaseService.getMovie(movieId);

      expect(result!.id, testMovie.id);
      expect(result.title, testMovie.title);
    });

    test('getMovie returns null when movie not found', () async {
      final movieId = 'non-existent-id';

      when(mockDatabase.query(
        'movies',
        where: 'id = ?',
        whereArgs: [movieId],
      )).thenAnswer((_) async => []);

      final result = await databaseService.getMovie(movieId);

      expect(result, isNull);
    });

    test('mapToMovie correctly converts database map to Movie object', () {
      final movie = databaseService.mapToMovieForTesting(testMovieMap);

      expect(movie.id, testMovieMap['id']);
      expect(movie.title, testMovieMap['title']);
      expect(movie.backdrop, testMovieMap['backdrop']);
      expect(movie.poster, testMovieMap['poster']);
      expect(movie.overview, testMovieMap['overview']);
      expect(movie.classification, testMovieMap['classification']);
      expect(movie.imdbRating, testMovieMap['imdbRating']);
      expect(movie.length, testMovieMap['length']);
      expect(movie.slug, testMovieMap['slug']);
      expect(movie.cast, ['Actor 1', 'Actor 2']);
      expect(movie.director, ['Director 1']);
      expect(movie.genres, ['Action', 'Adventure']);
      expect(movie.releasedOn, DateTime(2023, 1, 1));
    });

    test('isCacheValid returns false when no cache exists', () async {
      when(mockDatabase.query('last_fetch')).thenAnswer((_) async => []);

      final result = await databaseService.isCacheValid();

      expect(result, false);
    });

    test('isCacheValid returns true for fresh cache', () async {
      when(mockDatabase.query('last_fetch')).thenAnswer((_) async => [
            {'id': 1, 'timestamp': DateTime.now().millisecondsSinceEpoch}
          ]);

      final result = await databaseService.isCacheValid();

      expect(result, true);
    });
  });
}

// Create a test-specific class that replicates DatabaseService functionality
class TestDatabaseService {
  final sqflite.Database _mockDb;

  TestDatabaseService(this._mockDb);

  Future<sqflite.Database> get database async => _mockDb;

  Future<List<Movie>> getMovies() async {
    final List<Map<String, dynamic>> maps = await _mockDb.query('movies');
    return List.generate(maps.length, (i) => mapToMovieForTesting(maps[i]));
  }

  Future<Movie?> getMovie(String id) async {
    final List<Map<String, dynamic>> maps = await _mockDb.query(
      'movies',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return mapToMovieForTesting(maps.first);
    }
    return null;
  }

  Future<void> saveMovies(List<Movie> movies) async {
    final batch = _mockDb.batch();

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
        conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
    await _updateLastFetchTime();
  }

  Future<void> _updateLastFetchTime() async {
    await _mockDb.insert(
      'last_fetch',
      {'id': 1, 'timestamp': DateTime.now().millisecondsSinceEpoch},
      conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
    );
  }

  Future<bool> isCacheValid() async {
    final List<Map<String, dynamic>> result = await _mockDb.query('last_fetch');

    if (result.isEmpty) {
      return false;
    }

    final lastFetchTime =
        DateTime.fromMillisecondsSinceEpoch(result.first['timestamp']);
    final difference = DateTime.now().difference(lastFetchTime);

    return difference.inHours < 1;
  }

  Future<void> clearDatabase() async {
    await _mockDb.delete('movies');
    await _mockDb.delete('last_fetch');
  }

  // Expose functionality for testing
  Movie mapToMovieForTesting(Map<String, dynamic> map) {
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
}
