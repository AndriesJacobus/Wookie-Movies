import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:wookie_movies/features/movies/bloc/movies_bloc/movies_bloc.dart';
import 'package:wookie_movies/features/movies/bloc/movies_event/movies_event.dart';
import 'package:wookie_movies/features/movies/bloc/movies_state/movies_state.dart';
import 'package:wookie_movies/features/movies/models/movie.dart';
import 'package:wookie_movies/features/movies/repositories/movie_repository.dart';
import 'package:bloc_test/bloc_test.dart';

@GenerateMocks([MovieRepository])
import 'movies_bloc_test.mocks.dart';

void main() {
  late MockMovieRepository mockMovieRepository;
  late MoviesBloc moviesBloc;

  setUp(() {
    mockMovieRepository = MockMovieRepository();
    moviesBloc = MoviesBloc(movieRepository: mockMovieRepository);
  });

  tearDown(() {
    moviesBloc.close();
  });

  group('MoviesBloc', () {
    final List<Movie> testMovies = [
      Movie(
        id: '1',
        title: 'Test Movie 1',
        backdrop: 'backdrop1',
        poster: 'poster1',
        overview: 'Overview 1',
        imdbRating: 8.0,
        releasedOn: DateTime(2020),
        length: '120min',
        director: ['Director 1'],
        cast: ['Actor 1', 'Actor 2'],
        genres: ['Action', 'Drama'],
        classification: 'PG-13',
        slug: 'test-movie-1',
      ),
      Movie(
        id: '2',
        title: 'Test Movie 2',
        backdrop: 'backdrop2',
        poster: 'poster2',
        overview: 'Overview 2',
        imdbRating: 7.5,
        releasedOn: DateTime(2021),
        length: '110min',
        director: ['Director 2'],
        cast: ['Actor 3', 'Actor 4'],
        genres: ['Comedy', 'Family'],
        classification: 'G',
        slug: 'test-movie-2',
      ),
    ];

    test('initial state is MoviesInitial', () {
      expect(moviesBloc.state, isA<MoviesInitial>());
    });

    blocTest<MoviesBloc, MoviesState>(
      'emits [MoviesLoading, MoviesLoaded] when FetchMovies is added',
      build: () {
        when(mockMovieRepository.getMovies())
            .thenAnswer((_) async => testMovies);
        return moviesBloc;
      },
      act: (bloc) => bloc.add(const FetchMovies()),
      expect: () => [
        isA<MoviesLoading>(),
        isA<MoviesLoaded>().having(
            (state) => state.allMovies, 'allMovies', equals(testMovies)),
      ],
      verify: (_) {
        verify(mockMovieRepository.getMovies()).called(1);
      },
    );

    blocTest<MoviesBloc, MoviesState>(
      'emits [MoviesLoading, MoviesError] when FetchMovies fails',
      build: () {
        when(mockMovieRepository.getMovies())
            .thenThrow(Exception('Network error'));
        return moviesBloc;
      },
      act: (bloc) => bloc.add(const FetchMovies()),
      expect: () => [
        isA<MoviesLoading>(),
        isA<MoviesError>().having((state) => state.message, 'error message',
            contains('Network error')),
      ],
    );

    blocTest<MoviesBloc, MoviesState>(
      'emits updated state with filtered movies when SearchMovies is added',
      build: () {
        // Start with a loaded state
        when(mockMovieRepository.filterMovies(
          movies: testMovies,
          query: 'Test',
        )).thenReturn([testMovies[0]]);

        when(mockMovieRepository.searchMovies('Test'))
            .thenAnswer((_) async => [testMovies[0]]);

        return MoviesBloc(movieRepository: mockMovieRepository)
          ..emit(MoviesLoaded(
            allMovies: testMovies,
            filteredMovies: testMovies,
          ));
      },
      act: (bloc) => bloc.add(const SearchMovies('Test')),
      expect: () => [
        // The implementation emits a single state with both filteredMovies and searchQuery updated
        isA<MoviesLoaded>()
            .having((state) => state.filteredMovies, 'filteredMovies',
                equals([testMovies[0]]))
            .having(
                (state) => state.searchQuery, 'searchQuery', equals('Test')),
        // Then it may emit a second state after the API call (depending on mock setup)
      ],
      verify: (_) {
        verify(mockMovieRepository.filterMovies(
          movies: testMovies,
          query: 'Test',
        )).called(1);
        verify(mockMovieRepository.searchMovies('Test')).called(1);
      },
    );

    blocTest<MoviesBloc, MoviesState>(
      'emits state with all movies when ResetFilters is added',
      build: () {
        // Start with a filtered state
        return MoviesBloc(movieRepository: mockMovieRepository)
          ..emit(MoviesLoaded(
            allMovies: testMovies,
            filteredMovies: [testMovies[0]],
            searchQuery: 'Test',
          ));
      },
      act: (bloc) => bloc.add(const ResetFilters()),
      expect: () => [
        isA<MoviesLoaded>()
            .having((state) => state.filteredMovies, 'filteredMovies',
                equals(testMovies))
            .having((state) => state.searchQuery, 'searchQuery', equals('')),
      ],
    );

    test('getUniqueGenres returns sorted unique genres from all movies', () {
      // Set the state to a loaded state with test movies
      moviesBloc.emit(MoviesLoaded(
        allMovies: testMovies,
        filteredMovies: testMovies,
      ));

      final genres = moviesBloc.getUniqueGenres();
      expect(genres, equals(['Action', 'Comedy', 'Drama', 'Family']));
    });

    test('getMoviesByGenre filters movies by genre', () {
      // Set the state to a loaded state with test movies
      moviesBloc.emit(MoviesLoaded(
        allMovies: testMovies,
        filteredMovies: testMovies,
      ));

      when(mockMovieRepository.filterMovies(
        movies: testMovies,
        genre: 'Action',
      )).thenReturn([testMovies[0]]);

      final filteredMovies = moviesBloc.getMoviesByGenre('Action');
      expect(filteredMovies, equals([testMovies[0]]));

      verify(mockMovieRepository.filterMovies(
        movies: testMovies,
        genre: 'Action',
      )).called(1);
    });
  });
}
