import 'package:shared_preferences/shared_preferences.dart';

class CalibrationStore {
  static final _prefs = SharedPreferencesAsync();
  static const _keys = ['offset_x', 'offset_y', 'offset_z'];

  static Future<void> save(List<double> offsets) async {
    for (int i = 0; i < 3; i++) {
      await _prefs.setDouble(_keys[i], offsets[i]);
    }
  }

  static Future<List<double>> load() async {
    return [for (final key in _keys) await _prefs.getDouble(key) ?? 0.0];
  }
}
