import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';

import '../models/index.dart';

abstract class AuthRepository {
  Future<Either<BaseException, UserAndToken>> login({
    required String email,
    required String password,
  });
  Future<Either<BaseException, UserAndToken>> register({
    required String name,
    required String email,
    required String password,
  });

  Future<Either<BaseException, String?>> getLocalToken();
  Future<Either<BaseException, User?>> getLocalUser();

  Future<Either<BaseException, void>> setLocalToken(String token);
  Future<Either<BaseException, void>> setLocalUser(User user);

  Future<Either<BaseException, void>> removeLocalToken();
  Future<Either<BaseException, void>> removeLocalUser();
}
