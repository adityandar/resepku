import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/core/network/models/list_map_response.dart';
import 'package:resepku_app/dependencies/dependencies.dart';

class BaseResponse<T> extends Response<T> {
  BaseResponse._({
    super.data,
    required super.requestOptions,
    super.statusCode,
    super.statusMessage,
    super.isRedirect = false,
    super.redirects = const [],
    super.extra,
    super.headers,
    this.mapData,
    this.listData,
    this.listMapData,
    this.errorData,
  });
  factory BaseResponse.fromResponse(Response<T> response) {
    final mapData = response.data is Map
        ? ValueParser.orNull.map(response.data)
        : null;
    final listData = response.data is List
        ? ValueParser.orNull.list(response.data, (data) => data)
        : null;
    final listMapData = ListMapResponse.fromJson(mapData);
    final errorData = mapData?['error'];

    return BaseResponse._(
      data: response.data,
      requestOptions: response.requestOptions,
      statusCode: response.statusCode,
      statusMessage: response.statusMessage,
      isRedirect: response.isRedirect,
      redirects: response.redirects,
      extra: response.extra,
      headers: response.headers,
      mapData: mapData,
      listData: listData,
      listMapData: listMapData.data,
      errorData: errorData,
    );
  }

  final Map<String, dynamic>? mapData;
  final List<dynamic>? listData;
  final List<Map<String, dynamic>>? listMapData;
  final String? errorData;
}
