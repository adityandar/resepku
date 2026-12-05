import 'package:resepku_app/core/index.dart';

import '../index.dart';

class LocalAuthService {
  Future<UserModel?> getUser() async {
    final userMap = await di<LocalStorage>().getMap(LocalStorageKey.USER);
    if (userMap == null) {
      return null;
    }
    return UserModel.fromJson(userMap);
  }

  Future<void> setUser(UserModel user) async {
    await di<LocalStorage>().setMap(LocalStorageKey.USER, user.toJson());
  }

  Future<String?> getToken() async {
    return di<LocalStorage>().getString(LocalStorageKey.TOKEN);
  }

  Future<void> setToken(String token) async {
    await di<LocalStorage>().setString(LocalStorageKey.TOKEN, token);
  }
}
