import 'package:flutter/material.dart';
import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/shared/index.dart';

class FormSubmissionEventListener {
  static void listen(
    BuildContext context,
    FormSubmissionEvent event, {
    VoidCallback? onSuccess,
  }) {
    return switch (event) {
      FormStillInvalid() => RspSnackbar.show(
        context,
        message: 'Form still invalid',
      ),
      SubmissionFailed(:final message) => RspSnackbar.show(
        context,
        message: message,
      ),
      SubmissionSuccess() => onSuccess?.call(),
    };
  }
}
