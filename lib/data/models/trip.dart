import 'package:staily_app/data/models/packing_item.dart';
// Will be replaced by Yassa's models
class Trip {
  final String id;
  final String destination;
  final int days;
  final List<String> activities;
  final String weather;
  final List<PackingItem> packingList;


  const Trip({
    required this.id,
    required this.destination,
    required this.days,
    required this.activities,
    this.weather = '',
    this.packingList = const [],
  });
}
