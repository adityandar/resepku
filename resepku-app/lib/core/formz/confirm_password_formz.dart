import 'package:resepku_app/dependencies/dependencies.dart';

enum ConfirmPasswordFormzError {
  notMatch;

  String get text => switch (this) {
    .notMatch => 'Confirm Password is not match',
  };
}

class ConfirmPasswordFormz
    extends FormzInput<String, ConfirmPasswordFormzError> {
  const ConfirmPasswordFormz.pure({required this.password}) : super.pure('');

  const ConfirmPasswordFormz.dirty({String value = '', required this.password})
    : super.dirty(value);

  final String password;

  @override
  ConfirmPasswordFormzError? validator(String value) {
    if (value != password) {
      return ConfirmPasswordFormzError.notMatch;
    }

    return null;
  }

  String? get displayErrorText => displayError?.text;
}
