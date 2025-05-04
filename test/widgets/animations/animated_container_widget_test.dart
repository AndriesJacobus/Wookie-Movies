import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wookie_movies/features/movies/widgets/animations/animated_container_widget.dart';
import '../../../test/utils/test_helpers.dart';

void main() {
  group('AnimatedContainerWidget', () {
    testWidgets('renders child widget correctly', (WidgetTester tester) async {
      await pumpTestWidget(
        tester,
        AnimatedContainerWidget(
          child: const Text('Test Child'),
        ),
      );

      // Verify child is rendered
      expect(find.text('Test Child'), findsOneWidget);

      // Process the delayed animation timer
      await tester.pump(const Duration(milliseconds: 100));

      // Make sure all timers are processed
      await safeTestCleanup(tester);
    });

    testWidgets('applies animations correctly', (WidgetTester tester) async {
      // Test with manual animation control
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnimatedContainerWidget(
              child: const Text('Test Child'),
            ),
          ),
        ),
      );

      // Initial state should have opacity = 0
      final initialOpacity = tester.widget<AnimatedOpacity>(
        find.byType(AnimatedOpacity),
      );
      expect(initialOpacity.opacity, 0.0);

      // After the animation delay, opacity should start animating
      await tester.pump(const Duration(milliseconds: 150));

      // Verify AnimatedSlide is used for the slide animation
      expect(find.byType(AnimatedSlide), findsOneWidget);

      // Let the animation complete and ensure all timers are handled
      await tester.pumpAndSettle();

      // Final state should have opacity = 1
      final finalOpacity = tester.widget<AnimatedOpacity>(
        find.byType(AnimatedOpacity),
      );
      expect(finalOpacity.opacity, 1.0);

      // Final state should have offset = zero
      final finalSlide = tester.widget<AnimatedSlide>(
        find.byType(AnimatedSlide),
      );
      expect(finalSlide.offset, Offset.zero);

      // Ensure all timers are processed
      await safeTestCleanup(tester);
    });

    testWidgets('respects custom duration', (WidgetTester tester) async {
      const customDuration = Duration(milliseconds: 800);

      await pumpTestWidget(
        tester,
        AnimatedContainerWidget(
          duration: customDuration,
          child: const Text('Test Child'),
        ),
      );

      // Process the delayed animation timer
      await tester.pump(const Duration(milliseconds: 100));

      // Verify AnimatedOpacity has the custom duration
      final animatedOpacity = tester.widget<AnimatedOpacity>(
        find.byType(AnimatedOpacity),
      );
      expect(animatedOpacity.duration, equals(customDuration));

      // Verify AnimatedSlide has the custom duration
      final animatedSlide = tester.widget<AnimatedSlide>(
        find.byType(AnimatedSlide),
      );
      expect(animatedSlide.duration, equals(customDuration));

      // Ensure all timers are processed
      await safeTestCleanup(tester);
    });

    testWidgets('applies custom padding and alignment',
        (WidgetTester tester) async {
      const customPadding = EdgeInsets.all(16.0);
      const customAlignment = Alignment.topLeft;

      await pumpTestWidget(
        tester,
        AnimatedContainerWidget(
          padding: customPadding,
          alignment: customAlignment,
          child: const Text('Test Child'),
        ),
      );

      // Process the delayed animation timer
      await tester.pump(const Duration(milliseconds: 100));

      // Find the Container widget
      final container = tester.widget<Container>(
        find.byType(Container),
      );

      // Verify padding is applied correctly
      expect(container.padding, equals(customPadding));

      // Verify alignment is applied correctly
      expect(container.alignment, equals(customAlignment));

      // Ensure all timers are processed
      await safeTestCleanup(tester);
    });

    testWidgets('skips animation when animateOnInit is false',
        (WidgetTester tester) async {
      await pumpTestWidget(
        tester,
        AnimatedContainerWidget(
          animateOnInit: false,
          child: const Text('Test Child'),
        ),
      );

      // Initial state should have opacity = 1 (no animation)
      final initialOpacity = tester.widget<AnimatedOpacity>(
        find.byType(AnimatedOpacity),
      );
      expect(initialOpacity.opacity, 1.0);

      // AnimatedSlide should have offset = zero (no animation)
      final animatedSlide = tester.widget<AnimatedSlide>(
        find.byType(AnimatedSlide),
      );
      expect(animatedSlide.offset, Offset.zero);

      // Ensure all timers are processed
      await safeTestCleanup(tester);
    });
  });
}
