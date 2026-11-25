import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wanderlyapp/screens/start_screen.dart';
import 'package:wanderlyapp/screens/welcome_screen.dart';

void main() {
  testWidgets('Start theme button calls the app callback', (tester) async {
    var toggles = 0;
    await tester.pumpWidget(
      MaterialApp(home: StartScreen(onToggleTheme: () => toggles++)),
    );
    expect(find.text('Wanderly'), findsOneWidget);
    await tester.tap(find.text('Toggle theme'));
    expect(toggles, 1);
  });
  testWidgets('Welcome shows the name passed by the profile form', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: WelcomeScreen(name: 'Rowaida')),
    );
    expect(find.text('Welcome, Rowaida!'), findsOneWidget);
    expect(find.text('Browse Destinations'), findsOneWidget);
  });
}
