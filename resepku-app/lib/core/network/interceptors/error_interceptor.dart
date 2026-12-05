import 'package:dio/dio.dart';

import '../../index.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final backendErrorMessage = _getErrorMessageFromResponse(err.response);

    if (backendErrorMessage?.isNotEmpty ?? false) {
      return handler.next(
        DioExceptionMapper.toDioException(
          err,
          MessageNetworkException(backendErrorMessage!),
        ),
      );
    }

    final BaseNetworkException networkException = switch (err.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => ConnectionTimedOutException(),
      DioExceptionType.connectionError => NoInternetException(),
      DioExceptionType.badResponse => _handleStatusCode(
        err.response?.statusCode ?? 500,
      ),
      _ => FallbackNetworkException(),
    };
    return handler.next(
      DioExceptionMapper.toDioException(err, networkException),
    );
  }

  BaseNetworkException _handleStatusCode(int statusCode) {
    return switch (statusCode) {
      400 => BadRequestException(),
      401 => UnauthorizedException(),
      403 => AccessForbiddenException(),
      404 => NotFoundException(),
      _ => InternalServerException(statusCode),
    };
  }

  String? _getErrorMessageFromResponse<T>(Response<T>? response) {
    if (response == null) {
      return null;
    }

    return BaseResponse.fromResponse(response).errorData;
  }
}
