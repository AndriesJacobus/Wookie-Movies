import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:wookie_movies/features/movies/models/movie.dart';
import 'package:wookie_movies/features/movies/widgets/genre_movie_list.dart';
import 'package:wookie_movies/features/movies/widgets/movie_card.dart';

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

  testWidgets('GenreMovieList displays genre title and movies correctly',
      (WidgetTester tester) async {
    await mockNetworkImagesFor(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GenreMovieList(
              genre: 'Action',
              movies: testMovies,
            ),
          ),
        ),
      );

      // Verify the genre title is displayed
      expect(find.text('Action'), findsOneWidget);

      // Verify MovieCard widgets are created for each movie
      expect(find.byType(MovieCard), findsNWidgets(testMovies.length));
    });
  });

  testWidgets('GenreMovieList does not display when movies list is empty',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GenreMovieList(
            genre: 'Action',
            movies: [],
          ),
        ),
      ),
    );

    // Verify that nothing is rendered when movies list is empty
    expect(find.text('Action'), findsNothing);
    expect(find.byType(MovieCard), findsNothing);
    expect(find.byType(SizedBox), findsOneWidget); // The SizedBox.shrink()
  });

  testWidgets('GenreMovieList has horizontal scrolling with correct height',
      (WidgetTester tester) async {
    await mockNetworkImagesFor(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GenreMovieList(
              genre: 'Action',
              movies: testMovies,
            ),
          ),
        ),
      );

      // Find the SizedBox that constrains the height
      final sizedBox =
          find.byType(SizedBox).evaluate().first.widget as SizedBox;

      // Verify the height is set correctly
      expect(sizedBox.height, 240);

      // Verify horizontal list is present
      expect(find.byType(ListView), findsOneWidget);
    });
  });
}
