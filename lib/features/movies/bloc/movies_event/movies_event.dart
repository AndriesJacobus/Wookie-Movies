import 'package:equatable/equatable.dart';

abstract class MoviesEvent extends Equatable {
  const MoviesEvent();

  @override
  List<Object?> get props => [];
}

class FetchMovies extends MoviesEvent {
  const FetchMovies();
}

class SearchMovies extends MoviesEvent {
  final String query;

  const SearchMovies(this.query);

  @override
  List<Object?> get props => [query];
}

class ResetFilters extends MoviesEvent {
  const ResetFilters();
}
