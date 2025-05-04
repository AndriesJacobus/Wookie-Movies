import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wookie_movies/features/movies/widgets/animations/staggered_list_animation.dart';
import '../../../test/utils/test_helpers.dart';

void main() {
  group('StaggeredListAnimation', () {
    testWidgets('renders correct number of items', (WidgetTester tester) async {
      const itemCount = 5;

      await pumpTestWidget(
        tester,
        StaggeredListAnimation(
          itemCount: itemCount,
          itemBuilder: (context, index) => ListTile(
            title: Text('Item $index'),
          ),
        ),
      );

      // Verify correct number of items are rendered
      expect(find.byType(ListTile), findsNWidgets(itemCount));

      // Verify all items are present with correct text
      for (int i = 0; i < itemCount; i++) {
        expect(find.text('Item $i'), findsOneWidget);
      }

      // Ensure all timers are processed before test completes
      await safeTestCleanup(tester);
    });

    testWidgets('applies animation to items', (WidgetTester tester) async {
      const itemCount = 3;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StaggeredListAnimation(
              itemCount: itemCount,
              itemBuilder: (context, index) => ListTile(
                title: Text('Item $index'),
              ),
            ),
          ),
        ),
      );

      // Initial render
      await tester.pump();

      // Find opacity widgets used for animation
      final opacityWidgets = find.byType(Opacity);
      // We expect at least itemCount Opacity widgets, but there might be more from other widgets
      expect(opacityWidgets, findsAtLeastNWidgets(itemCount));

      // Let animation start (after the 150ms delay)
      await tester.pump(const Duration(milliseconds: 200));

      // Find transform widgets used for animation
      // We don't expect exactly itemCount transforms as there might be other transforms in the widget tree
      expect(find.byType(Transform), findsAtLeast(1));

      // Advance animation to completion
      await tester.pumpAndSettle();

      // Verify items are still there after animation completes
      for (int i = 0; i < itemCount; i++) {
        expect(find.text('Item $i'), findsOneWidget);
      }

      // Ensure all timers are processed before test completes
      await safeTestCleanup(tester);
    });

    testWidgets('supports horizontal scrolling', (WidgetTester tester) async {
      const itemCount = 10;

      await pumpTestWidget(
        tester,
        StaggeredListAnimation(
          itemCount: itemCount,
          scrollDirection: Axis.horizontal,
          itemBuilder: (context, index) => SizedBox(
            width: 100,
            child: Center(child: Text('Item $index')),
          ),
        ),
      );

      // Verify horizontal ListView is used
      final listView =
          find.byType(ListView).evaluate().first.widget as ListView;
      expect(listView.scrollDirection, Axis.horizontal);

      // Verify items are rendered - there should be at least some visible SizedBox widgets
      // The exact count might vary based on viewport size
      expect(find.byType(SizedBox), findsAtLeast(1));

      // Verify first item is visible
      expect(find.text('Item 0'), findsOneWidget);

      // Some later items might be off-screen in a horizontal list
      // but we can verify at least the first few exist in the widget tree
      expect(find.text('Item 1'), findsOneWidget);

      // Process any pending animation timers
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      // Ensure all timers are processed before test completes
      await safeTestCleanup(tester);
    });

    testWidgets('handles custom padding', (WidgetTester tester) async {
      const itemCount = 3;
      const customPadding = EdgeInsets.all(16.0);

      await pumpTestWidget(
        tester,
        StaggeredListAnimation(
          itemCount: itemCount,
          padding: customPadding,
          itemBuilder: (context, index) => ListTile(
            title: Text('Item $index'),
          ),
        ),
      );

      // Verify ListView has the correct padding
      final listView =
          find.byType(ListView).evaluate().first.widget as ListView;
      expect(listView.padding, customPadding);

      // Process any pending animation timers
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      // Ensure all timers are processed before test completes
      await safeTestCleanup(tester);
    });

    testWidgets('handles custom physics', (WidgetTester tester) async {
      const itemCount = 3;
      const customPhysics = NeverScrollableScrollPhysics();

      await pumpTestWidget(
        tester,
        StaggeredListAnimation(
          itemCount: itemCount,
          physics: customPhysics,
          itemBuilder: (context, index) => ListTile(
            title: Text('Item $index'),
          ),
        ),
      );

      // Verify ListView has the correct physics
      final listView =
          find.byType(ListView).evaluate().first.widget as ListView;
      expect(listView.physics, isA<NeverScrollableScrollPhysics>());

      // Process any pending animation timers
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      // Ensure all timers are processed before test completes
      await safeTestCleanup(tester);
    });
  });
}
