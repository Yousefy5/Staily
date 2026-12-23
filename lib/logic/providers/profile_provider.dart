import 'package:flutter/foundation.dart';

import 'package:staily_app/data/repositories/app_repository.dart';
import 'package:staily_app/data/models/profile.dart';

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
