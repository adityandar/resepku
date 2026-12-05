/// Null-safe, never-throwing converters for loosely typed values (e.g. JSON
/// from the backend, where the same field may arrive as `int`, `String` or
/// `null`).
///
/// Two flavours, both reached through [ValueParser]:
/// * [ValueParser.orNull] returns `null` when the value cannot be converted:
///   `ValueParser.orNull.integer(json['id'])`.
/// * [ValueParser.orDefault] never returns `null`; a `defaultValue` is
///   required: `ValueParser.orDefault.integer(json['id'], defaultValue: 0)`.
///
/// Uses Dart 3 pattern matching (switch expressions) instead of `as` casts,
/// which throw `type 'X' is not a subtype of type 'Y'` at runtime.
abstract final class ValueParser {
  /// Parsers that return `null` on failure.
  static const OrNullParser orNull = OrNullParser._();

  /// Parsers that fall back to a required `defaultValue` on failure.
  static const OrDefaultParser orDefault = OrDefaultParser._();
}

/// Converters that return `null` when conversion is not possible.
class OrNullParser {
  const OrNullParser._();

  /// `1`, `1.0`, `'1'`, `' 1 '` -> `1`. `1.5`, `'abc'`, `null` -> `null`.
  int? integer(dynamic value) => switch (value) {
    int v => v,
    double v when v.isFinite && v == v.truncateToDouble() => v.toInt(),
    String v => int.tryParse(v.trim()),
    _ => null,
  };

  /// `1`, `1.5`, `'1.5'` -> `double`. Non-finite values (`NaN`, `Infinity`,
  /// also from strings) and unparsable input -> `null`.
  double? decimal(dynamic value) => switch (number(value)) {
    final num v => v.toDouble(),
    _ => null,
  };

  /// `1`, `1.5`, `'1.5'` -> `num`. Non-finite or unparsable -> `null`.
  num? number(dynamic value) {
    final num? result = switch (value) {
      num v => v,
      String v => num.tryParse(v.trim()),
      _ => null,
    };
    return result != null && result.isFinite ? result : null;
  }

  /// Returns the string as-is. Numbers and booleans are stringified.
  /// Maps, lists and `null` -> `null`. With [emptyAsNull], blank strings
  /// also become `null`.
  String? string(dynamic value, {bool emptyAsNull = false}) {
    final String? result = switch (value) {
      String v => v,
      num v => v.toString(),
      bool v => v.toString(),
      _ => null,
    };
    return emptyAsNull && result != null && result.trim().isEmpty
        ? null
        : result;
  }

  /// `true`/`false`, `1`/`0`, and case-insensitive `'true'`/`'1'`/`'yes'`/`'y'`
  /// or `'false'`/`'0'`/`'no'`/`'n'`.
  bool? boolean(dynamic value) => switch (value) {
    bool v => v,
    int v when v == 1 || v == 0 => v == 1,
    String v => switch (v.trim().toLowerCase()) {
      'true' || '1' || 'yes' || 'y' => true,
      'false' || '0' || 'no' || 'n' => false,
      _ => null,
    },
    _ => null,
  };

  /// ISO-8601 string or [DateTime] -> [DateTime]. Otherwise `null`.
  /// With [isUtc], the result is converted to UTC.
  DateTime? dateTime(dynamic value, {bool isUtc = false}) {
    final DateTime? result = switch (value) {
      DateTime v => v,
      String v => DateTime.tryParse(v.trim()),
      _ => null,
    };
    return isUtc ? result?.toUtc() : result;
  }

  /// [Uri] or non-blank string -> [Uri]. Otherwise `null`.
  Uri? uri(dynamic value) => switch (value) {
    Uri v => v,
    String v when v.trim().isNotEmpty => Uri.tryParse(v.trim()),
    _ => null,
  };

  /// Returns a typed list, dropping elements that [convert] maps to `null`.
  /// Accepts any [Iterable]. Anything else / `null` -> `null`.
  List<T>? list<T>(dynamic value, T? Function(dynamic) convert) =>
      switch (value) {
        Iterable v => [
          for (final item in v)
            if (convert(item) case final T converted) converted,
        ],
        _ => null,
      };

  /// Returns a `Map<String, dynamic>` (keys stringified). Otherwise `null`.
  Map<String, dynamic>? map(dynamic value) => switch (value) {
    Map<String, dynamic> v => v,
    Map v => v.map((key, val) => MapEntry(key.toString(), val)),
    _ => null,
  };

  T? enumerate<T extends Enum>(
    List<T> enums,
    String value,
    String Function(T) convert,
  ) {
    try {
      return enums.firstWhere((e) => convert(e) == value);
    } catch (_) {
      return null;
    }
  }
}

/// Same conversions as [OrNullParser], but returns the required
/// `defaultValue` instead of `null`.
class OrDefaultParser {
  const OrDefaultParser._();

  static const OrNullParser _parser = ValueParser.orNull;

  int integer(dynamic value, {required int defaultValue}) =>
      _parser.integer(value) ?? defaultValue;

  double decimal(dynamic value, {required double defaultValue}) =>
      _parser.decimal(value) ?? defaultValue;

  num number(dynamic value, {required num defaultValue}) =>
      _parser.number(value) ?? defaultValue;

  /// With [emptyAsNull], blank strings also fall back to [defaultValue].
  String string(
    dynamic value, {
    required String defaultValue,
    bool emptyAsNull = false,
  }) => _parser.string(value, emptyAsNull: emptyAsNull) ?? defaultValue;

  bool boolean(dynamic value, {required bool defaultValue}) =>
      _parser.boolean(value) ?? defaultValue;

  DateTime dateTime(
    dynamic value, {
    required DateTime defaultValue,
    bool isUtc = false,
  }) => _parser.dateTime(value, isUtc: isUtc) ?? defaultValue;

  Uri uri(dynamic value, {required Uri defaultValue}) =>
      _parser.uri(value) ?? defaultValue;

  List<T> list<T>(
    dynamic value,
    T? Function(dynamic) convert, {
    required List<T> defaultValue,
  }) => _parser.list(value, convert) ?? defaultValue;

  Map<String, dynamic> map(
    dynamic value, {
    required Map<String, dynamic> defaultValue,
  }) => _parser.map(value) ?? defaultValue;
}
