import 'package:resepku_app/core/index.dart';

class RegisterDi {
  static Future<void> init() async {
    await _initCore();
  }

  static Future<void> _initCore() async {
    di.registerSingleton(SessionCubit());
  }
}
