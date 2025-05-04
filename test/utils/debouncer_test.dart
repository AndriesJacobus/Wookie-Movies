import 'package:flutter_test/flutter_test.dart';
import 'package:wookie_movies/shared/utils/debouncer.dart';

void main() {
  group('Debouncer', () {
    late Debouncer debouncer;

    setUp(() {
      // Create a debouncer with a short delay for testing
      debouncer = Debouncer(delay: const Duration(milliseconds: 100));
    });

    tearDown(() {
      debouncer.dispose();
    });

    test('should delay execution', () async {
      int callCount = 0;

      // Call run multiple times in quick succession
      debouncer.run(() => callCount++);
      debouncer.run(() => callCount++);
      debouncer.run(() => callCount++);

      // Verify no immediate execution
      expect(callCount, 0);

      // Wait for debounce period to complete
      await Future.delayed(const Duration(milliseconds: 150));

      // Verify the action was called exactly once
      expect(callCount, 1);
    });

    test('should cancel previous timer when run is called again', () async {
      int callCount = 0;

      // Call run once
      debouncer.run(() => callCount++);

      // Wait for half the debounce period
      await Future.delayed(const Duration(milliseconds: 50));

      // Call run again before first timer completes
      debouncer.run(() => callCount++);

      // Wait for first timer would have completed
      await Future.delayed(const Duration(milliseconds: 60));

      // Verify the first action was canceled (not executed)
      expect(callCount, 0);

      // Wait for second timer to complete
      await Future.delayed(const Duration(milliseconds: 60));

      // Verify only the second action was executed
      expect(callCount, 1);
    });

    test('should cancel timer on dispose', () async {
      int callCount = 0;

      // Schedule an action
      debouncer.run(() => callCount++);

      // Dispose the debouncer before the timer expires
      debouncer.dispose();

      // Wait longer than the debounce period
      await Future.delayed(const Duration(milliseconds: 150));

      // Verify the action was never called
      expect(callCount, 0);
    });

    test('should use custom delay', () async {
      // Create debouncer with longer delay
      final longerDebouncer =
          Debouncer(delay: const Duration(milliseconds: 200));
      int callCount = 0;

      // Schedule an action
      longerDebouncer.run(() => callCount++);

      // Wait for default delay (would be enough for default debouncer)
      await Future.delayed(const Duration(milliseconds: 150));

      // Verify action hasn't been called yet
      expect(callCount, 0);

      // Wait for additional time to exceed longer delay
      await Future.delayed(const Duration(milliseconds: 100));

      // Verify action was called
      expect(callCount, 1);

      // Clean up
      longerDebouncer.dispose();
    });
  });
}
