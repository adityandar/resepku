import 'package:resepku_app/core/index.dart';

import 'presentation/view_models/index.dart';

class RegisterInjection {
  const RegisterInjection._();

  static Future<void> init() async {
    await _initCubits();
  }

  static Future<void> _initCubits() async {
    di.registerFactory<RegisterCubit>(() => RegisterCubit(di(), di()));
  }
}
