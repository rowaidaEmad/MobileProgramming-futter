import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesCubit extends Cubit<Set<String>> {
  FavoritesCubit() : super(<String>{});

  static const _favKey = 'favorite_destinations';
  SharedPreferencesWithCache? _prefs;

  Future<void> load() async {
    try {
      _prefs = await SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(
          allowList: {_favKey},
        ),
      );
      if (isClosed) return;
      final saved = (_prefs!.getStringList(_favKey) ?? []).toSet();
      // Keep taps made while preferences were opening.
      if (state.isNotEmpty) {
        saved.addAll(state);
        emit(saved);
        await _prefs!.setStringList(_favKey, saved.toList());
      } else {
        emit(saved);
      }
    } catch (e) {
      debugPrint('Favorites load: $e');
    }
  }

  void toggle(String name) {
    final next = Set<String>.from(state);
    if (next.contains(name)) {
      next.remove(name);
    } else {
      next.add(name);
    }
    emit(next);
    _prefs?.setStringList(_favKey, next.toList()).catchError((Object e) {
      debugPrint('Favorites save: $e');
    });
  }
}
