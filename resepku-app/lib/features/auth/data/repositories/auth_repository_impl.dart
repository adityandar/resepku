import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';

import '../../domain/index.dart';
import '../index.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this.service);
  final LocalAuthService service;
  @override
  Future<Either<BaseException, String?>> getLocalToken() async {
    return Either.tryCatchAsync(
      action: () async {
        return service.getToken();
      },
      errorMapper: (error, stackTrace) => FallbackException(),
    );
  }

  @override
  Future<Either<BaseException, User?>> getLocalUser() {
    return Either.tryCatchAsync(
      action: () async {
        await Future<void>.delayed(Duration(seconds: 3));
        final user = await service.getUser();

        return user?.toUser();
      },
      errorMapper: (error, stackTrace) => FallbackException(),
    );
  }
}
