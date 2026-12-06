part of 'register_cubit.dart';

@freezed
class RegisterState({
  required final RequiredFormz name,
  required final EmailFormz email,
  required final PasswordFormz password,
  required final ConfirmPasswordFormz confirmPassword,
  final bool obscurePassword = true,
  required final DataState submitState,
}) with _$RegisterState;
