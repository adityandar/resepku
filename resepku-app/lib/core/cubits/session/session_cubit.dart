import 'package:resepku_app/dependencies/dependencies.dart';
import 'package:resepku_app/features/index.dart';

part 'events/session_cubit_event.dart';
part 'session_cubit.freezed.dart';
part 'session_state.dart';

class SessionCubit extends Cubit<SessionState>
    with BlocPresentationMixin<SessionState, SessionCubitEvent> {
  SessionCubit() : super(SessionState(authStatus: Unauthenticated()));

  Future<void> load() async {
    await Future<void>.delayed(Duration(seconds: 3));
    emit(
      state.copyWith(
        authStatus: Authenticated(User(name: 'Adit', email: 'adit@mail.com')),
      ),
    );
    emitPresentation(const ChangedToAuthenticated());
  }
}
