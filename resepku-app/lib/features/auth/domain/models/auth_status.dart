import 'index.dart';

sealed class AuthStatus {
  const AuthStatus();
}

final class Authenticated extends AuthStatus {
  const Authenticated(this.user);
  final User user;
}

final class Guest extends AuthStatus {
  const Guest();
}

final class Unauthenticated extends AuthStatus {
  const Unauthenticated();
}
