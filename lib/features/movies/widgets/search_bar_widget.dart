import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/movies_bloc/movies_bloc.dart';
import '../bloc/movies_event/movies_event.dart';
import '../bloc/movies_state/movies_state.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/error_message.dart';
import '../../../shared/utils/debouncer.dart';
import 'movie_card.dart';

class MovieSearchDelegate extends SearchDelegate<String> {
  final _debouncer = Debouncer();
  final String initialQuery;

  MovieSearchDelegate({this.initialQuery = ''}) {
    query = initialQuery;

    // Immediate search when initialQuery is provided and has at least 2 characters
    if (initialQuery.length >= 2) {
      _triggerInitialSearch = true;
    }

    // Force update search field to display the initial query
    Future.microtask(() {
      if (initialQuery.isNotEmpty) {
        // This ensures the search field text is properly updated
        query = initialQuery;
      }
    });
  }

  // Flag to indicate we should trigger a search immediately
  bool _triggerInitialSearch = false;

  @override
  void dispose() {
    _debouncer.dispose();
    super.dispose();
  }

  @override
  ThemeData appBarTheme(BuildContext context) {
    final theme = Theme.of(context);
    return theme.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: theme.colorScheme.surface,
        iconTheme: IconThemeData(color: theme.colorScheme.onSurface),
        actionsIconTheme: IconThemeData(color: theme.colorScheme.onSurface),
        titleTextStyle: TextStyle(
          color: theme.colorScheme.onSurface,
          fontSize: 18,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: InputBorder.none,
        hintStyle: TextStyle(color: theme.hintColor),
      ),
    );
  }

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            query = '';
            showSuggestions(context);
          },
        )
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    // If we have a flag to trigger immediate search, show results directly
    if (_triggerInitialSearch) {
      _triggerInitialSearch = false; // Reset the flag
      // Force immediate search for the initial query
      if (query.length >= 2) {
        return _buildSearchResults(context);
      }
    }

    // Otherwise, show default suggestions or conduct search when query length is >= 2
    if (query.length >= 2) {
      return _buildSearchResults(context);
    }

    // Show placeholder when query is too short
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.movie_outlined,
            size: 64,
            color: Theme.of(context).hintColor,
          ),
          const SizedBox(height: 16),
          Text(
            query.isEmpty
                ? 'Enter a movie title to search'
                : 'Type at least 2 characters to search',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).hintColor,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(BuildContext context) {
    if (query.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.movie_outlined,
              size: 64,
              color: Theme.of(context).hintColor,
            ),
            const SizedBox(height: 16),
            Text(
              'Enter a movie title to search',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).hintColor,
                  ),
            ),
          ],
        ),
      );
    }

    return _DebouncedSearchResults(
      query: query,
      debouncer: _debouncer,
    );
  }

  @override
  String get searchFieldLabel => 'Search movies...';
}

class _DebouncedSearchResults extends StatefulWidget {
  final String query;
  final Debouncer debouncer;

  const _DebouncedSearchResults({
    required this.query,
    required this.debouncer,
  });

  @override
  State<_DebouncedSearchResults> createState() =>
      _DebouncedSearchResultsState();
}

class _DebouncedSearchResultsState extends State<_DebouncedSearchResults> {
  @override
  void initState() {
    super.initState();
    _performSearch();
  }

  @override
  void didUpdateWidget(_DebouncedSearchResults oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query) {
      _performSearch();
    }
  }

  void _performSearch() {
    final moviesBloc = context.read<MoviesBloc>();
    widget.debouncer.run(() {
      if (mounted) {
        moviesBloc.add(SearchMovies(widget.query));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MoviesBloc, MoviesState>(
      builder: (context, state) {
        if (state is MoviesLoading) {
          return const LoadingIndicator();
        }

        if (state is MoviesError) {
          return ErrorMessage(
            message: state.message,
            onRetry: _performSearch,
          );
        }

        if (state is MoviesLoaded) {
          final movies = state.filteredMovies;
          if (movies.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 64,
                    color: Theme.of(context).hintColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No movies found matching "${widget.query}"',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).hintColor,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 3,
              childAspectRatio: 0.6,
              crossAxisSpacing: 8,
              mainAxisSpacing: 16,
            ),
            itemCount: movies.length,
            itemBuilder: (context, index) {
              return MovieCard(
                movie: movies[index],
                index: index,
                genreContext: 'search',
              );
            },
          );
        }

        // Handle initial or unknown state
        return const SizedBox.shrink();
      },
    );
  }
}
