import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:wookie_movies/features/movies/models/movie.dart';
import 'package:wookie_movies/features/movies/repositories/movie_repository.dart';
import 'package:wookie_movies/features/movies/services/movie_service.dart';

import 'movie_repository_test.mocks.dart';

@GenerateMocks([MovieService])
void main() {
  late MockMovieService mockMovieService;
  late MovieRepository movieRepository;

  setUp(() {
    mockMovieService = MockMovieService();
    movieRepository = MovieRepository(movieService: mockMovieService);
  });

  final testMovies = [
    Movie(
      id: 'movie-1',
      title: 'Test Movie 1',
      backdrop: 'backdrop-url-1',
      poster: 'poster-url-1',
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
      classification: 'PG-13',
      imdbRating: 7.5,
      length: '110m',
      releasedOn: DateTime(2023, 2, 1),
      slug: 'test-movie-2',
      cast: ['Actor 3', 'Actor 4'],
      director: ['Director 2'],
      genres: ['Drama', 'Comedy'],
    ),
  ];

  group('MovieRepository', () {
    test('getMovies returns movies from service', () async {
      when(mockMovieService.getMovies()).thenAnswer((_) async => testMovies);

      final result = await movieRepository.getMovies();

      expect(result, testMovies);
      verify(mockMovieService.getMovies()).called(1);
    });

    test('searchMovies delegates to movie service', () async {
      final query = 'test';
      when(mockMovieService.searchMovies(query))
          .thenAnswer((_) async => [testMovies[0]]);

      final result = await movieRepository.searchMovies(query);

      expect(result, [testMovies[0]]);
      verify(mockMovieService.searchMovies(query)).called(1);
    });

    test('filterMovies filters by query', () {
      final result = movieRepository.filterMovies(
        movies: testMovies,
        query: 'Test Movie 1',
      );

      expect(result.length, 1);
      expect(result.first.id, 'movie-1');
    });

    test('filterMovies filters by genre', () {
      final result = movieRepository.filterMovies(
        movies: testMovies,
        genre: 'Action',
      );

      expect(result.length, 1);
      expect(result.first.id, 'movie-1');
    });

    test('filterMovies returns all movies when no filters applied', () {
      final result = movieRepository.filterMovies(movies: testMovies);

      expect(result.length, 2);
    });
  });
}
