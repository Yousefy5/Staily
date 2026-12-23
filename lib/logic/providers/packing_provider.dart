import 'package:flutter/foundation.dart';

import 'package:staily_app/data/repositories/app_repository.dart';
import 'package:staily_app/data/models/packing_item.dart';
import 'package:staily_app/data/models/trip.dart';

class PackingProvider extends ChangeNotifier {
  final AppRepository _repository;
  Trip? _currentTrip;
  List<PackingItem> _items = [];

  PackingProvider({AppRepository? repository})
      : _repository = repository ?? const EmptyAppRepository();

  Trip? get currentTrip => _currentTrip;

  List<PackingItem> get items => List.unmodifiable(_items);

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
