import 'package:resepku_app/core/index.dart';

class CubitInjection {
  const CubitInjection._();

  static Future<void> init() async {
    di.registerSingleton(SessionCubit(di(), di()));
  }
}
