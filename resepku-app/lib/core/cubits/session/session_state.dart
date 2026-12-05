part of 'session_cubit.dart';

@freezed
class SessionState({
  required final AuthStatus authStatus,
  final String token = '',
}) with _$SessionState;
