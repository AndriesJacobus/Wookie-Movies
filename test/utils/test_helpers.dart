import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/scheduler.dart';
import 'dart:async';

/// Helper method to pump a widget in a MaterialApp scaffold for testing
/// This ensures all widgets have proper context and handles timers properly
Future<void> pumpTestWidget(
  WidgetTester tester,
  Widget child, {
  bool handleTimers = true,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: child,
      ),
    ),
  );

  // Allow animations to start
  await tester.pump();

  if (handleTimers) {
    // Handle any pending timers by advancing animations to completion
    await pumpPendingTimers(tester);
  }
}

/// Helper method to safely pump pending timers without throwing exceptions
/// about timers still being active when the widget tree is disposed
Future<void> pumpPendingTimers(WidgetTester tester) async {
  int totalFrames = 0;
  // Use a limited number of pumps to avoid infinite loops
  while (SchedulerBinding.instance.hasScheduledFrame && totalFrames < 20) {
    await tester.pump(const Duration(milliseconds: 50));
    totalFrames++;
  }
}

/// Wraps widget with required mock providers for testing
Widget wrapWithProviders(
  Widget widget, {
  List<dynamic> providers = const [],
}) {
  Widget wrapped = widget;

  // Add any additional providers if needed
  for (final provider in providers) {
    // This would be implemented based on the provider type
    // wrapped = SomeProviderWidget(value: provider, child: wrapped);
  }

  return wrapped;
}

/// Completes all pending animations
Future<void> completeAnimations(WidgetTester tester) async {
  try {
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
  } catch (e) {
    // Fallback to manual pumping if pumpAndSettle throws an exception
    await pumpPendingTimers(tester);
  }
}

/// Creates a mocked stream controller for BLoC testing
StreamController<T> createMockedStreamController<T>() {
  return StreamController<T>.broadcast();
}

/// Helper to safely close a test without timer-related exceptions
Future<void> safeTestCleanup(WidgetTester tester) async {
  // Process any pending timers
  await pumpPendingTimers(tester);

  // Ensure all animations are completed or canceled
  await tester.pump(Duration.zero);

  // Sometimes we need multiple pumps to clear everything
  await tester.pump(const Duration(milliseconds: 10));

  try {
    // Try to settle everything, but don't fail if there are still pending frames
    await tester.pumpAndSettle(const Duration(milliseconds: 20));
  } catch (e) {
    // If pumpAndSettle fails, do a few more pumps
    for (int i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  // Final pump with zero duration to ensure UI is in its final state
  await tester.pump(Duration.zero);
}

/// Processes any pending debouncer timers in tests
Future<void> processDebounceTimers(WidgetTester tester) async {
  // Advance time by enough to resolve a typical debouncer (500ms standard)
  await tester.pump(const Duration(milliseconds: 600));

  // Use multiple individual pumps instead of pumpAndSettle to avoid timeouts
  for (int i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }

  // Final pump to ensure UI has updated
  await tester.pump(Duration.zero);
}
