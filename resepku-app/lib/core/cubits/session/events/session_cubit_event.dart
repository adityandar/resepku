part of '../session_cubit.dart';

sealed class SessionCubitEvent {}

class ChangedToAuthenticated implements SessionCubitEvent {
  const ChangedToAuthenticated();
}

class ChangedToUnauthenticated implements SessionCubitEvent {
  const ChangedToUnauthenticated();
}

class ChangedToGuest implements SessionCubitEvent {
  const ChangedToGuest();
}
