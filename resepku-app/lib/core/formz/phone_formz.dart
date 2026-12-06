import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';

enum EmailFormzError {
  empty,
  invalid;

  String get text => switch (this) {
    .empty => 'Phone must be filled',
    .invalid => 'Phone is invalid',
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

    if (!IsValid.validatePhoneNumber(
      phoneNumber: value,
      countryCode: CountryCode.id,
    )) {
      return EmailFormzError.invalid;
    }

    return null;
  }

  String? get displayErrorText => displayError?.text;
}
