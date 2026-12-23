import 'dart:convert';

import 'package:staily_app/data/models/packing_item.dart';

class Trip {
  final String id;
  final String userId;
  final String destination;
  final int days;
  final List<String> activities;
  final String weather;
  final List<PackingItem> packingList;

  const Trip({
    required this.id,
    this.userId = '',
    required this.destination,
    required this.days,
    required this.activities,
    this.weather = '',
    this.packingList = const [],
  });

  /// [packingList] is not included: it is rows in the packing items table.
  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'destination': destination,
        'days': days,
        'activities': jsonEncode(activities),
        'weather': weather,
      };

  factory Trip.fromMap(
    Map<String, Object?> map, {
    List<PackingItem> packingList = const [],
  }) =>
      Trip(
        id: map['id'] as String,
        userId: map['user_id'] as String? ?? '',
        destination: map['destination'] as String,
        days: map['days'] as int,
        activities: List<String>.from(
          jsonDecode(map['activities'] as String? ?? '[]') as List,
        ),
        weather: map['weather'] as String? ?? '',
        packingList: packingList,
      );
}
