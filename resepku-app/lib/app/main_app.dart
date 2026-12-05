import 'package:flutter/material.dart';
import 'package:resepku_app/core/index.dart';

class MainApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(routerConfig: router);
  }
}
