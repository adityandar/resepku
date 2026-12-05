import 'index.dart';

sealed class BaseNetworkException implements BaseException {}

class MessageNetworkException extends BaseNetworkException {
  final String msg;

  MessageNetworkException(this.msg);

  @override
  String get message => msg;
}

class FallbackNetworkException extends BaseNetworkException {
  @override
  String get message => 'something wrong happened';
}

class ConnectionTimedOutException extends BaseNetworkException {
  @override
  String get message => 'Connection timed out. Please try again.';
}

class NoInternetException extends BaseNetworkException {
  @override
  String get message => 'No internet connection. Check your network.';
}

class UnauthorizedException extends BaseNetworkException {
  @override
  String get message => 'Unauthorized. Please log in again.';
}

class BadRequestException extends BaseNetworkException {
  @override
  String get message => 'Bad request.';
}

class AccessForbiddenException extends BaseNetworkException {
  @override
  String get message => 'Access forbidden.';
}

class NotFoundException extends BaseNetworkException {
  @override
  String get message => 'Not found.';
}

class InternalServerException extends BaseNetworkException {
  InternalServerException(this.code);

  final int? code;

  @override
  String get message => 'Internal Server Error (${code ?? 500}).';
}
