import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:staily_app/data/models/weather.dart';
import 'package:staily_app/logic/services/error_handler.dart';
import 'package:staily_app/logic/services/weather_service.dart';

/// Today's weather. The last good answer is saved, so it can still be shown
/// when a later call fails or the phone is offline.
class WeatherProvider extends ChangeNotifier {
  static const _cacheKey = 'weather_last';
  static const _cityKey = 'weather_city';

  final WeatherService _service;
  final SharedPreferences _prefs;
  final String _defaultCity;

  Weather? _weather;
  String? _error;
  bool _loading = false;

  WeatherProvider(this._service, this._prefs, {String defaultCity = ''})
      : _defaultCity = defaultCity.isEmpty ? 'Cairo' : defaultCity {
    _weather = _readCache();
  }

  Weather? get weather => _weather;
  String? get error => _error;
  bool get isLoading => _loading;
  String get city => _prefs.getString(_cityKey) ?? _defaultCity;

  Future<void> refresh() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();

    final result = await runSafely(
      () => _service.fetch(city),
      onError: (message) => _error = message,
    );
    if (result != null) {
      _weather = result;
      await _prefs.setString(_cacheKey, jsonEncode(result.toJson()));
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> changeCity(String value) async {
    final name = value.trim();
    if (name.isEmpty) return;
    await _prefs.setString(_cityKey, name);
    await refresh();
  }

  Weather? _readCache() {
    final text = _prefs.getString(_cacheKey);
    if (text == null) return null;
    try {
      return Weather.fromJson(jsonDecode(text) as Map<String, dynamic>);
    } catch (_) {
      return null; // A damaged cache is the same as no cache.
    }
  }
}
