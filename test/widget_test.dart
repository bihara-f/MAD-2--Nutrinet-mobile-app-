// Widget tests for NutriNet app
// Tests main app initialization and key widgets

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:signup_app/main.dart';

void main() {
  testWidgets('App initializes and shows auth gate', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Verify app title
    expect(find.text('NutriNet'), findsWidgets);

    // Should show either sign in page or home page
    expect(
      find.byType(MaterialApp),
      findsOneWidget,
      reason: 'App should render MaterialApp',
    );
  });

  testWidgets('App uses system theme mode', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    final MaterialApp app = tester.widget(find.byType(MaterialApp));

    // Verify theme mode is set to system
    expect(
      app.themeMode,
      ThemeMode.system,
      reason: 'App should follow device theme setting',
    );

    // Verify both light and dark themes are defined
    expect(app.theme, isNotNull, reason: 'Light theme should be defined');
    expect(app.darkTheme, isNotNull, reason: 'Dark theme should be defined');
  });

  testWidgets('App has proper routes configured', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    final MaterialApp app = tester.widget(find.byType(MaterialApp));

    // Verify routes are defined
    expect(app.routes, isNotNull);
    expect(app.routes!.containsKey('/signin'), isTrue);
    expect(app.routes!.containsKey('/home'), isTrue);
  });
}
