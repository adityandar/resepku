import 'package:resepku_app/core/index.dart';

import '../index.dart';

class LocalAuthService {
  final AppLocalStorage storage;

  const LocalAuthService(this.storage);

  Future<UserModel?> getUser() async {
    final userMap = await storage.getMap(LocalStorageKey.USER);
    if (userMap == null) {
      return null;
    }
    return UserModel.fromJson(userMap);
  }

  Future<void> setUser(UserModel user) async {
    await storage.setMap(LocalStorageKey.USER, user.toJson());
  }

  Future<String?> getToken() async {
    return storage.getString(LocalStorageKey.TOKEN);
  }

  Future<void> setToken(String token) async {
    await storage.setString(LocalStorageKey.TOKEN, token);
  }
}
