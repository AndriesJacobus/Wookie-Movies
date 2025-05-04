import 'package:equatable/equatable.dart';
import '../../models/movie.dart';

abstract class MoviesState extends Equatable {
  const MoviesState();

  @override
  List<Object?> get props => [];
}

class MoviesInitial extends MoviesState {
  const MoviesInitial();
}

class MoviesLoading extends MoviesState {
  const MoviesLoading();
}

class MoviesLoaded extends MoviesState {
  final List<Movie> allMovies;
  final List<Movie> filteredMovies;
  final String searchQuery;

  const MoviesLoaded({
    required this.allMovies,
    required this.filteredMovies,
    this.searchQuery = '',
  });

  @override
  List<Object?> get props => [allMovies, filteredMovies, searchQuery];

  MoviesLoaded copyWith({
    List<Movie>? allMovies,
    List<Movie>? filteredMovies,
    String? searchQuery,
  }) {
    return MoviesLoaded(
      allMovies: allMovies ?? this.allMovies,
      filteredMovies: filteredMovies ?? this.filteredMovies,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class MoviesError extends MoviesState {
  final String message;

  const MoviesError(this.message);

  @override
  List<Object?> get props => [message];
}
