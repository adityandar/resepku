import '../../../index.dart';
import '../models/index.dart';

extension UserModelToUser on UserModel {
  User toUser() {
    return User(name: name, email: email);
  }
}
