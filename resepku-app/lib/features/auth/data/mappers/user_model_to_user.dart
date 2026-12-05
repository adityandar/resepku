import '../../../index.dart';
import '../models/index.dart';

extension UserModelToUser on UserModel {
  User toUser() {
    return User(id: id, name: name, email: email);
  }
}

extension UserToUserModel on User {
  UserModel toModel() {
    return UserModel(id: id, name: name, email: email);
  }
}
