import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:wookie_movies/features/movies/bloc/movies_bloc/movies_bloc.dart';
import 'package:wookie_movies/features/movies/bloc/movies_state/movies_state.dart';
import 'package:wookie_movies/features/movies/models/movie.dart';
import 'package:wookie_movies/features/movies/widgets/search_bar_widget.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'dart:async';

@GenerateMocks([MoviesBloc])
import 'search_bar_widget_test.mocks.dart';

void main() {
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

  final initialState = MoviesLoaded(
    allMovies: testMovies,
    filteredMovies: testMovies,
  );

  group('SearchBarWidget tests', () {
    // We'll create a fresh MockMoviesBloc for each test
    late MockMoviesBloc mockMoviesBloc;
    late StreamController<MoviesState> blocStreamController;

    setUp(() {
      mockMoviesBloc = MockMoviesBloc();
      blocStreamController = StreamController<MoviesState>.broadcast();

      // Mock the stream method to use a broadcast stream that can be listened to multiple times
      when(mockMoviesBloc.stream)
          .thenAnswer((_) => blocStreamController.stream);
      when(mockMoviesBloc.state).thenReturn(initialState);

      // Add initial state to the stream
      blocStreamController.add(initialState);
    });

    tearDown(() {
      // Clean up after each test
      blocStreamController.close();
    });

    testWidgets('Shows search field and can enter text',
        (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(
          BlocProvider<MoviesBloc>.value(
            value: mockMoviesBloc,
            child: MaterialApp(
              home: Scaffold(
                body: Builder(
                  builder: (context) {
                    return ElevatedButton(
                      onPressed: () {
                        showSearch(
                          context: context,
                          delegate: MovieSearchDelegate(),
                        );
                      },
                      child: const Text('Search'),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        // Open search
        await tester.tap(find.text('Search'));
        await tester.pump(); // Initial frame
        await tester.pump(const Duration(milliseconds: 300)); // Animation frame

        // Process debouncer timer from initial search - using individual pumps
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(milliseconds: 100));

        // Verify search bar is shown
        expect(find.byType(TextField), findsOneWidget);

        // Enter text in search field
        await tester.enterText(find.byType(TextField), 'Test');
        await tester.pump();

        // Process the debouncer timer after text entry - using individual pumps
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(milliseconds: 100));

        // Verify text was entered
        expect(find.text('Test'), findsOneWidget);

        // Verify search was triggered
        verify(mockMoviesBloc.add(any)).called(greaterThan(0));
      });
    });

    testWidgets('Shows placeholder when query is too short',
        (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(
          BlocProvider<MoviesBloc>.value(
            value: mockMoviesBloc,
            child: MaterialApp(
              home: Scaffold(
                body: Builder(
                  builder: (context) {
                    return ElevatedButton(
                      onPressed: () {
                        showSearch(
                          context: context,
                          delegate: MovieSearchDelegate(),
                        );
                      },
                      child: const Text('Search'),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        // Open search
        await tester.tap(find.text('Search'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Process debouncer timer - using individual pumps
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(milliseconds: 100));

        // Enter a single character (too short)
        await tester.enterText(find.byType(TextField), 'T');
        await tester.pump();

        // Process the debouncer timer - using individual pumps
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(milliseconds: 100));

        // Verify placeholder is shown
        expect(
            find.text('Type at least 2 characters to search'), findsOneWidget);
      });
    });

    testWidgets('Clear button clears search text', (WidgetTester tester) async {
      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(
          BlocProvider<MoviesBloc>.value(
            value: mockMoviesBloc,
            child: MaterialApp(
              home: Scaffold(
                body: Builder(
                  builder: (context) {
                    return ElevatedButton(
                      onPressed: () {
                        showSearch(
                          context: context,
                          delegate: MovieSearchDelegate(),
                        );
                      },
                      child: const Text('Search'),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        // Open search
        await tester.tap(find.text('Search'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Process debouncer timer - using individual pumps
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(milliseconds: 100));

        // Enter text in search field
        await tester.enterText(find.byType(TextField), 'Test');
        await tester.pump();

        // Process the debouncer timer - using individual pumps
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(milliseconds: 100));

        // Tap clear button
        await tester.tap(find.byIcon(Icons.clear));
        await tester.pump();

        // Process any additional timers after clearing - using individual pumps
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pump(const Duration(milliseconds: 100));

        // Verify text was cleared
        expect(find.text('Test'), findsNothing);
      });
    });

    testWidgets('Back button closes search', (WidgetTester tester) async {
      bool didNavigateBack = false;

      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(
          BlocProvider<MoviesBloc>.value(
            value: mockMoviesBloc,
            child: MaterialApp(
              navigatorObservers: [
                _TestNavigatorObserver(onPop: () {
                  didNavigateBack = true;
                })
              ],
              home: Scaffold(
                body: Builder(
                  builder: (context) {
                    return ElevatedButton(
                      key: const Key('search_button'),
                      onPressed: () {
                        showSearch(
                          context: context,
                          delegate: MovieSearchDelegate(),
                        );
                      },
                      child: const Text('Search'),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        // Open search
        await tester.tap(find.text('Search'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Process debouncer timer - using individual pumps
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(milliseconds: 100));

        // Verify search is open (TextField is visible)
        expect(find.byType(TextField), findsOneWidget);

        // Tap back button
        await tester.tap(find.byIcon(Icons.arrow_back));

        // Process the navigation - several individual pumps
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pump(const Duration(milliseconds: 200));

        // Verify navigation happened through the observer
        expect(didNavigateBack, isTrue);

        // Verify the search button is visible again
        expect(find.byKey(const Key('search_button')), findsOneWidget);
      });
    });
  });
}

/// Custom navigator observer to detect pop events
class _TestNavigatorObserver extends NavigatorObserver {
  final Function onPop;

  _TestNavigatorObserver({required this.onPop});

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    onPop();
    super.didPop(route, previousRoute);
  }
}
