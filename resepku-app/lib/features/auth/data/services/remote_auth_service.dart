import 'package:resepku_app/core/index.dart';

import '../models/index.dart';

class RemoteAuthService {
  final AppApiClient _client;

  const RemoteAuthService(this._client);

  Future<UserAndTokenModel> login({
    required String email,
    required String password,
  }) async {
    final res = await _client.post(
      'auth/login',
      data: <String, dynamic>{'email': email, 'password': password},
    );

    return UserAndTokenModel.fromJson(res.mapData!);
  }
}
