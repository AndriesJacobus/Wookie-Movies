import '../models/movie.dart';
import '../services/movie_service.dart';

/// Repository that manages movie data operations.
///
/// This class serves as an intermediary between data sources (API, local storage)
/// and the BLoC layer, providing a clean API for data operations.
class MovieRepository {
  final MovieService _movieService;

  MovieRepository({MovieService? movieService})
      : _movieService = movieService ?? MovieService();

  /// Fetches all movies from the API.
  Future<List<Movie>> getMovies() async {
    try {
      return await _movieService.getMovies();
    } catch (e) {
      // Repository layer can add additional error handling or transformation
      // before propagating errors to the BLoC layer
      throw Exception('Failed to fetch movies: $e');
    }
  }

  /// Searches for movies matching the query.
  Future<List<Movie>> searchMovies(String query) async {
    if (query.isEmpty) return [];

    try {
      return await _movieService.searchMovies(query);
    } catch (e) {
      throw Exception('Failed to search movies: $e');
    }
  }

  /// Filters movies locally by the given criteria.
  List<Movie> filterMovies({
    required List<Movie> movies,
    String? query,
    String? genre,
  }) {
    List<Movie> filteredMovies = movies;

    if (query != null && query.isNotEmpty) {
      final lowercaseQuery = query.toLowerCase();
      filteredMovies = filteredMovies
          .where((movie) =>
              movie.title.toLowerCase().contains(lowercaseQuery) ||
              movie.director
                  .join(', ')
                  .toLowerCase()
                  .contains(lowercaseQuery) ||
              movie.cast
                  .any((actor) => actor.toLowerCase().contains(lowercaseQuery)))
          .toList();
    }

    if (genre != null && genre.isNotEmpty) {
      filteredMovies = filteredMovies
          .where((movie) => movie.genres.contains(genre))
          .toList();
    }

    return filteredMovies;
  }
}
