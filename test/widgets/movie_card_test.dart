import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wookie_movies/features/movies/models/movie.dart';
import 'package:wookie_movies/features/movies/widgets/movie_card.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:wookie_movies/features/movies/screens/movie_details_screen.dart';

void main() {
  final mockMovie = Movie(
    id: 'test-id',
    title: 'Test Movie',
    backdrop: 'https://example.com/backdrop.jpg',
    poster: 'https://example.com/poster.jpg',
    overview: 'This is a test movie overview',
    classification: 'PG-13',
    imdbRating: 7.5,
    length: '120m',
    releasedOn: DateTime(2023, 1, 1),
    slug: 'test-movie',
    cast: ['Actor 1', 'Actor 2'],
    director: ['Director 1'],
    genres: ['Action', 'Adventure'],
  );

  testWidgets('MovieCard displays correctly', (WidgetTester tester) async {
    await mockNetworkImagesFor(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MovieCard(movie: mockMovie),
          ),
        ),
      );

      // Verify the movie title is displayed
      expect(find.text('Test Movie'), findsOneWidget);

      // Verify the movie classification is displayed
      expect(find.text('PG-13'), findsOneWidget);

      // Verify the rating is displayed
      expect(find.text('7.5'), findsOneWidget);

      // Verify there's an image
      expect(find.byType(Image), findsWidgets);
    });
  });

  testWidgets('MovieCard responds to tap', (WidgetTester tester) async {
    // Create a test navigator observer to detect navigation
    final testObserver = TestNavigatorObserver();

    await mockNetworkImagesFor(() async {
      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [testObserver],
          home: Scaffold(
            body: Center(
              child: MovieCard(
                movie: mockMovie,
              ),
            ),
          ),
        ),
      );

      // Wait for the widget to fully render
      await tester.pump();

      // Find the GestureDetector - we have to use a more specific approach
      final gestureFinder = find.byType(GestureDetector);
      expect(gestureFinder, findsWidgets);

      // Locate a specific visible element that should be clickable
      final textFinder = find.text('Test Movie');
      expect(textFinder, findsOneWidget);

      // Get the center position of the text to tap there
      final center = tester.getCenter(textFinder);

      // Tap at the position of the text which should be within the GestureDetector's bounds
      await tester.tapAt(center);

      // Allow the navigation to process
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Verify we received a navigation push call
      expect(testObserver.didPushCalled, isTrue,
          reason: 'Navigation should have been triggered');

      // Or simply verify that a MovieDetailsScreen was pushed
      expect(find.byType(MovieDetailsScreen), findsOneWidget);
    });
  });
}

// A simple test navigator observer that just tracks if didPush was called
class TestNavigatorObserver extends NavigatorObserver {
  bool didPushCalled = false;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    didPushCalled = true;
    super.didPush(route, previousRoute);
  }
}
