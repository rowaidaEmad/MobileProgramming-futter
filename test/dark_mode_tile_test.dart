import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wanderlyapp/state/theme_controller.dart';
import 'package:wanderlyapp/widgets/dark_mode_tile.dart';

void main() {
  final tile = find.byType(SwitchListTile);

  Future<void> showTile(WidgetTester tester, ThemeController controller) async {
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: const MaterialApp(home: Scaffold(body: DarkModeTile())),
      ),
    );
  }

  testWidgets('Dark mode switch toggles the theme', (tester) async {
    final controller = ThemeController();
    await showTile(tester, controller);
    expect(find.text('Dark mode'), findsOneWidget);
    expect(tester.widget<SwitchListTile>(tile).value, isFalse);

    await tester.tap(tile);
    await tester.pump();

    expect(controller.mode, ThemeMode.dark);
    expect(tester.widget<SwitchListTile>(tile).value, isTrue);
  });

  testWidgets('Two taps turn dark mode off again', (tester) async {
    final controller = ThemeController();
    await showTile(tester, controller);

    await tester.tap(tile);
    await tester.pump();
    await tester.tap(tile);
    await tester.pump();

    expect(controller.mode, ThemeMode.light);
    expect(tester.widget<SwitchListTile>(tile).value, isFalse);
  });
}
