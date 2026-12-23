import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:staily_app/logic/providers/weather_provider.dart';
import 'package:staily_app/logic/services/weather_service.dart';

void main() {
  final answer = jsonEncode({
    'name': 'Aswan',
    'main': {'temp': 31},
    'weather': [
      {'main': 'Clear'}
    ],
  });

  test('keeps the last result when a later call fails', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    var online = true;
    final service = WeatherService(
      apiKey: 'test',
      client: MockClient((_) async => online
          ? http.Response(answer, 200)
          : throw http.ClientException('offline')),
    );

    final provider = WeatherProvider(service, prefs, defaultCity: 'Aswan');
    await provider.refresh();
    expect(provider.weather!.season, 'summer');
    expect(provider.error, isNull);

    online = false;
    await provider.refresh();
    expect(provider.weather!.temperature, 31);
    expect(provider.error, startsWith('No internet connection'));

    // The saved result is still there after a restart.
    expect(WeatherProvider(service, prefs).weather!.city, 'Aswan');
  });

  test('explains an unknown city', () async {
    final service = WeatherService(
      apiKey: 'test',
      client: MockClient((_) async => http.Response('{}', 404)),
    );
    expect(
      service.fetch('Nowhere'),
      throwsA(isA<WeatherException>()),
    );
  });
}
