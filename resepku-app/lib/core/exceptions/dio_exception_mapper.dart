import 'package:resepku_app/dependencies/dependencies.dart';

import 'index.dart';

class DioExceptionMapper {
  const DioExceptionMapper._();

  static BaseException toAppException(DioException dioException) {
    if (dioException.response?.data is BaseException) {
      return dioException.response?.data;
    }

    return FallbackNetworkException();
  }

  static DioException toDioException(
    DioException oldDioException,
    BaseNetworkException exception,
  ) {
    return oldDioException.copyWith(
      response: Response<BaseException>(
        requestOptions: oldDioException.requestOptions,
        data: exception,
      ),
    );
  }
}
