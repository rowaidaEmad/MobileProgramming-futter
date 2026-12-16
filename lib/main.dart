import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'state/theme_controller.dart';
import 'state/favorites_cubit.dart';

import 'package:flutter/material.dart';

import 'screens/start_screen.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';

import 'firebase_options.dart';
import 'services/presence_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  const useEmulators = bool.fromEnvironment(
    'USE_FIREBASE_EMULATORS',
    defaultValue: true,
  );
  if (useEmulators) {
    // Android Emulator's 10.0.2.2 points to this computer.
    const host = String.fromEnvironment(
      'FIREBASE_HOST',
      defaultValue: '10.0.2.2',
    );
    await FirebaseAuth.instance.useAuthEmulator(host, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
    FirebaseDatabase.instance.useDatabaseEmulator(host, 9000);
  }
  if (FirebaseAuth.instance.currentUser != null) await PresenceService.start();
  runApp(withProviders(const WanderlyApp()));
}

Widget withProviders(Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => ThemeController()),
      BlocProvider(lazy: false, create: (_) => FavoritesCubit()..load()),
    ],
    child: child,
  );
}

// Task 1 + Task 2
class WanderlyApp extends StatefulWidget {
  const WanderlyApp({super.key});

  @override
  State<WanderlyApp> createState() => _WanderlyAppState();
}

class _WanderlyAppState extends State<WanderlyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    debugPrint('App lifecycle: $state');
    if (state == AppLifecycleState.resumed) {
      PresenceService.setOnline().catchError(
        (Object e) => debugPrint('Presence: $e'),
      );
    } else if (state == AppLifecycleState.paused) {
      PresenceService.setOffline().catchError(
        (Object e) => debugPrint('Presence: $e'),
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Color(0xFF8CB3C7)),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Color(0xFF8CB3C7),
          brightness: Brightness.dark,
        ),
      ),
      themeMode: context.watch<ThemeController>().mode,
      home: const StartScreen(),
    );
  }
}
