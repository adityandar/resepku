import 'package:flutter/material.dart';
import 'package:resepku_app/core/index.dart';

class SessionEventListener {
  static void listen(BuildContext context, SessionCubitEvent event) {
    switch (event) {
      case ChangedToAuthenticated():
      case ChangedToGuest():
        router.go(AppRoutes.home);
      case ChangedToUnauthenticated():
        router.go(AppRoutes.login);
    }
  }
}
