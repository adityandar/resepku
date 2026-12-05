import 'package:flutter/material.dart';
import 'package:resepku_app/app/index.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await RegisterDi.init();
  runApp(const MainApp());
}
