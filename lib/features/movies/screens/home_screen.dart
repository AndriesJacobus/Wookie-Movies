import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/movies_bloc/movies_bloc.dart';
import '../bloc/movies_event/movies_event.dart';
import '../bloc/movies_state/movies_state.dart';
import '../widgets/genre_movie_list.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/animations/animated_container_widget.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/error_message.dart';
import '../../../shared/utils/debouncer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final _debouncer = Debouncer();
  bool _isScrolled = false;
  late AnimationController _fadeAnimationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(() {
      setState(() {
        _isScrolled = _scrollController.offset > 0;
      });
    });

    // Initialize fade animation controller
    _fadeAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _fadeAnimationController,
      curve: Curves.easeIn,
    );

    _fadeAnimationController.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reset any filtering when returning to home screen
    if (mounted) {
      context.read<MoviesBloc>().add(const ResetFilters());
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _debouncer.dispose();
    _fadeAnimationController.dispose();
    super.dispose();
  }

  void _openSearchScreen([String? initialQuery]) {
    showSearch(
      context: context,
      delegate: MovieSearchDelegate(initialQuery: initialQuery ?? ''),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<MoviesBloc, MoviesState>(
        builder: (context, state) {
          if (state is MoviesLoading) {
            return const LoadingIndicator();
          }

          if (state is MoviesError) {
            return ErrorMessage(
              message: state.message,
              onRetry: () =>
                  context.read<MoviesBloc>().add(const FetchMovies()),
            );
          }

          if (state is MoviesLoaded) {
            final genres = context.read<MoviesBloc>().getUniqueGenres();

            return CustomScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverAppBar(
                  expandedHeight: 100,
                  floating: true,
                  pinned: true,
                  snap: false,
                  elevation: _isScrolled ? 4 : 0,
                  backgroundColor: _isScrolled
                      ? const Color(0xFF8B4513)
                      : Colors.transparent,
                  actions: _isScrolled
                      ? [
                          IconButton(
                            icon: const Icon(Icons.search),
                            color: Colors.white,
                            onPressed: () => _openSearchScreen(),
                          ),
                        ]
                      : [],
                  flexibleSpace: FlexibleSpaceBar(
                    title: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 300),
                      style: TextStyle(
                        fontSize: _isScrolled ? 20 : 30,
                        color: _isScrolled
                            ? Colors.white
                            : const Color(0xFF8B4513),
                        fontWeight: FontWeight.bold,
                      ),
                      child: const Text('Wookie Movies'),
                    ),
                    centerTitle: _isScrolled,
                    titlePadding: EdgeInsets.only(
                      bottom: 16,
                      top: _isScrolled ? 0 : 20,
                      left: _isScrolled ? 0 : 20,
                    ),
                  ),
                ),
                if (!_isScrolled)
                  SliverToBoxAdapter(
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.2),
                          end: Offset.zero,
                        ).animate(_fadeAnimation),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Search movies...',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () {
                                        _searchController.clear();
                                        context
                                            .read<MoviesBloc>()
                                            .add(const SearchMovies(''));
                                      },
                                    )
                                  : null,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              filled: true,
                              fillColor: Colors.grey.shade200,
                            ),
                            // Don't auto-open search screen on tap
                            // Let user type at least 2 characters first
                            onChanged: (query) {
                              setState(
                                  () {}); // Update for suffixIcon visibility

                              // Open search screen when at least 2 characters are typed
                              if (query.length >= 2) {
                                // Use Future.microtask to ensure the UI updates properly
                                Future.microtask(() {
                                  if (mounted) {
                                    _openSearchScreen(query);
                                    // Clear the text field after navigation to prevent reopening
                                    // when returning to the home screen
                                    _searchController.clear();
                                  }
                                });
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: const Padding(
                      padding: EdgeInsets.only(left: 16, bottom: 8, top: 8),
                      child: Text(
                        'Browse By Genre',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final genre = genres[index];
                      final moviesInGenre =
                          context.read<MoviesBloc>().getMoviesByGenre(genre);

                      // Add delay to create a cascading effect in the animations
                      return AnimatedContainerWidget(
                        duration: const Duration(milliseconds: 600),
                        animateOnInit: true,
                        child: GenreMovieList(
                          genre: genre,
                          movies: moviesInGenre,
                        ),
                      );
                    },
                    childCount: genres.length,
                  ),
                ),
                // Add some bottom padding
                const SliverToBoxAdapter(
                  child: SizedBox(height: 30),
                ),
              ],
            );
          }

          // Initial state or unknown state
          return const Center(
            child: Text('No movies available'),
          );
        },
      ),
    );
  }
}
