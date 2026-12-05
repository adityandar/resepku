import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';

class ExceptionWrapper {
  BaseException call(Object error, StackTrace stackTrace) {
    if (error is DioException) {
      return DioExceptionMapper.toAppException(error);
    }

    return FallbackException();
  }
}
