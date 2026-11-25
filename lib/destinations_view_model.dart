import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'db_helper.dart';
import 'models/destination.dart';

// Lab 4 · Task 5
// Owns all the Directory's data and work. The screen only draws it
// and forwards taps; every change ends with notifyListeners().
class DestinationsViewModel extends ChangeNotifier {
  // Task 2: favorites are saved on the device
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  static const _favKey = 'favorite_destinations';

  List<Destination> destinations = [];
  Set<String> favoriteNames = {};
  bool isLoading = true;
  String? errorMessage;

  bool _disposed = false;

  // Called once from the screen's initState()
  Future<void> load() async {
    try {
      await loadFavorites();
    } catch (e) {
      debugPrint('Favorites load: $e');
    }
    // Cache first, then the network: whichever has data shows it
    await loadCachedDestinations();
    await fetchDestinations();
  }

  // Task 2
  Future<void> loadFavorites() async {
    final saved = await _prefs.getStringList(_favKey) ?? [];
    favoriteNames = saved.toSet();
    notifyListeners();
  }

  // Task 4
  Future<void> loadCachedDestinations() async {
    try {
      final cached = await DBHelper.getCachedDestinations();
      // Never overwrite a fresh network result with older cached data
      if (destinations.isEmpty) {
        destinations = cached;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Destinations: $e');
    }
  }

  Future<void> fetchDestinations() async {
    isLoading = true;
    notifyListeners();
    try {
      final response =
          await Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 20),
            ),
          ).get(
            'https://countries.dev/countries?fields=name,capital,region,population,alpha2Code',
          );
      final List data = response.data as List;
      final fresh = data
          .map((item) => Destination.fromJson(item as Map<String, dynamic>))
          .toList();
      destinations = fresh;
      errorMessage = null;
      notifyListeners();
      // Task 4: refresh the cache with the latest data
      await DBHelper.cacheDestinations(fresh);
    } catch (e) {
      debugPrint('Destinations: $e');
      errorMessage = 'Could not load destinations. Check your connection.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Task 1 + Task 2
  void toggleFavorite(String name) {
    if (favoriteNames.contains(name)) {
      favoriteNames.remove(name);
    } else {
      favoriteNames.add(name);
    }
    notifyListeners();
    _prefs.setStringList(_favKey, favoriteNames.toList()).catchError((
      Object error,
    ) {
      debugPrint('Favorites save: $error');
    });
  }

  // Task 3: only the destinations the user saved
  List<Destination> get savedDestinations =>
      destinations.where((d) => favoriteNames.contains(d.name)).toList();

  // Like the mounted check: the user may leave before a fetch finishes
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
