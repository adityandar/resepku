import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';

enum EmailFormzError {
  empty,
  invalid;

  String get text => switch (this) {
    .empty => 'Email must be filled',
    .invalid => 'Email is invalid',
  };
}

class EmailFormz extends FormzInput<String, EmailFormzError> {
  const EmailFormz.pure() : super.pure('');

  const EmailFormz.dirty({String value = ''}) : super.dirty(value);

  @override
  EmailFormzError? validator(String value) {
    if (value.isEmpty) {
      return EmailFormzError.empty;
    }

    if (!IsValid.validateEmail(value)) {
      return EmailFormzError.invalid;
    }

    return null;
  }

  String? get displayErrorText => displayError?.text;
}
