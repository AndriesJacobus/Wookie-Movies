import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:wookie_movies/shared/widgets/network_aware_widget.dart';
import '../utils/test_helpers.dart';

@GenerateMocks([Connectivity])
import 'network_aware_widget_test.mocks.dart';

void main() {
  late MockConnectivity mockConnectivity;
  late StreamController<ConnectivityResult> connectivityStreamController;

  setUp(() {
    mockConnectivity = MockConnectivity();
    connectivityStreamController =
        StreamController<ConnectivityResult>.broadcast();

    // Setup the connectivity stream mock
    when(mockConnectivity.onConnectivityChanged)
        .thenAnswer((_) => connectivityStreamController.stream);
  });

  tearDown(() {
    connectivityStreamController.close();
  });

  testWidgets('NetworkAwareWidget renders child widget correctly',
      (WidgetTester tester) async {
    // Setup initial connectivity state
    when(mockConnectivity.checkConnectivity())
        .thenAnswer((_) async => ConnectivityResult.wifi);

    // Build our app and trigger a frame
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NetworkAwareWidget(
            connectivity: mockConnectivity,
            child: const Text('Test Child Widget'),
          ),
        ),
      ),
    );

    // Verify that the child widget is rendered
    expect(find.text('Test Child Widget'), findsOneWidget);

    // Clean up any pending animation timers
    await safeTestCleanup(tester);
  });

  testWidgets('NetworkAwareWidget shows offline banner when offline',
      (WidgetTester tester) async {
    // Setup initial connectivity state as online
    when(mockConnectivity.checkConnectivity())
        .thenAnswer((_) async => ConnectivityResult.wifi);

    // Build widget with initial state
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: const Text('Test App')),
          body: NetworkAwareWidget(
            connectivity: mockConnectivity,
            child: const Text('Test Child Widget'),
          ),
        ),
      ),
    );

    // Wait for connectivity check
    await tester.pump();

    // Simulate connectivity change to offline
    connectivityStreamController.add(ConnectivityResult.none);

    // Allow widget to process the connectivity change
    await tester.pump();

    // Allow the animation to start
    await tester.pump(const Duration(milliseconds: 10));

    // Pump until the animation completes
    await tester.pumpAndSettle();

    // Verify the offline banner is shown
    expect(find.text('Offline Mode - Viewing Cached Content'), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off), findsOneWidget);

    // Clean up any pending animation timers
    await safeTestCleanup(tester);
  });

  testWidgets('NetworkAwareWidget hides banner when goes back online',
      (WidgetTester tester) async {
    // Setup initial connectivity state as offline
    when(mockConnectivity.checkConnectivity())
        .thenAnswer((_) async => ConnectivityResult.none);

    // Build widget with initial offline state
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: const Text('Test App')),
          body: NetworkAwareWidget(
            connectivity: mockConnectivity,
            child: const Text('Test Child Widget'),
          ),
        ),
      ),
    );

    // Wait for connectivity check and animation to complete
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
    await tester.pumpAndSettle();

    // Verify the banner is visible
    expect(find.text('Offline Mode - Viewing Cached Content'), findsOneWidget);

    // Now simulate going back online
    connectivityStreamController.add(ConnectivityResult.wifi);

    // Allow widget to process the connectivity change
    await tester.pump();

    // Allow the animation to start reversing
    await tester.pump(const Duration(milliseconds: 10));

    // Pump until the animation completes
    await tester.pumpAndSettle();

    // Verify the banner is now hidden
    expect(find.text('Offline Mode - Viewing Cached Content'), findsNothing);

    // Clean up any pending animation timers
    await safeTestCleanup(tester);
  });

  testWidgets('Close button hides the offline banner',
      (WidgetTester tester) async {
    // Setup initial connectivity state as offline
    when(mockConnectivity.checkConnectivity())
        .thenAnswer((_) async => ConnectivityResult.none);

    // Build widget with initial offline state
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: const Text('Test App')),
          body: NetworkAwareWidget(
            connectivity: mockConnectivity,
            child: const Text('Test Child Widget'),
          ),
        ),
      ),
    );

    // Wait for connectivity check and animation to complete
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
    await tester.pumpAndSettle();

    // Verify the offline banner is shown
    expect(find.text('Offline Mode - Viewing Cached Content'), findsOneWidget);

    // Use the tap finder with allowHitTestable: false for the button
    final closeButtonFinder = find.byKey(const Key('offline_close_button'));
    expect(closeButtonFinder, findsOneWidget);

    // Get the actual TextButton widget
    final buttonWidget = tester.widget<TextButton>(closeButtonFinder);

    // Directly call onPressed instead of trying to tap
    buttonWidget.onPressed!();

    // Allow the widget to update after calling the function
    await tester.pump();

    // Wait for the animation to complete
    await tester.pumpAndSettle();

    // Verify the banner is now hidden
    expect(find.text('Offline Mode - Viewing Cached Content'), findsNothing);

    // Clean up any pending animation timers
    await safeTestCleanup(tester);
  });

  testWidgets('NetworkAwareWidget respects showOfflineStatus parameter',
      (WidgetTester tester) async {
    // Setup initial connectivity state as offline
    when(mockConnectivity.checkConnectivity())
        .thenAnswer((_) async => ConnectivityResult.none);

    // Build widget with showOfflineStatus = false
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: const Text('Test App')),
          body: NetworkAwareWidget(
            connectivity: mockConnectivity,
            showOfflineStatus: false,
            child: const Text('Test Child Widget'),
          ),
        ),
      ),
    );

    // Wait for connectivity check and animation to complete
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
    await tester.pumpAndSettle();

    // Verify the offline banner is NOT shown
    expect(find.text('Offline Mode - Viewing Cached Content'), findsNothing);

    // Clean up any pending animation timers
    await safeTestCleanup(tester);
  });
}
