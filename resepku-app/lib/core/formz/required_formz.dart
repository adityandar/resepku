import 'package:resepku_app/dependencies/dependencies.dart';

enum RequiredFormzError {
  empty;

  String text(String field) => switch (this) {
    .empty => '$field must be filled',
  };
}

class RequiredFormz extends FormzInput<String, RequiredFormzError> {
  const RequiredFormz.pure(this.field) : super.pure('');

  const RequiredFormz.dirty(this.field, {String value = ''})
    : super.dirty(value);

  final String field;

  @override
  RequiredFormzError? validator(String value) {
    if (value.trim().isEmpty) {
      return RequiredFormzError.empty;
    }

    return null;
  }

  String? get displayErrorText => displayError?.text(field);
}
