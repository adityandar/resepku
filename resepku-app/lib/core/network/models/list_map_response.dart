import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';

part 'list_map_response.freezed.dart';

@freezed
abstract class ListMapResponse with _$ListMapResponse {
  const ListMapResponse._();

  factory ListMapResponse({required List<Map<String, dynamic>>? data}) =
      _ListMapResponse;

  factory ListMapResponse.fromJson(Map<String, dynamic>? json) {
    final data = ValueParser.orNull.list<Map<String, dynamic>>(
      json?['data'],
      (value) => ValueParser.orNull.map(value),
    );
    return ListMapResponse(data: data);
  }
}
