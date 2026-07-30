import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:efootball_box_draw_simulator/main.dart';

void main() {
  testWidgets('eFootball Box Draw Simulator State Machine Tests', (WidgetTester tester) async {
    // Set a large screen size so scrollable elements are fully visible and hit-testable
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;

    // Reset view size after test completes
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    // 1. Build our app and trigger a frame.
    await tester.pumpWidget(const EFootballSimulatorApp());

    // Verify initial layout elements are displayed correctly
    expect(find.text('eFootball™ 2026'), findsOneWidget);
    expect(find.text('Available In Box: 150 / 150'), findsOneWidget);
    expect(find.text('10000'), findsOneWidget); // Starting coins

    // 2. Perform a Single Draw (Draw x1)
    final drawOneButton = find.text('Draw x1');
    expect(drawOneButton, findsOneWidget);
    await tester.tap(drawOneButton);
    await tester.pump(); // Start draw
    await tester.pumpAndSettle(); // Resolve dialog transitions

    // Verify that coins are deducted by 100
    expect(find.text('9900'), findsOneWidget);

    // Verify the draw result dialog is showing, then dismiss it
    expect(find.text('BOX DRAW RESULT'), findsOneWidget);
    final okButton = find.text('OK');
    expect(okButton, findsOneWidget);
    await tester.tap(okButton);
    await tester.pumpAndSettle();

    // Verify that available players in box decremented to 149
    expect(find.text('Available In Box: 149 / 150'), findsOneWidget);

    // 3. Test Reset Box functionality
    final resetBoxButton = find.text('Reset Box');
    expect(resetBoxButton, findsOneWidget);
    await tester.tap(resetBoxButton);
    await tester.pumpAndSettle();

    // Verify that pool reset restored the counts back to 150/150
    expect(find.text('Available In Box: 150 / 150'), findsOneWidget);
  });
}
