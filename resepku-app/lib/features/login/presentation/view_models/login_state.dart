part of 'login_cubit.dart';

@freezed
class LoginState({
  required final EmailFormz email,
  required final PasswordFormz password,
  required final DataState<void> submitState,
}) with _$LoginState;
