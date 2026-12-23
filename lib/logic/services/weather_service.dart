import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:staily_app/data/models/weather.dart';

/// A weather failure with a message that is safe to show to the user.
class WeatherException implements Exception {
  final String message;
  const WeatherException(this.message);

  @override
  String toString() => message;
}

/// One REST call to OpenWeatherMap.
///
/// The key is never committed. Put it in `env.json` and run with
/// `--dart-define-from-file=env.json`.
class WeatherService {
  final http.Client _client;
  final String _apiKey;
  final Duration timeout;

  WeatherService({
    http.Client? client,
    String apiKey = const String.fromEnvironment('WEATHER_API_KEY'),
    this.timeout = const Duration(seconds: 10),
  })  : _client = client ?? http.Client(),
        _apiKey = apiKey;

  /// Throws [WeatherException], [TimeoutException] or [http.ClientException].
  Future<Weather> fetch(String city) async {
    if (_apiKey.isEmpty) {
      throw const WeatherException('The weather key is not set up.');
    }
    final url = Uri.https('api.openweathermap.org', '/data/2.5/weather', {
      'q': city,
      'units': 'metric',
      'appid': _apiKey,
    });
    final response = await _client.get(url).timeout(timeout);
    if (response.statusCode == 404) {
      throw WeatherException('We could not find a city called "$city".');
    }
    if (response.statusCode != 200) {
      throw const WeatherException(
          'The weather service is not available. Please try again.');
    }
    try {
      return Weather.fromApi(
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
        DateTime.now(),
      );
    } catch (_) {
      throw const WeatherException(
          'The weather service sent an unreadable answer.');
    }
  }
}
