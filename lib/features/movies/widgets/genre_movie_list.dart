import 'package:flutter/material.dart';
import '../models/movie.dart';
import 'movie_card.dart';
import 'animations/staggered_list_animation.dart';
import 'animations/animated_container_widget.dart';

class GenreMovieList extends StatelessWidget {
  final String genre;
  final List<Movie> movies;

  const GenreMovieList({
    super.key,
    required this.genre,
    required this.movies,
  });

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainerWidget(
          padding: const EdgeInsets.only(
              left: 16.0, right: 16.0, top: 16.0, bottom: 8.0),
          alignment: Alignment.centerLeft,
          child: Text(
            genre,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
            textAlign: TextAlign.left,
          ),
        ),
        SizedBox(
          height: 240,
          child: StaggeredListAnimation(
            scrollDirection: Axis.horizontal,
            delay: const Duration(milliseconds: 80),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            itemCount: movies.length,
            itemBuilder: (context, index) {
              // Pass index and genre to create unique hero tags
              return MovieCard(
                movie: movies[index],
                index: index,
                genreContext: genre,
              );
            },
          ),
        ),
      ],
    );
  }
}
