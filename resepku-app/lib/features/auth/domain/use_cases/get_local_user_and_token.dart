import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';

import '../index.dart';

class GetLocalUserAndToken {
  const GetLocalUserAndToken(this.repository);

  final AuthRepository repository;

  /// Fetches the local token and user sequentially using `dart_either`.
  ///
  /// Reference pattern for chaining `Future<Either>`:
  /// 1. [thenFlatMapEither] is used when the next step also returns a
  ///    `Future<Either>` (an operation that can fail). It automatically
  ///    flattens the result to prevent nested `Either` types.
  /// 2. [thenMapEither] is used at the final step when transforming a
  ///    success value (`Right`) into a new model with no additional failure path.
  /// 3. Automatic short-circuiting: If either [getLocalToken] or [getLocalUser]
  ///    returns `Left(BaseException)`, execution stops immediately and forwards
  ///    that `Left` to the caller (BLoC/Cubit).
  Future<Either<BaseException, UserAndToken?>> call() {
    return repository.getLocalToken().thenFlatMapEither(
      // Step 1: Token retrieved (Right). Chain the next repository call returning an Either.
      (token) => repository.getLocalUser().thenMapEither(
        // Step 2: User retrieved (Right). Combine both into the final output model.
        (user) => user != null && token != null
            ? UserAndToken(user: user, token: token)
            : null,
      ),
    );
  }
}
