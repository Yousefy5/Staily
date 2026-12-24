import 'dart:convert';

import 'package:http/http.dart' as http;

class CurrentWeather {
  final double temperatureC;
  final int weatherCode;
  final String condition;

  const CurrentWeather({
    required this.temperatureC,
    required this.weatherCode,
    required this.condition,
  });
}

class OpenMeteoWeatherService {
  static const _defaultCoords = (lat: 24.09, lon: 32.90);

  static const Map<String, ({double lat, double lon})> _cityCoords = {
    'aswan': (lat: 24.09, lon: 32.90),
    'cairo': (lat: 30.04, lon: 31.24),
    'alexandria': (lat: 31.20, lon: 29.92),
    'asyut': (lat: 27.18, lon: 31.18),
  };

  final http.Client _client;

  OpenMeteoWeatherService({http.Client? client})
      : _client = client ?? http.Client();

  static ({double lat, double lon}) coordinatesFor(String location) =>
      _cityCoords[location.trim().toLowerCase()] ?? _defaultCoords;

  static String conditionFromCode(int code) {
    if (code == 0) return 'Clear';
    if (code >= 1 && code <= 3) return 'Partly cloudy';
    if (code >= 45 && code <= 48) return 'Fog';
    if (code >= 51 && code <= 67) return 'Rain';
    if (code >= 71 && code <= 77) return 'Snow';
    if (code >= 80 && code <= 82) return 'Showers';
    if (code >= 95 && code <= 99) return 'Thunderstorm';
    return 'Clear';
  }

  Future<CurrentWeather> fetchCurrentWeather({String location = 'Aswan'}) async {
    final coords = coordinatesFor(location);
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=${coords.lat}&longitude=${coords.lon}'
      '&current=temperature_2m,weather_code',
    );
    final response =
        await _client.get(uri).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) {
      throw Exception('Weather request failed (${response.statusCode})');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final current = data['current'] as Map<String, dynamic>;
    final temperature = (current['temperature_2m'] as num).toDouble();
    final code = (current['weather_code'] as num).toInt();
    return CurrentWeather(
      temperatureC: temperature,
      weatherCode: code,
      condition: conditionFromCode(code),
    );
  }
}
