import 'package:resepku_app/core/network/interceptors/auth_interceptor.dart';
import 'package:resepku_app/dependencies/dependencies.dart';

import '../index.dart';

class AppApiClient {
  AppApiClient() {
    init();
  }

  final _dio = Dio();

  void init() {
    _dio.options.baseUrl = AppEnv.apiBaseUrl;
    _dio.options.connectTimeout = Duration(seconds: 5);
    _dio.options.receiveTimeout = Duration(seconds: 3);
    _dio.interceptors.addAll([
      AuthInterceptor(
        () => di<AppLocalStorage>().getString(LocalStorageKey.TOKEN),
      ),
      di<AppAlice>().getDioInterceptor(),
    ]);
  }

  /// Convenience method to make an HTTP GET request.
  Future<BaseResponse> get(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    final res = await _dio.get(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onReceiveProgress: onReceiveProgress,
    );

    return BaseResponse.fromResponse(res);
  }

  /// Convenience method to make an HTTP POST request.
  Future<BaseResponse> post(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final res = await _dio.post(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onReceiveProgress: onReceiveProgress,
    );

    return BaseResponse.fromResponse(res);
  }

  /// Convenience method to make an HTTP PUT request.
  Future<BaseResponse> put(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final res = await _dio.put(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onReceiveProgress: onReceiveProgress,
    );

    return BaseResponse.fromResponse(res);
  }

  /// Convenience method to make an HTTP PATCH request.
  Future<BaseResponse> patch(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final res = await _dio.patch(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onReceiveProgress: onReceiveProgress,
    );

    return BaseResponse.fromResponse(res);
  }

  /// Convenience method to make an HTTP DELETE request.
  Future<BaseResponse> delete(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    final res = await _dio.delete(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );

    return BaseResponse.fromResponse(res);
  }
}
