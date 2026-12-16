import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'db_helper.dart';
import 'models/destination.dart';

// Lab 4 · Task 5
// Owns all the Directory's data and work. The screen only draws it
// and forwards taps; every change ends with notifyListeners().
class DestinationsViewModel extends ChangeNotifier {
  List<Destination> destinations = [];
  bool isLoading = true;
  String? errorMessage;

  bool _disposed = false;

  // Called once from the screen's initState()
  Future<void> load() async {
    // Cache first, then the network: whichever has data shows it
    await loadCachedDestinations();
    await fetchDestinations();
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
