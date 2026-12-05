import 'package:resepku_app/dependencies/dependencies.dart';

part 'user.freezed.dart';

@freezed
class User with _$User {
  User({required this.name, required this.email});

  final String name;
  final String email;
}
