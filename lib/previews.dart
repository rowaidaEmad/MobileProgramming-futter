import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

import 'screens/destinations_screen.dart';
import 'main.dart';

// These show up in Android Studio's Flutter Widget Preview panel.

@Preview(name: 'Wanderly app', size: Size(412, 892))
Widget wanderlyAppPreview() => withProviders(const WanderlyApp());

@Preview(name: 'Destinations screen', size: Size(412, 892))
Widget destinationsPreview() => withProviders(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    home: const DestinationsScreen(),
  ),
);
