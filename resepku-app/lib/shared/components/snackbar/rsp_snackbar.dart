import 'package:flutter/material.dart';

class RspSnackbar {
  const RspSnackbar._();

  static void show(BuildContext context, {required String message}) async {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message), behavior: .floating));
  }
}
