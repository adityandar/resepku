import 'index.dart';

sealed class CommonException extends BaseException {}

class MessageException implements CommonException {
  final String msg;

  const MessageException(this.msg);

  @override
  String get message => msg;
}

class FallbackException implements CommonException {
  @override
  String get message => 'oops... Something went wrong';
}
