import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';

import '../index.dart';

class SetLocalUserAndToken {
  const SetLocalUserAndToken(this.repository);

  final AuthRepository repository;

  Future<Either<BaseException, void>> call(UserAndToken userAndToken) async {
    return repository
        .setLocalToken(userAndToken.token)
        .thenFlatMapEither((_) => repository.setLocalUser(userAndToken.user));
  }
}
