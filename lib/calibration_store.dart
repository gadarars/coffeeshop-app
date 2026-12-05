import 'package:shared_preferences/shared_preferences.dart';

/// Lab 6 Task 2 (bonus): the accelerometer offsets, saved on the disk.
class CalibrationStore {
  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  static Future<void> save(List<double> offsets) async {
    await _prefs.setDouble('offset_x', offsets[0]);
    await _prefs.setDouble('offset_y', offsets[1]);
    await _prefs.setDouble('offset_z', offsets[2]);
  }

  // Never calibrated -> zeros (no correction)
  static Future<List<double>> load() async {
    final offsets = [
      await _prefs.getDouble('offset_x') ?? 0.0,
      await _prefs.getDouble('offset_y') ?? 0.0,
      await _prefs.getDouble('offset_z') ?? 0.0,
    ];
    // A real sensor error is small. Anything this big came from calibrating a
    // phone that was not flat, so ignore it.
    if (offsets.any((o) => o.abs() > 3)) return [0, 0, 0];
    return offsets;
  }
}
