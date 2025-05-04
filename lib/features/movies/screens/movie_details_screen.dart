import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/movie.dart';
import '../bloc/movies_bloc/movie_detail_bloc.dart';
import '../bloc/movies_event/movie_detail_event.dart';
import '../bloc/movies_state/movie_detail_state.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/error_message.dart';
import '../widgets/animations/crawling_text.dart';
import 'package:intl/intl.dart';

class MovieDetailsScreen extends StatefulWidget {
  final Movie movie;
  final String heroTag;

  const MovieDetailsScreen({
    super.key,
    required this.movie,
    required this.heroTag,
  });

  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen>
    with SingleTickerProviderStateMixin {
  bool _showCrawlingText = false;
  late AnimationController _animationController;
  late Animation<double> _fadeInAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeInAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          MovieDetailBloc()..add(LoadMovieDetail(widget.movie)),
      child: BlocBuilder<MovieDetailBloc, MovieDetailState>(
        builder: (context, state) {
          if (state is MovieDetailLoading) {
            return const Scaffold(
              body: LoadingIndicator(),
            );
          }

          if (state is MovieDetailError) {
            return Scaffold(
              appBar: AppBar(),
              body: ErrorMessage(
                message: state.message,
                onRetry: () => context
                    .read<MovieDetailBloc>()
                    .add(LoadMovieDetail(widget.movie)),
              ),
            );
          }

          if (state is MovieDetailLoaded) {
            final movieData = state.movie;
            return Scaffold(
              body: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverAppBar(
                    expandedHeight: 200,
                    pinned: true,
                    flexibleSpace: FlexibleSpaceBar(
                      background: Hero(
                        // Use the passed heroTag to match with the tag from MovieCard
                        tag: widget.heroTag,
                        child: CachedNetworkImage(
                          imageUrl: movieData.backdrop,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: Colors.grey[300],
                            child: const Center(
                                child: CircularProgressIndicator()),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: Colors.grey[300],
                            child: const Icon(Icons.error),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: FadeTransition(
                      opacity: _fadeInAnimation,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title and classification in the same row
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Text(
                                    movieData.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 32,
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        Theme.of(context).colorScheme.secondary,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    movieData.classification,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                RatingBar.builder(
                                  initialRating: movieData.imdbRating / 2,
                                  minRating: 0,
                                  direction: Axis.horizontal,
                                  allowHalfRating: true,
                                  itemCount: 5,
                                  itemSize: 20,
                                  ignoreGestures: true,
                                  itemBuilder: (context, _) => const Icon(
                                    Icons.star,
                                    color: Colors.amber,
                                  ),
                                  onRatingUpdate: (rating) {},
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '(${movieData.imdbRating}/10)',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Released: ${DateFormat('MMMM d, y').format(movieData.releasedOn)}',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Length: ${movieData.length}',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "${movieData.director.length > 1 ? 'Directors' : 'Director'}: ${movieData.director.join(', ')}",
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Cast',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: movieData.cast
                                  .map((actor) => Chip(
                                        label: Text(actor),
                                        backgroundColor: Theme.of(context)
                                            .colorScheme
                                            .surfaceVariant,
                                        side: BorderSide.none,
                                      ))
                                  .toList(),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Overview',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),

                            // Toggle between normal text and crawling text
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _showCrawlingText = !_showCrawlingText;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color:
                                        Theme.of(context).colorScheme.secondary,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _showCrawlingText
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                      size: 16,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _showCrawlingText
                                          ? 'Show Normal Text'
                                          : 'Show Star Wars Style',
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .secondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Show either the normal text or the crawling text animation
                            _showCrawlingText
                                ? SizedBox(
                                    height: 300,
                                    child: CrawlingTextAnimation(
                                      text: movieData.overview,
                                      duration: const Duration(seconds: 60),
                                      onAnimationComplete: () {
                                        setState(() {
                                          _showCrawlingText = false;
                                        });
                                      },
                                    ),
                                  )
                                : Text(
                                    movieData.overview,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),

                            const SizedBox(height: 16),
                            Text(
                              'Genres',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: movieData.genres
                                  .map((genre) => Chip(
                                        label: Text(genre),
                                        backgroundColor: Theme.of(context)
                                            .colorScheme
                                            .primaryContainer,
                                        side: BorderSide.none,
                                      ))
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          // Default state (Initial)
          return Scaffold(
            appBar: AppBar(title: const Text('Movie Details')),
            body: const Center(child: Text('Loading movie details...')),
          );
        },
      ),
    );
  }
}
