import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Setelan aplikasi yang disimpan di shared_preferences.
class SettingsProvider extends ChangeNotifier {
  static const _kunciModeGelap = 'mode_gelap';
  final SharedPreferences prefs;

  SettingsProvider(this.prefs);

  // Belum pernah disimpan berarti gelap (tema bawaan aplikasi).
  bool get isDark => prefs.getBool(_kunciModeGelap) ?? true;

  Future<void> setDark(bool value) async {
    await prefs.setBool(_kunciModeGelap, value);
    notifyListeners();
  }
}
