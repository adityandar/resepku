import '../../../index.dart';
import '../models/index.dart';
import 'index.dart';

extension UserAndTokenModelExtension on UserAndTokenModel {
  UserAndToken toUserAndToken() {
    return UserAndToken(token: token, user: user.toUser());
  }
}
