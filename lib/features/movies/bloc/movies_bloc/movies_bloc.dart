import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wookie_movies/features/movies/models/movie.dart';
import '../../repositories/movie_repository.dart';
import '../movies_event/movies_event.dart';
import '../movies_state/movies_state.dart';

class MoviesBloc extends Bloc<MoviesEvent, MoviesState> {
  final MovieRepository _movieRepository;

  MoviesBloc({MovieRepository? movieRepository})
      : _movieRepository = movieRepository ?? MovieRepository(),
        super(const MoviesInitial()) {
    on<FetchMovies>(_onFetchMovies);
    on<SearchMovies>(_onSearchMovies);
    on<ResetFilters>(_onResetFilters);
  }

  Future<void> _onFetchMovies(
    FetchMovies event,
    Emitter<MoviesState> emit,
  ) async {
    emit(const MoviesLoading());
    try {
      final movies = await _movieRepository.getMovies();
      emit(MoviesLoaded(
        allMovies: movies,
        filteredMovies: movies,
      ));
    } catch (e) {
      emit(MoviesError(e.toString()));
    }
  }

  Future<void> _onSearchMovies(
    SearchMovies event,
    Emitter<MoviesState> emit,
  ) async {
    final query = event.query;

    // Only process if we're in a loaded state
    if (state is! MoviesLoaded) return;

    final currentState = state as MoviesLoaded;

    if (query.isEmpty) {
      emit(currentState.copyWith(
        filteredMovies: currentState.allMovies,
        searchQuery: '',
      ));
      return;
    }

    // First do a local filter to show immediate results
    final localResults = _movieRepository.filterMovies(
      movies: currentState.allMovies,
      query: query,
    );

    // Update with local results first
    emit(currentState.copyWith(
      filteredMovies: localResults,
      searchQuery: query,
    ));

    try {
      // Then try to get API results
      final results = await _movieRepository.searchMovies(query);
      if (results.isNotEmpty) {
        emit(currentState.copyWith(
          filteredMovies: results,
          searchQuery: query,
        ));
      }
    } catch (e) {
      // If API search fails, keep showing local results but report error
      emit(MoviesError('Network search failed: ${e.toString()}'));
      // Revert back to local results with search query
      emit(currentState.copyWith(
        filteredMovies: localResults,
        searchQuery: query,
      ));
    }
  }

  void _onResetFilters(
    ResetFilters event,
    Emitter<MoviesState> emit,
  ) {
    // Only process if we're in a loaded state
    if (state is! MoviesLoaded) return;

    final currentState = state as MoviesLoaded;

    // Check if there are active filters before resetting
    if (currentState.searchQuery.isNotEmpty ||
        currentState.filteredMovies.length != currentState.allMovies.length) {
      emit(currentState.copyWith(
        filteredMovies: currentState.allMovies,
        searchQuery: '',
      ));
    }
  }

  // Helper methods that can be used by UI components
  List<String> getUniqueGenres() {
    if (state is! MoviesLoaded) return [];

    final MoviesLoaded currentState = state as MoviesLoaded;
    final Set<String> genres = {};

    for (var movie in currentState.allMovies) {
      genres.addAll(movie.genres);
    }

    return genres.toList()..sort();
  }

  List<Movie> getMoviesByGenre(String genre) {
    if (state is! MoviesLoaded) return [];

    final MoviesLoaded currentState = state as MoviesLoaded;
    return _movieRepository.filterMovies(
      movies: currentState.allMovies,
      genre: genre,
    );
  }
}
