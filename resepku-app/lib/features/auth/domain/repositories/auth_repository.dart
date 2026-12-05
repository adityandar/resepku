import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';

import '../models/index.dart';

abstract class AuthRepository {
  Future<Either<BaseException, String?>> getLocalToken();
  Future<Either<BaseException, User?>> getLocalUser();
}
