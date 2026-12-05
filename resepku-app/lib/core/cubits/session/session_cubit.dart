import 'package:resepku_app/dependencies/dependencies.dart';
import 'package:resepku_app/features/index.dart';

part 'events/session_cubit_event.dart';
part 'session_cubit.freezed.dart';
part 'session_state.dart';

class SessionCubit extends Cubit<SessionState>
    with BlocPresentationMixin<SessionState, SessionCubitEvent> {
  SessionCubit(this.repository, this.getLocalUserAndToken)
    : super(SessionState(authStatus: Unauthenticated()));

  final AuthRepository repository;
  final GetLocalUserAndToken getLocalUserAndToken;

  Future<void> load() async {
    final res = await getLocalUserAndToken();
    res.fold(
      ifLeft: (l) => _setToUnauthenticated(),
      ifRight: (userAndToken) async {
        if (userAndToken == null) {
          _setToUnauthenticated();
          return;
        }

        emit(
          state.copyWith(
            authStatus: Authenticated(userAndToken.user),
            token: userAndToken.token,
          ),
        );
        emitPresentation(const ChangedToAuthenticated());
      },
    );
  }

  void _setToUnauthenticated() {
    emit(state.copyWith(authStatus: Unauthenticated(), token: ''));
    emitPresentation(ChangedToUnauthenticated());
  }
}
