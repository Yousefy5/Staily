import 'package:flutter/foundation.dart';

import 'package:staily_app/data/repositories/app_repository.dart';
import 'package:staily_app/data/models/packing_item.dart';
import 'package:staily_app/data/models/trip.dart';

/// Writes throw on failure, so the screen can show a message.
class PackingProvider extends ChangeNotifier {
  final AppRepository _repository;

  PackingProvider({AppRepository? repository})
      : _repository = repository ?? const EmptyAppRepository();

  Trip? _currentTrip;
  List<PackingItem> _items = [];

  Trip? get currentTrip => _currentTrip;

  List<PackingItem> get items => List.unmodifiable(_items);

  /// Saved trips, newest first.
  List<Trip> get trips => _repository.getTrips().reversed.toList();

  /// Builds the packing list for [trip], saves both, and returns the saved
  /// trip.
  Future<Trip> createTrip(Trip trip) async {
    final saved = Trip(
      id: trip.id,
      userId: trip.userId,
      destination: trip.destination,
      days: trip.days,
      activities: trip.activities,
      weather: trip.weather,
      packingList: _repository.generatePackingList(trip),
    );
    await _repository.addTrip(saved);
    notifyListeners();
    return saved;
  }

  Future<void> deleteTrip(String id) async {
    await _repository.deleteTrip(id);
    notifyListeners();
  }

  List<PackingItem> generatePackingList(Trip trip) {
    _currentTrip = trip;
    _items = List<PackingItem>.of(_repository.generatePackingList(trip));
    notifyListeners();
    return items;
  }

  void toggleChecked(String id) {
    for (final item in _items) {
      if (item.id == id) {
        item.isChecked = !item.isChecked;
        notifyListeners();
        return;
      }
    }
  }

  void clear() {
    _currentTrip = null;
    _items = [];
    notifyListeners();
  }
}
