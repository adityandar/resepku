import 'package:resepku_app/dependencies/dependencies.dart';

enum MinLengthFormzError {
  empty,
  underMinLength;

  String text(String field, int minLength) => switch (this) {
    .empty => '$field must be filled',
    .underMinLength => '$field minimum character is $minLength',
  };
}

class MinLengthFormz extends FormzInput<String, MinLengthFormzError> {
  const MinLengthFormz.pure(this.field, this.minLength) : super.pure('');

  const MinLengthFormz.dirty(this.field, this.minLength, {String value = ''})
    : super.dirty(value);

  final String field;
  final int minLength;

  @override
  MinLengthFormzError? validator(String value) {
    if (value.trim().isEmpty) {
      return MinLengthFormzError.empty;
    }

    if (value.trim().length < minLength) {
      return MinLengthFormzError.underMinLength;
    }

    return null;
  }

  String? get displayErrorText => displayError?.text(field, minLength);
}
