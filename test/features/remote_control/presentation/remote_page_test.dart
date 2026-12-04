// test/features/remote_control/presentation/remote_page_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lg_remote/app/app.dart';
import 'package:lg_remote/features/remote_control/presentation/pages/remote_page.dart';

void main() {
  group('RemotePage', () {
    testWidgets('renders and has buttons', (tester) async {
      // Build the app
      await tester.pumpWidget(const ProviderScope(child: App()));

      // Wait for the app to render
      await tester.pumpAndSettle();

      // Verify the page renders
      expect(find.byType(RemotePage), findsOneWidget);
      // Title might be in English or Spanish depending on locale
      expect(find.byType(AppBar), findsOneWidget);

      // Verify buttons are present (using icon or text)
      expect(find.text('Power'), findsWidgets);
      expect(find.text('Volume Up'), findsWidgets);
      expect(find.text('Volume Down'), findsWidgets);
    });

    testWidgets('pressing power button shows snackbar', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: App()));

      await tester.pumpAndSettle();

      // Find and tap the power button
      final powerButton = find.widgetWithText(FilledButton, 'Power');
      expect(powerButton, findsWidgets);

      await tester.tap(powerButton.first);
      await tester.pumpAndSettle();

      // Verify snackbar appears
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('YouTube button is disabled when Wi-Fi is off', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: App()));
      await tester.pumpAndSettle();

      // Scroll down to make sure all buttons are rendered
      await tester.drag(find.byType(GridView), const Offset(0, -500));
      await tester.pumpAndSettle();

      // Find all FilledButtons in the grid
      final filledButtons = find.byType(FilledButton);
      expect(filledButtons, findsWidgets);

      // Find the YouTube button by checking which FilledButton contains 'YouTube' text
      final youtubeButtonElement = filledButtons.evaluate().firstWhere((
        element,
      ) {
        final textFinder = find.descendant(
          of: find.byWidget(element.widget),
          matching: find.text('YouTube'),
        );
        return textFinder.evaluate().isNotEmpty;
      });

      // Initially YouTube should be enabled (Wi-Fi is on by default)
      final youtubeButton = tester.widget<FilledButton>(
        find.byWidget(youtubeButtonElement.widget),
      );
      expect(youtubeButton.onPressed, isNotNull);

      // Toggle Wi-Fi off
      final wifiSwitch = find
          .ancestor(
            of: find.text('Wi‑Fi'),
            matching: find.byType(SwitchListTile),
          )
          .first;
      await tester.tap(wifiSwitch);
      await tester.pumpAndSettle();

      // Now YouTube should be disabled (no channel available)
      final youtubeButtonAfterElement = filledButtons.evaluate().firstWhere((
        element,
      ) {
        final textFinder = find.descendant(
          of: find.byWidget(element.widget),
          matching: find.text('YouTube'),
        );
        return textFinder.evaluate().isNotEmpty;
      });
      final youtubeButtonAfter = tester.widget<FilledButton>(
        find.byWidget(youtubeButtonAfterElement.widget),
      );
      expect(youtubeButtonAfter.onPressed, isNull);

      // Verify it shows the disabled reason
      expect(find.text('No channel available for this key'), findsOneWidget);
    });
  });
}
