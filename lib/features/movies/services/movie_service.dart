import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';
import '../../../core/services/database_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class MovieService {
  static const String _baseUrl = 'https://wookie.codesubmit.io/movies';
  static const String _authToken = 'Wookie2021';

  final Map<String, String> _headers = {
    'Authorization': 'Bearer $_authToken',
  };

  final DatabaseService _databaseService = DatabaseService();
  final Connectivity _connectivity = Connectivity();

  Future<List<Movie>> getMovies() async {
    try {
      // Check for internet connectivity
      final connectivityResult = await _connectivity.checkConnectivity();
      final bool hasInternet = connectivityResult != ConnectivityResult.none;

      // Check if we have a valid cache
      final bool isCacheValid = await _databaseService.isCacheValid();

      // If we have internet, fetch fresh data
      if (hasInternet) {
        try {
          final response = await http.get(
            Uri.parse(_baseUrl),
            headers: _headers,
          );

          if (response.statusCode == 200) {
            final Map<String, dynamic> data = json.decode(response.body);
            final List<dynamic> moviesJson = data['movies'] ?? [];
            final List<Movie> movies =
                moviesJson.map((json) => Movie.fromJson(json)).toList();

            // Save to local database
            await _databaseService.saveMovies(movies);

            return movies;
          } else {
            // If API call fails, try to use cached data
            if (isCacheValid) {
              return await _databaseService.getMovies();
            }
            throw Exception('Failed to load movies: ${response.statusCode}');
          }
        } catch (e) {
          // If there's an error with the API call, try to use cached data
          if (isCacheValid) {
            return await _databaseService.getMovies();
          }
          throw Exception('Error fetching movies: $e');
        }
      }
      // If no internet, use cached data
      else {
        final cachedMovies = await _databaseService.getMovies();
        if (cachedMovies.isNotEmpty) {
          return cachedMovies;
        }
        throw Exception('No internet connection and no cached data available');
      }
    } catch (e) {
      throw Exception('Error fetching movies: $e');
    }
  }

  Future<List<Movie>> searchMovies(String query) async {
    if (query.isEmpty) return [];

    try {
      // Check for internet connectivity
      final connectivityResult = await _connectivity.checkConnectivity();
      final bool hasInternet = connectivityResult != ConnectivityResult.none;

      // If we have internet, search from API
      if (hasInternet) {
        try {
          final response = await http.get(
            Uri.parse('$_baseUrl?q=$query'),
            headers: _headers,
          );

          if (response.statusCode == 200) {
            final Map<String, dynamic> data = json.decode(response.body);
            final List<dynamic> movies = data['movies'] ?? [];
            return movies.map((json) => Movie.fromJson(json)).toList();
          } else {
            // If API call fails, try to search in cached data
            return _searchInCachedMovies(query);
          }
        } catch (e) {
          // If there's an error with the API call, try to search in cached data
          return _searchInCachedMovies(query);
        }
      }
      // If no internet, search in cached data
      else {
        return _searchInCachedMovies(query);
      }
    } catch (e) {
      throw Exception('Error searching movies: $e');
    }
  }

  // Helper method to search in cached movies
  Future<List<Movie>> _searchInCachedMovies(String query) async {
    final allMovies = await _databaseService.getMovies();
    if (allMovies.isEmpty) {
      throw Exception('No cached data available for search');
    }

    final lowercaseQuery = query.toLowerCase();
    return allMovies.where((movie) {
      return movie.title.toLowerCase().contains(lowercaseQuery) ||
          movie.cast
              .any((actor) => actor.toLowerCase().contains(lowercaseQuery)) ||
          movie.director.any(
              (director) => director.toLowerCase().contains(lowercaseQuery));
    }).toList();
  }

  // Get a single movie by ID with offline support
  Future<Movie> getMovieById(String id) async {
    try {
      // First try to get from local cache
      final cachedMovie = await _databaseService.getMovie(id);
      if (cachedMovie != null) {
        return cachedMovie;
      }

      // If not in cache, check connectivity
      final connectivityResult = await _connectivity.checkConnectivity();
      final bool hasInternet = connectivityResult != ConnectivityResult.none;

      if (!hasInternet) {
        throw Exception('Movie not found in cache and no internet connection');
      }

      // Fetch all movies and find the one with matching ID
      final allMovies = await getMovies();
      final movie = allMovies.firstWhere(
        (movie) => movie.id == id,
        orElse: () => throw Exception('Movie not found'),
      );

      return movie;
    } catch (e) {
      throw Exception('Error fetching movie: $e');
    }
  }
}
