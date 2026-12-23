/// Today's weather in one city, as returned by the weather service.
class Weather {
  final String city;
  final double temperature;
  final String condition;
  final DateTime fetchedAt;

  const Weather({
    required this.city,
    required this.temperature,
    required this.condition,
    required this.fetchedAt,
  });

  /// The clothing season that suits this temperature.
  String get season {
    if (temperature >= 24) return 'summer';
    if (temperature <= 15) return 'winter';
    return 'autumn';
  }

  /// Parses the OpenWeatherMap "current weather" response.
  factory Weather.fromApi(Map<String, dynamic> json, DateTime fetchedAt) {
    final main = json['main'] as Map<String, dynamic>;
    final weather = (json['weather'] as List).first as Map<String, dynamic>;
    return Weather(
      city: json['name'] as String,
      temperature: (main['temp'] as num).toDouble(),
      condition: weather['main'] as String,
      fetchedAt: fetchedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'city': city,
        'temperature': temperature,
        'condition': condition,
        'fetchedAt': fetchedAt.toIso8601String(),
      };

  factory Weather.fromJson(Map<String, dynamic> json) => Weather(
        city: json['city'] as String,
        temperature: (json['temperature'] as num).toDouble(),
        condition: json['condition'] as String,
        fetchedAt: DateTime.parse(json['fetchedAt'] as String),
      );
}
