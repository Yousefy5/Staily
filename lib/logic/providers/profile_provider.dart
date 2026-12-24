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

  Future<void> update({required String name, required String avatarPath}) async {
    await _repository.updateProfile(Profile(
      id: _profile.id,
      name: name,
      email: _profile.email,
      avatarPath: avatarPath,
      preferredStyle: _profile.preferredStyle,
      location: _profile.location,
    ));
    refresh();
  }

  void refresh() {
    _profile = _repository.getProfile();
    notifyListeners();
  }
}
