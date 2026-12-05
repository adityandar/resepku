import 'package:resepku_app/core/index.dart';

import '../index.dart';

class LocalAuthService {
  Future<UserModel?> getUser() async {
    final userMap = await di<AppLocalStorage>().getMap(LocalStorageKey.USER);
    if (userMap == null) {
      return null;
    }
    return UserModel.fromJson(userMap);
  }

  Future<void> setUser(UserModel user) async {
    await di<AppLocalStorage>().setMap(LocalStorageKey.USER, user.toJson());
  }

  Future<String?> getToken() async {
    return di<AppLocalStorage>().getString(LocalStorageKey.TOKEN);
  }

  Future<void> setToken(String token) async {
    await di<AppLocalStorage>().setString(LocalStorageKey.TOKEN, token);
  }
}
