import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wookie_movies/features/movies/bloc/movies_bloc/movie_detail_bloc.dart';
import 'package:wookie_movies/features/movies/bloc/movies_event/movie_detail_event.dart';
import 'package:wookie_movies/features/movies/bloc/movies_state/movie_detail_state.dart';
import 'package:wookie_movies/features/movies/models/movie.dart';

void main() {
  late MovieDetailBloc movieDetailBloc;

  setUp(() {
    movieDetailBloc = MovieDetailBloc();
  });

  tearDown(() {
    movieDetailBloc.close();
  });

  group('MovieDetailBloc', () {
    final testMovie = Movie(
      id: 'test-id-1',
      title: 'Test Movie 1',
      backdrop: 'https://example.com/backdrop1.jpg',
      poster: 'https://example.com/poster1.jpg',
      overview: 'Overview 1',
      classification: 'PG-13',
      imdbRating: 7.5,
      length: '120m',
      releasedOn: DateTime(2023, 1, 1),
      slug: 'test-movie-1',
      cast: ['Actor 1', 'Actor 2'],
      director: ['Director 1'],
      genres: ['Action', 'Adventure'],
    );

    test('initial state is MovieDetailInitial', () {
      expect(movieDetailBloc.state, isA<MovieDetailInitial>());
    });

    blocTest<MovieDetailBloc, MovieDetailState>(
      'emits [MovieDetailLoading, MovieDetailLoaded] when LoadMovieDetail is added',
      build: () => movieDetailBloc,
      act: (bloc) => bloc.add(LoadMovieDetail(testMovie)),
      expect: () => [
        const MovieDetailLoading(),
        MovieDetailLoaded(testMovie),
      ],
    );
  });
}
