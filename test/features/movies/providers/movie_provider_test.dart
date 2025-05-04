import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:wookie_movies/features/movies/models/movie.dart';
import 'package:wookie_movies/features/movies/providers/movie_provider.dart';
import 'package:wookie_movies/features/movies/services/movie_service.dart';

import 'movie_provider_test.mocks.dart';

@GenerateMocks([MovieService, Connectivity])
void main() {
  // Initialize Flutter binding
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockMovieService mockMovieService;
  late MockConnectivity mockConnectivity;
  late TestableMovieProvider movieProvider;

  setUp(() {
    mockMovieService = MockMovieService();
    mockConnectivity = MockConnectivity();
    movieProvider = TestableMovieProvider(
        movieService: mockMovieService, connectivity: mockConnectivity);
  });

  final testMovies = [
    Movie(
      id: 'movie-1',
      title: 'Test Movie 1',
      backdrop: 'backdrop-url',
      poster: 'poster-url',
      overview: 'Overview for test movie 1',
      classification: 'PG',
      imdbRating: 8.5,
      length: '120m',
      releasedOn: DateTime(2023, 1, 1),
      slug: 'test-movie-1',
      cast: ['Actor 1', 'Actor 2'],
      director: ['Director 1'],
      genres: ['Action', 'Adventure'],
    ),
    Movie(
      id: 'movie-2',
      title: 'Test Movie 2',
      backdrop: 'backdrop-url-2',
      poster: 'poster-url-2',
      overview: 'Overview for test movie 2',
      classification: 'R',
      imdbRating: 7.5,
      length: '110m',
      releasedOn: DateTime(2023, 2, 1),
      slug: 'test-movie-2',
      cast: ['Actor 3', 'Actor 4'],
      director: ['Director 2'],
      genres: ['Comedy', 'Drama'],
    ),
    Movie(
      id: 'movie-3',
      title: 'Another Movie',
      backdrop: 'backdrop-url-3',
      poster: 'poster-url-3',
      overview: 'Overview for another movie',
      classification: 'PG-13',
      imdbRating: 6.5,
      length: '105m',
      releasedOn: DateTime(2023, 3, 1),
      slug: 'another-movie',
      cast: ['Actor 5', 'Actor 6'],
      director: ['Director 3'],
      genres: ['Action', 'Sci-Fi'],
    ),
  ];

  group('MovieProvider', () {
    test('initial state is correct', () {
      expect(movieProvider.movies, isEmpty);
      expect(movieProvider.filteredMovies, isEmpty);
      expect(movieProvider.isLoading, isFalse);
      expect(movieProvider.error, isEmpty);
    });

    group('fetchMovies', () {
      test('updates state correctly on success', () async {
        // Arrange
        when(mockMovieService.getMovies()).thenAnswer((_) async => testMovies);
        when(mockConnectivity.checkConnectivity())
            .thenAnswer((_) async => ConnectivityResult.wifi);

        // Track state changes
        bool loadingState = false;
        bool dataLoadedState = false;

        // Act with listener that monitors loading state changes
        movieProvider.addListener(() {
          if (movieProvider.isLoading) {
            loadingState = true;
          }
          if (movieProvider.movies.isNotEmpty) {
            dataLoadedState = true;
          }
        });

        // First set state to loading
        await movieProvider.fetchMovies();

        // Wait a moment to let listeners process
        await Future.delayed(const Duration(milliseconds: 10));

        // Assert
        expect(loadingState, isTrue,
            reason: 'Should have entered loading state');
        expect(dataLoadedState, isTrue, reason: 'Should have loaded data');
        expect(movieProvider.movies, equals(testMovies));
        expect(movieProvider.filteredMovies, equals(testMovies));
        expect(movieProvider.isLoading, isFalse);
        expect(movieProvider.error, isEmpty);

        verify(mockMovieService.getMovies()).called(1);
      });

      test('updates error state on failure', () async {
        // Arrange
        when(mockConnectivity.checkConnectivity())
            .thenAnswer((_) async => ConnectivityResult.wifi);
        when(mockMovieService.getMovies())
            .thenThrow(Exception('Network error'));

        // Act
        await movieProvider.fetchMovies();

        // Assert
        expect(movieProvider.movies, isEmpty);
        expect(movieProvider.isLoading, isFalse);
        expect(movieProvider.error, contains('Network error'));

        verify(mockMovieService.getMovies()).called(1);
      });
    });

    group('searchMovies', () {
      setUp(() async {
        // Pre-populate movies
        when(mockConnectivity.checkConnectivity())
            .thenAnswer((_) async => ConnectivityResult.wifi);
        when(mockMovieService.getMovies()).thenAnswer((_) async => testMovies);
        await movieProvider.fetchMovies();
        clearInteractions(mockMovieService);
      });

      test('local search filters movies correctly', () async {
        const query = 'Movie 1';

        // Don't set up API mock since our provider doesn't call the API for good local matches

        await movieProvider.searchMovies(query);

        expect(movieProvider.filteredMovies.length, 1);
        expect(movieProvider.filteredMovies[0].id, 'movie-1');
      });

      test('resets filtered movies when query is empty', () async {
        // First search with non-empty query
        await movieProvider.searchMovies('Movie 1');
        expect(movieProvider.filteredMovies.length, 1);

        // Then clear search
        await movieProvider.searchMovies('');

        expect(movieProvider.filteredMovies, equals(testMovies));
      });

      test('API search updates filtered movies on success', () async {
        const query = 'api search';
        final apiResults = [
          testMovies[0]
        ]; // Simulate API returning first movie

        when(mockMovieService.searchMovies(query))
            .thenAnswer((_) async => apiResults);

        await movieProvider.searchMovies(query);

        // Verify API was called
        verify(mockMovieService.searchMovies(query)).called(1);

        // Results should be updated with API results
        expect(movieProvider.filteredMovies, equals(apiResults));
      });

      test('keeps local results when API search fails', () async {
        const query = 'test';

        // Local search will find both test movies
        final localResults = testMovies
            .where((m) => m.title.toLowerCase().contains(query))
            .toList();

        when(mockMovieService.searchMovies(query))
            .thenThrow(Exception('API search failed'));

        await movieProvider.searchMovies(query);

        // Error should be set
        expect(movieProvider.error, contains('API search failed'));

        // Local results should be preserved
        expect(movieProvider.filteredMovies.length, 2);
        expect(movieProvider.filteredMovies, equals(localResults));

        verify(mockMovieService.searchMovies(query)).called(1);
      });
    });

    group('resetFilters', () {
      setUp(() async {
        // Pre-populate movies
        when(mockMovieService.getMovies()).thenAnswer((_) async => testMovies);
        await movieProvider.fetchMovies();
        clearInteractions(mockMovieService);
      });

      test('resets to all movies after search', () async {
        // First perform a search
        await movieProvider.searchMovies('Movie 1');
        expect(movieProvider.filteredMovies.length, 1);

        // Then reset filters
        movieProvider.resetFilters();

        expect(movieProvider.filteredMovies, equals(testMovies));
      });

      test('does nothing when no active filters', () {
        // No active filters, so this should not notify listeners
        bool notified = false;
        movieProvider.addListener(() {
          notified = true;
        });

        movieProvider.resetFilters();

        expect(notified, isFalse);
        expect(movieProvider.filteredMovies, equals(testMovies));
      });
    });

    group('getUniqueGenres', () {
      setUp(() async {
        // Pre-populate movies
        when(mockMovieService.getMovies()).thenAnswer((_) async => testMovies);
        await movieProvider.fetchMovies();
      });

      test('returns sorted list of unique genres', () {
        final genres = movieProvider.getUniqueGenres();

        expect(genres.length, 5); // Action, Adventure, Comedy, Drama, Sci-Fi
        expect(genres, contains('Action'));
        expect(genres, contains('Adventure'));
        expect(genres, contains('Comedy'));
        expect(genres, contains('Drama'));
        expect(genres, contains('Sci-Fi'));

        // Check that genres are sorted
        expect(genres,
            equals(['Action', 'Adventure', 'Comedy', 'Drama', 'Sci-Fi']));
      });
    });

    group('getMoviesByGenre', () {
      setUp(() async {
        // Pre-populate movies
        when(mockMovieService.getMovies()).thenAnswer((_) async => testMovies);
        await movieProvider.fetchMovies();
      });

      test('returns movies filtered by genre', () {
        final actionMovies = movieProvider.getMoviesByGenre('Action');

        expect(actionMovies.length, 2);
        expect(actionMovies[0].id, 'movie-1');
        expect(actionMovies[1].id, 'movie-3');

        final comedyMovies = movieProvider.getMoviesByGenre('Comedy');
        expect(comedyMovies.length, 1);
        expect(comedyMovies[0].id, 'movie-2');
      });

      test('returns empty list for non-existent genre', () {
        final result = movieProvider.getMoviesByGenre('NonExistentGenre');
        expect(result, isEmpty);
      });
    });
  });
}

/// Test-specific subclass that allows injecting mocks
class TestableMovieProvider extends MovieProvider {
  final MovieService _mockMovieService;
  final Connectivity _mockConnectivity;

  TestableMovieProvider(
      {required MovieService movieService, required Connectivity connectivity})
      : _mockMovieService = movieService,
        _mockConnectivity = connectivity,
        super();

  @override
  MovieService get movieService => _mockMovieService;

  @override
  Connectivity get connectivity => _mockConnectivity;
}
