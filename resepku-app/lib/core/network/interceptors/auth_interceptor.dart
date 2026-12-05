import 'package:resepku_app/dependencies/dependencies.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this.readToken);

  final Future<String?> Function() readToken;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await readToken();

    if (token?.isNotEmpty ?? false) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }
}
