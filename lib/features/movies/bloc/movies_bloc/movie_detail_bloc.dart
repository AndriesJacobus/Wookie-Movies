import 'package:flutter_bloc/flutter_bloc.dart';
import '../movies_event/movie_detail_event.dart';
import '../movies_state/movie_detail_state.dart';

class MovieDetailBloc extends Bloc<MovieDetailEvent, MovieDetailState> {
  MovieDetailBloc() : super(const MovieDetailInitial()) {
    on<LoadMovieDetail>(_onLoadMovieDetail);
  }

  void _onLoadMovieDetail(
    LoadMovieDetail event,
    Emitter<MovieDetailState> emit,
  ) {
    emit(const MovieDetailLoading());
    try {
      // We already have the movie data from the event
      // In a real-world scenario, you might want to fetch additional details
      // about the movie from an API here
      emit(MovieDetailLoaded(event.movie));
    } catch (e) {
      emit(MovieDetailError(e.toString()));
    }
  }
}
