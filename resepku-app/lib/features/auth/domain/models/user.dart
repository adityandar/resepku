import 'package:resepku_app/dependencies/dependencies.dart';

part 'user.freezed.dart';

@freezed
class User({
  required final String id,
  required final String name,
  required final String email,
}) with _$User;
