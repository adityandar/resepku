import 'package:resepku_app/dependencies/dependencies.dart';

import 'index.dart';

part 'user_and_token.freezed.dart';

@freezed
class UserAndToken({required final User user, required final String token})
    with _$UserAndToken;
