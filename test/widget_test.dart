// This is a basic Flutter widget test.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wookie_movies/main.dart';
import 'utils/test_helpers.dart';

void main() {
  testWidgets('App renders without errors', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the app renders without throwing errors
    expect(find.byType(MaterialApp), findsOneWidget);

    // Give time for initial loading state
    await tester.pump(const Duration(milliseconds: 100));

    // Verify we can see the loading indicator
    expect(find.byType(CircularProgressIndicator), findsWidgets);

    // Process the splash screen timer (2 seconds)
    await tester.pump(const Duration(seconds: 2));

    // Additional pumps to process navigation
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Finally, ensure we clean up any remaining timers
    await safeTestCleanup(tester);
  });
}
