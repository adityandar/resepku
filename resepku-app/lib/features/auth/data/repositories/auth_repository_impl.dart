import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';

import '../../domain/index.dart';
import '../index.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._localService, this._remoteService);
  final LocalAuthService _localService;
  final RemoteAuthService _remoteService;

  @override
  Future<Either<BaseException, void>> removeLocalToken() async {
    return Either.tryCatchAsync(
      action: () async {
        return _localService.removeToken();
      },
      errorMapper: ExceptionWrapper().call,
    );
  }

  @override
  Future<Either<BaseException, void>> removeLocalUser() async {
    return Either.tryCatchAsync(
      action: () async {
        return _localService.removeUser();
      },
      errorMapper: ExceptionWrapper().call,
    );
  }

  @override
  Future<Either<BaseException, void>> setLocalToken(String token) async {
    return Either.tryCatchAsync(
      action: () async {
        return _localService.setToken(token);
      },
      errorMapper: ExceptionWrapper().call,
    );
  }

  @override
  Future<Either<BaseException, void>> setLocalUser(User user) {
    return Either.tryCatchAsync(
      action: () async {
        return _localService.setUser(user.toModel());
      },
      errorMapper: ExceptionWrapper().call,
    );
  }

  @override
  Future<Either<BaseException, String?>> getLocalToken() async {
    return Either.tryCatchAsync(
      action: () async {
        return _localService.getToken();
      },
      errorMapper: ExceptionWrapper().call,
    );
  }

  @override
  Future<Either<BaseException, User?>> getLocalUser() {
    return Either.tryCatchAsync(
      action: () async {
        final user = await _localService.getUser();

        return user?.toUser();
      },
      errorMapper: ExceptionWrapper().call,
    );
  }

  @override
  Future<Either<BaseException, UserAndToken>> login({
    required String email,
    required String password,
  }) {
    return Either.tryCatchAsync(
      action: () async {
        final userAndToken = await _remoteService.login(
          email: email,
          password: password,
        );

        return userAndToken.toUserAndToken();
      },
      errorMapper: ExceptionWrapper().call,
    );
  }

  @override
  Future<Either<BaseException, UserAndToken>> register({
    required String name,
    required String email,
    required String password,
  }) {
    return Either.tryCatchAsync(
      action: () async {
        final userAndToken = await _remoteService.register(
          name: name,
          email: email,
          password: password,
        );

        return userAndToken.toUserAndToken();
      },
      errorMapper: ExceptionWrapper().call,
    );
  }
}
