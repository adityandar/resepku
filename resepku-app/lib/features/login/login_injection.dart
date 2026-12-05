import 'package:resepku_app/core/index.dart';

import 'presentation/view_models/index.dart';

class LoginInjection {
  const LoginInjection._();

  static Future<void> init() async {
    await _initCubits();
  }

  static Future<void> _initCubits() async {
    di.registerFactory<LoginCubit>(() => LoginCubit(di(), di()));
  }
}
