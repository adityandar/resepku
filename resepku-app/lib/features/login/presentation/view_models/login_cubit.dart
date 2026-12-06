import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';
import 'package:resepku_app/features/index.dart';

part 'login_cubit.freezed.dart';
part 'login_state.dart';

class LoginCubit extends Cubit<LoginState>
    with BlocPresentationMixin<LoginState, FormSubmissionEvent> {
  LoginCubit(this._repository, this._setLocalUserAndToken)
    : super(
        LoginState(
          email: EmailFormz.pure(),
          password: PasswordFormz.pure(),
          submitState: DataInitial(),
        ),
      );

  final AuthRepository _repository;
  final SetLocalUserAndToken _setLocalUserAndToken;

  void onEmailChanged(String value) {
    emit(state.copyWith(email: EmailFormz.dirty(value: value)));
  }

  void onPasswordChanged(String value) {
    emit(state.copyWith(password: PasswordFormz.dirty(value: value)));
  }

  void changeObscure() =>
      emit(state.copyWith(obscurePassword: !state.obscurePassword));

  Future<void> submitLogin() async {
    if (!Formz.validate([state.email, state.password])) {
      emitPresentation(FormStillInvalid());
      return;
    }

    emit(state.copyWith(submitState: DataLoading()));
    final result = await _repository
        .login(email: state.email.value, password: state.password.value)
        .thenFlatMapEither(_setLocalUserAndToken.call);

    result.fold(
      ifLeft: (l) {
        emitPresentation(SubmissionFailed(l.message));
      },
      ifRight: (result) async {
        emitPresentation(SubmissionSuccess());
      },
    );
    emit(state.copyWith(submitState: DataInitial()));
  }
}
