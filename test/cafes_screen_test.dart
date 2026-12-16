import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:wanderlyapp/screens/cafes_screen.dart';

class TestLocation extends GeolocatorPlatform {
  LocationPermission permission = LocationPermission.whileInUse;
  LocationAccuracyStatus accuracy = LocationAccuracyStatus.precise;

  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationAccuracyStatus> getLocationAccuracy() async => accuracy;

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    return Position(
      latitude: 30.04697,
      longitude: 31.23824,
      timestamp: DateTime.now(),
      accuracy: 5,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
  }
}

void main() {
  final original = GeolocatorPlatform.instance;
  late TestLocation location;

  setUp(() {
    location = TestLocation();
    GeolocatorPlatform.instance = location;
  });
  tearDown(() => GeolocatorPlatform.instance = original);

  Future<void> showCafes(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: CafesScreen()));
    await tester.pumpAndSettle();
  }

  testWidgets('Nearest cafe comes first and only it allows check-in here', (
    tester,
  ) async {
    await showCafes(tester);
    final tiles = tester.widgetList<ListTile>(find.byType(ListTile));
    expect((tiles.first.title as Text).data, 'Café Riche');
    final buttons = tester.widgetList<ElevatedButton>(
      find.byType(ElevatedButton),
    );
    expect(buttons.map((button) => button.enabled), [true, false, false]);
    await tester.tap(find.text('Check In').first);
    await tester.pump();
    expect(find.text('Checked in at Café Riche!'), findsOneWidget);
  });

  testWidgets('Approximate location disables every check-in', (tester) async {
    location.accuracy = LocationAccuracyStatus.reduced;
    await showCafes(tester);
    expect(find.textContaining('Approximate location'), findsOneWidget);
    for (final button in tester.widgetList<ElevatedButton>(
      find.byType(ElevatedButton),
    )) {
      expect(button.enabled, isFalse);
    }
  });

  testWidgets('Permanent denial offers settings and retry', (tester) async {
    location.permission = LocationPermission.deniedForever;
    await showCafes(tester);
    expect(find.text('Open settings'), findsOneWidget);
    location.permission = LocationPermission.whileInUse;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Check In'), findsNWidgets(3));
  });
}
