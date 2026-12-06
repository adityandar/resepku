import 'package:resepku_app/core/formz/confirm_password_formz.dart';
import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';
import 'package:resepku_app/features/index.dart';

part 'register_cubit.freezed.dart';
part 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState>
    with BlocPresentationMixin<RegisterState, FormSubmissionEvent> {
  RegisterCubit(this._repository, this._setLocalUserAndToken)
    : super(
        RegisterState(
          name: _name('', true),
          email: EmailFormz.pure(),
          password: PasswordFormz.pure(),
          confirmPassword: ConfirmPasswordFormz.pure(password: ''),
          submitState: DataInitial(),
        ),
      );

  final AuthRepository _repository;
  final SetLocalUserAndToken _setLocalUserAndToken;

  void onNameChanged(String value) {
    emit(state.copyWith(name: _name(value)));
  }

  void onEmailChanged(String value) {
    emit(state.copyWith(email: EmailFormz.dirty(value: value)));
  }

  void onPasswordChanged(String value) {
    emit(state.copyWith(password: PasswordFormz.dirty(value: value)));
    // call onConfirmPasswordChanged to ensure the password value updated
    onConfirmPasswordChanged(state.confirmPassword.value);
  }

  void onConfirmPasswordChanged(String value) {
    emit(state.copyWith(confirmPassword: _confirmPassword(value)));
  }

  void changeObscure() =>
      emit(state.copyWith(obscurePassword: !state.obscurePassword));

  Future<void> submitRegister() async {
    if (!Formz.validate([
      state.name,
      state.email,
      state.password,
      state.confirmPassword,
    ])) {
      emitPresentation(FormStillInvalid());
      return;
    }

    emit(state.copyWith(submitState: DataLoading()));
    final result = await _repository
        .register(
          name: state.name.value,
          email: state.email.value,
          password: state.password.value,
        )
        .thenFlatMapEither(_setLocalUserAndToken.call);

    result.fold(
      ifLeft: (l) {
        emitPresentation(SubmissionFailed(l.message));
      },
      ifRight: (r) {
        emitPresentation(SubmissionSuccess());
      },
    );
    emit(state.copyWith(submitState: DataInitial()));
  }

  static RequiredFormz _name(String value, [bool isPure = false]) => isPure
      ? RequiredFormz.pure('Name')
      : RequiredFormz.dirty('Name', value: value);

  ConfirmPasswordFormz _confirmPassword(String value) =>
      value.isEmpty && state.confirmPassword.isPure
      ? ConfirmPasswordFormz.dirty(
          value: state.confirmPassword.value,
          password: state.password.value,
        )
      : ConfirmPasswordFormz.dirty(
          value: state.confirmPassword.value,
          password: state.password.value,
        );
}
