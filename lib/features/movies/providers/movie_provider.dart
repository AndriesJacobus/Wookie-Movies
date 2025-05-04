import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/movie.dart';
import '../services/movie_service.dart';

class MovieProvider with ChangeNotifier {
  final MovieService _movieService = MovieService();
  final Connectivity _connectivity = Connectivity();
  List<Movie> _movies = [];
  List<Movie> _filteredMovies = [];
  bool _isLoading = false;
  String _error = '';
  String _searchQuery = '';

  // Getters for state
  List<Movie> get movies => _movies;
  List<Movie> get filteredMovies => _filteredMovies;
  bool get isLoading => _isLoading;
  String get error => _error;

  // Protected getters for testing
  MovieService get movieService => _movieService;
  Connectivity get connectivity => _connectivity;

  void _setState({
    List<Movie>? movies,
    List<Movie>? filteredMovies,
    bool? isLoading,
    String? error,
    String? searchQuery,
  }) {
    bool hasChanges = false;

    if (movies != null && movies != _movies) {
      _movies = movies;
      hasChanges = true;
    }

    if (filteredMovies != null && filteredMovies != _filteredMovies) {
      _filteredMovies = filteredMovies;
      hasChanges = true;
    }

    if (isLoading != null && isLoading != _isLoading) {
      _isLoading = isLoading;
      hasChanges = true;
    }

    if (error != null && error != _error) {
      _error = error;
      hasChanges = true;
    }

    if (searchQuery != null && searchQuery != _searchQuery) {
      _searchQuery = searchQuery;
      hasChanges = true;
    }

    if (hasChanges) {
      notifyListeners();
    }
  }

  Future<void> fetchMovies() async {
    _setState(isLoading: true, error: '');
    try {
      final fetchedMovies = await movieService.getMovies();
      _setState(
        movies: fetchedMovies,
        filteredMovies: fetchedMovies,
        isLoading: false,
      );
    } catch (e) {
      _setState(
        error: e.toString(),
        isLoading: false,
      );
    }
  }

  Future<void> searchMovies(String query) async {
    _setState(searchQuery: query);

    if (query.isEmpty) {
      _setState(filteredMovies: _movies);
      return;
    }

    // First do a local filter to show immediate results
    final lowercaseQuery = query.toLowerCase();
    final localResults = _movies
        .where((movie) =>
            movie.title.toLowerCase().contains(lowercaseQuery) ||
            movie.director.join(', ').toLowerCase().contains(lowercaseQuery) ||
            movie.cast
                .any((actor) => actor.toLowerCase().contains(lowercaseQuery)))
        .toList();

    _setState(filteredMovies: localResults);

    try {
      final results = await movieService.searchMovies(query);
      if (results.isNotEmpty) {
        _setState(filteredMovies: results);
      }
    } catch (e) {
      // If API search fails, keep showing local results
      _setState(error: 'Network search failed: $e');
    }
  }

  /// Resets any filtering and shows all movies on the home screen
  void resetFilters() {
    // Only reset if there's an active search query
    if (_searchQuery.isNotEmpty || _filteredMovies.length != _movies.length) {
      _setState(filteredMovies: _movies, searchQuery: '', error: '');
    }
  }

  List<String> getUniqueGenres() {
    // Always use the full movie list for the home screen
    final Set<String> genres = {};
    for (var movie in _movies) {
      genres.addAll(movie.genres);
    }
    return genres.toList()..sort();
  }

  List<Movie> getMoviesByGenre(String genre) {
    // Always use the full movie list for the home screen
    return _movies.where((movie) => movie.genres.contains(genre)).toList();
  }
}
