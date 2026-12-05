part of 'login_cubit.dart';

sealed class LoginCubitEvent {}

class FormStillInvalid implements LoginCubitEvent {
  const FormStillInvalid();
}

class LoginFailed implements LoginCubitEvent {
  final String message;
  const LoginFailed(this.message);
}
