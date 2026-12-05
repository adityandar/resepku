import 'package:resepku_app/dependencies/dependencies.dart';
import 'package:resepku_app/features/index.dart';

import 'index.dart';

class PasswordFormz extends FormzInput<String, MinLengthFormzError> {
  const PasswordFormz.pure() : super.pure('');

  const PasswordFormz.dirty({String value = ''}) : super.dirty(value);

  @override
  MinLengthFormzError? validator(String value) {
    if (value.isEmpty) {
      return MinLengthFormzError.empty;
    }

    if (value.trim().length < AuthConstants.PASSWORD_MIN_LENGTH) {
      return MinLengthFormzError.underMinLength;
    }

    return null;
  }

  String? get displayErrorText =>
      displayError?.text('Password', AuthConstants.PASSWORD_MIN_LENGTH);
}
