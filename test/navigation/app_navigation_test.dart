import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:wookie_movies/features/movies/bloc/movies_bloc/movies_bloc.dart';
import 'package:wookie_movies/features/movies/bloc/movies_bloc/movie_detail_bloc.dart';
import 'package:wookie_movies/features/movies/bloc/movies_state/movies_state.dart';
import 'package:wookie_movies/features/movies/bloc/movies_state/movie_detail_state.dart';
import 'package:wookie_movies/features/movies/models/movie.dart';
import 'package:wookie_movies/features/movies/screens/home_screen.dart';
import 'package:wookie_movies/features/movies/screens/movie_details_screen.dart';
import 'package:wookie_movies/features/movies/widgets/movie_card.dart';
import '../screens/movie_details_screen_test.mocks.dart';
import '../widgets/search_bar_widget_test.mocks.dart';

@GenerateMocks([MoviesBloc, MovieDetailBloc])
void main() {
  late MockMoviesBloc mockMoviesBloc;
  late MockMovieDetailBloc mockMovieDetailBloc;
  late StreamController<MoviesState> moviesStreamController;
  late StreamController<MovieDetailState> detailStreamController;

  setUp(() {
    mockMoviesBloc = MockMoviesBloc();
    mockMovieDetailBloc = MockMovieDetailBloc();

    // Create broadcast StreamControllers for multiple listeners
    moviesStreamController = StreamController<MoviesState>.broadcast();
    detailStreamController = StreamController<MovieDetailState>.broadcast();

    // Set up the stream property for both blocs
    when(mockMoviesBloc.stream)
        .thenAnswer((_) => moviesStreamController.stream);
    when(mockMovieDetailBloc.stream)
        .thenAnswer((_) => detailStreamController.stream);
  });

  tearDown(() {
    moviesStreamController.close();
    detailStreamController.close();
  });

  final testMovies = [
    Movie(
      id: 'test-id-1',
      title: 'Test Movie 1',
      backdrop: 'https://example.com/backdrop1.jpg',
      poster: 'https://example.com/poster1.jpg',
      overview: 'Overview 1',
      classification: 'PG-13',
      imdbRating: 7.5,
      length: '120m',
      releasedOn: DateTime(2023, 1, 1),
      slug: 'test-movie-1',
      cast: ['Actor 1', 'Actor 2'],
      director: ['Director 1'],
      genres: ['Action', 'Adventure'],
    ),
    Movie(
      id: 'test-id-2',
      title: 'Test Movie 2',
      backdrop: 'https://example.com/backdrop2.jpg',
      poster: 'https://example.com/poster2.jpg',
      overview: 'Overview 2',
      classification: 'PG',
      imdbRating: 8.0,
      length: '130m',
      releasedOn: DateTime(2023, 2, 1),
      slug: 'test-movie-2',
      cast: ['Actor 3', 'Actor 4'],
      director: ['Director 2'],
      genres: ['Comedy'],
    ),
  ];

  group('Navigation Tests', () {
    testWidgets('Navigate from home screen to movie details screen',
        (WidgetTester tester) async {
      // Set up MoviesBloc to return loaded state
      final loadedState = MoviesLoaded(
        allMovies: testMovies,
        filteredMovies: testMovies,
      );

      when(mockMoviesBloc.state).thenReturn(loadedState);
      when(mockMoviesBloc.getUniqueGenres())
          .thenReturn(['Action', 'Comedy', 'Adventure']);
      when(mockMoviesBloc.getMoviesByGenre('Action'))
          .thenReturn([testMovies[0]]);
      when(mockMoviesBloc.getMoviesByGenre('Comedy'))
          .thenReturn([testMovies[1]]);
      when(mockMoviesBloc.getMoviesByGenre('Adventure'))
          .thenReturn([testMovies[0]]);

      // Set up MovieDetailBloc to return loaded state for the movie details screen
      when(mockMovieDetailBloc.state)
          .thenReturn(MovieDetailLoaded(testMovies[0]));

      // Flag to track navigation
      bool navigatedToMovieDetails = false;

      await mockNetworkImagesFor(() async {
        // Build the home screen with navigation observer
        await tester.pumpWidget(
          MaterialApp(
            home: MultiBlocProvider(
              providers: [
                BlocProvider<MoviesBloc>.value(
                  value: mockMoviesBloc,
                ),
                BlocProvider<MovieDetailBloc>.value(
                  value: mockMovieDetailBloc,
                ),
              ],
              child: const HomeScreen(),
            ),
            navigatorObservers: [
              _TestNavigatorObserver(
                onPush: (route, previousRoute) {
                  if (route.settings.name == null) {
                    navigatedToMovieDetails = true;
                  }
                },
              ),
            ],
            onGenerateRoute: (settings) {
              if (settings.name == '/movie_details') {
                final args = settings.arguments as Map<String, dynamic>;
                return MaterialPageRoute(
                  builder: (context) => MovieDetailsScreen(
                    movie: args['movie'] as Movie,
                    heroTag: args['heroTag'] as String,
                  ),
                );
              }
              return null;
            },
          ),
        );

        // Allow UI to build initially
        await tester.pump();

        // Emit state to trigger UI updates
        moviesStreamController.add(loadedState);
        await tester.pump();

        // Wait for any animations to complete
        await tester.pump(const Duration(milliseconds: 500));

        // Verify the home screen layout before trying to find specific elements
        expect(find.byType(AppBar), findsWidgets);
        expect(find.byType(ListView), findsWidgets);

        // Look for movie titles instead of "Browse By Genre" which may not be visible
        expect(find.text('Test Movie 1'), findsWidgets);

        // Find movie card widget - use a more reliable finder
        final movieCardFinder = find.byType(MovieCard).first;
        expect(movieCardFinder, findsOneWidget);

        // Tap on the movie card
        await tester.tap(movieCardFinder);

        // Use controlled pumps instead of pumpAndSettle which can time out
        // Wait for navigation animation to start
        await tester.pump();
        // Wait for navigation animation to progress
        await tester.pump(const Duration(milliseconds: 300));
        // Wait for navigation animation to complete
        await tester.pump(const Duration(milliseconds: 300));

        // Verify navigation occurred through our observer flag
        expect(navigatedToMovieDetails, isTrue);
      });
    });
  });
}

/// Custom navigator observer to detect navigation events
class _TestNavigatorObserver extends NavigatorObserver {
  final Function(Route<dynamic> route, Route<dynamic>? previousRoute)? onPush;
  final Function(Route<dynamic> route, Route<dynamic>? previousRoute)? onPop;

  _TestNavigatorObserver({this.onPush, this.onPop});

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (onPush != null) onPush!(route, previousRoute);
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (onPop != null) onPop!(route, previousRoute);
    super.didPop(route, previousRoute);
  }
}
