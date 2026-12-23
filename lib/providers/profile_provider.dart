import 'package:flutter/foundation.dart';

import '../data/app_repository.dart';
import '../models/profile.dart';

class ProfileProvider extends ChangeNotifier {
  final AppRepository _repository;
  late Profile _profile;

  ProfileProvider({AppRepository? repository})
      : _repository = repository ?? const EmptyAppRepository() {
    _profile = _repository.getProfile();
  }

  Profile get profile => _profile;

  void refresh() {
    _profile = _repository.getProfile();
    notifyListeners();
  }
}
