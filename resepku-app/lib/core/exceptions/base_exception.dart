sealed class BaseException {
  String get message;
}

class FallbackException implements BaseException {
  @override
  String get message => 'oops... Something went wrong';
}
