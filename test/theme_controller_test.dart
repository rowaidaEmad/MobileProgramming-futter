import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wanderlyapp/state/theme_controller.dart';

void main() {
  group('ThemeController', () {
    test('starts in light mode', () {
      final controller = ThemeController();
      addTearDown(controller.dispose);

      expect(controller.mode, ThemeMode.light);
    });
    test('one toggle gives dark mode', () {
      final controller = ThemeController();
      addTearDown(controller.dispose);
      controller.toggle();
      expect(controller.mode, ThemeMode.dark);
    });
    test('two toggles restore light mode', () {
      final controller = ThemeController();
      addTearDown(controller.dispose);
      controller.toggle();
      controller.toggle();
      expect(controller.mode, ThemeMode.light);
    });
    test('toggle notifies listeners once', () {
      final controller = ThemeController();
      addTearDown(controller.dispose);
      var calls = 0;
      controller.addListener(() => calls++);
      controller.toggle();
      expect(calls, 1);
    });
  });
}
