import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App settings that stay after a restart.
class SettingsProvider extends ChangeNotifier {
  static const _notificationsKey = 'notifications_enabled';

  final SharedPreferences _prefs;

  SettingsProvider(this._prefs);

  bool get notificationsEnabled => _prefs.getBool(_notificationsKey) ?? true;

  Future<void> setNotificationsEnabled(bool value) async {
    await _prefs.setBool(_notificationsKey, value);
    notifyListeners();
  }
}
