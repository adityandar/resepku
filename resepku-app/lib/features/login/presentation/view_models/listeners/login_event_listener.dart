import 'package:flutter/material.dart';
import 'package:resepku_app/shared/index.dart';

import '../login_cubit.dart';

class LoginEventListener {
  static void listen(BuildContext context, LoginCubitEvent event) {
    return switch (event) {
      FormStillInvalid() => RspSnackbar.show(
        context,
        message: 'Form still invalid',
      ),
      LoginFailed(:final message) => RspSnackbar.show(
        context,
        message: message,
      ),
    };
  }
}
