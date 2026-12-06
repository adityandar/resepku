import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';

import '../index.dart';

class RemoveLocalUserAndToken {
  const RemoveLocalUserAndToken(this.repository);

  final AuthRepository repository;

  Future<Either<BaseException, void>> call() {
    return repository.removeLocalToken().thenFlatMapEither(
      (_) => repository.removeLocalUser(),
    );
  }
}
