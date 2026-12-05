import 'package:resepku_app/dependencies/dependencies.dart';

import 'index.dart';

part 'user_and_token_model.freezed.dart';
part 'user_and_token_model.g.dart';

@freezed
abstract class UserAndTokenModel with _$UserAndTokenModel {
  const UserAndTokenModel._();

  factory UserAndTokenModel({required String token, required UserModel user}) =
      _UserAndTokenModel;

  factory UserAndTokenModel.fromJson(Map<String, dynamic> json) =>
      _$UserAndTokenModelFromJson(json);
}
