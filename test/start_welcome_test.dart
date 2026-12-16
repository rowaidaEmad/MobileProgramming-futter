import 'package:provider/provider.dart';
import 'package:wanderlyapp/state/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wanderlyapp/screens/start_screen.dart';
import 'package:wanderlyapp/screens/welcome_screen.dart';

void main() {
  testWidgets('Start theme button toggles the shared theme', (tester) async {
    final controller = ThemeController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: const MaterialApp(home: StartScreen()),
      ),
    );
    expect(find.text('Wanderly'), findsOneWidget);
    await tester.tap(find.text('Toggle theme'));
    expect(controller.mode, ThemeMode.dark);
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
